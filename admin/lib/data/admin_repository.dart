import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'models.dart';

/// Datos deportivos (solo lectura) y gestión de clubes y usuarios (solo el
/// administrador). Es una interfaz para poder usar datos falsos en los tests.
/// Qué se puede ver lo decide siempre la API.
/// Jugador de una alineación leída de un acta.
class ActaLineupEntry {
  const ActaLineupEntry({
    required this.number,
    required this.name,
    required this.starter,
  });
  final int number;
  final String name;
  final bool starter;
}

abstract class AdminRepository {
  /// Aplica un acta a un partido: lo da por terminado con su resultado y
  /// sustituye la alineación por la del acta (titulares y suplentes).
  Future<void> applyActa(
    MatchInfo match, {
    required int ourScore,
    required int rivalScore,
    required List<ActaLineupEntry> lineup,
  });

  /// [clubId] acota la consulta a un club (lo usa el administrador).
  Stream<List<Team>> watchTeams({String? clubId});
  Stream<List<MatchInfo>> watchMatches({String? clubId});

  /// Crea o cambia un equipo del club (administrador de club o coordinador). Sin
  /// [id] es nuevo.
  Future<void> saveTeam({
    String? id,
    required String name,
    required String category,
    String division = '',
  });

  Future<List<Category>> listCategories();

  /// Crea o cambia una categoría (solo el administrador general). Sin [id] es
  /// nueva.
  Future<void> saveCategory({
    String? id,
    required String name,
    required int football,
  });
  Future<void> deleteCategory(String id);

  Future<List<RosterPlayer>> listPlayers(String teamId);
  Future<void> addPlayers(String teamId, List<RosterPlayer> players);
  Future<void> updatePlayer(RosterPlayer player);
  Future<void> deletePlayer(String id);

  /// Cuerpo técnico de un equipo (entrenador, segundos entrenadores, delegados).
  Future<List<StaffMember>> listStaff(String teamId);

  /// Sustituye el cuerpo técnico de un equipo.
  Future<void> saveStaff(String teamId, List<StaffMember> staff);

  /// HTML de una página de la federación, que descarga la API.
  Future<String> federationPage(String url);

  Future<List<Club>> listClubs();
  Future<void> createClub(String name);
  Future<void> approveClub(String id);

  /// Borra una solicitud pendiente y su cuenta.
  Future<void> rejectClub(String id);

  /// Alta pública: no inicia sesión, el club queda pendiente.
  Future<void> registerClub({
    required String clubName,
    required String fullName,
    required String email,
    required String password,
  });
  Future<List<ClubUser>> listUsers(String clubId);
  Future<void> createUser({
    required String clubId,
    required String email,
    required String password,
    required String role,
    required String fullName,
  });
  Future<void> updateUser(
    String id, {
    required String role,
    required String fullName,
    String? password,
  });
  Future<void> deleteUser(String id);
  Future<void> setUserTeams(String id, List<String> teamIds);
  Stream<List<LineupPlayer>> watchLineup(String matchId);

  /// Alineación de un partido, una sola vez (para estadísticas).
  Future<List<LineupPlayer>> listLineup(String matchId);

  /// Crea un partido (sin alineación) en un equipo; lo usa la importación del
  /// calendario. Con [id] nuevo, nunca pisa una alineación existente.
  Future<void> saveMatch({
    required String id,
    required String teamId,
    required String opponent,
    required DateTime date,
    required bool isHome,
    String? competition,
    bool finished = false,
    int ourScore = 0,
    int rivalScore = 0,
  });
  Future<Profile?> loadProfile();
  Future<void> signIn(String email, String password);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String token, String password);
  Future<void> updateName(String name);
  Future<void> changePassword(String current, String next);
  Future<void> signOut();
  bool get signedIn;
  Stream<bool> authChanges();
}

class ApiException implements Exception {
  const ApiException(this.status, {this.error, this.team, this.player});
  final int status;

  /// Código de error del cuerpo JSON de la API (`player_exists`…), si lo hay.
  final String? error;

  /// En `player_exists`: equipo donde ya está dado de alta el jugador y su nombre.
  final String? team;
  final String? player;

  bool get playerExists => status == 409 && error == 'player_exists';

  /// Texto para el usuario cuando el jugador ya está en un equipo del club.
  String get playerExistsMessage =>
      '${(player ?? '').isEmpty ? 'Ese jugador' : player} ya está dado de '
      'alta en el equipo ${(team ?? '').isEmpty ? 'del club' : team}.';

  /// Lee el cuerpo de una respuesta de error; si no es JSON, solo el estado.
  factory ApiException.fromResponse(int status, String body) {
    try {
      final j = jsonDecode(body);
      if (j is Map<String, dynamic>) {
        return ApiException(
          status,
          error: j['error'] as String?,
          team: j['team'] as String?,
          player: j['player'] as String?,
        );
      }
    } catch (_) {}
    return ApiException(status);
  }

  @override
  String toString() => 'Error $status';
}

/// Implementación sobre la API de `server/`. SQL Server no avisa de los
/// cambios, así que los datos «en vivo» se consultan cada [pollEvery].
class ApiAdminRepository implements AdminRepository {
  ApiAdminRepository(
    this.baseUrl,
    this._prefs, {
    http.Client? client,
    this.pollEvery = const Duration(seconds: 3),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final SharedPreferences _prefs;
  final http.Client _client;
  final Duration pollEvery;
  final _auth = StreamController<bool>.broadcast();

  static const _kAccess = 'access';
  static const _kRefresh = 'refresh';
  static const _kExpires = 'expires';
  static const _kEmail = 'email';
  static const _json = {'Content-Type': 'application/json'};

  @override
  bool get signedIn => _prefs.getString(_kRefresh) != null;

  @override
  Stream<bool> authChanges() => _auth.stream;

  Future<http.Response> _post(String action, Map<String, dynamic> body) =>
      _client.post(
        Uri.parse('$baseUrl/auth/$action'),
        headers: _json,
        body: jsonEncode(body),
      );

  Future<void> _save(String body) async {
    final j = jsonDecode(body) as Map<String, dynamic>;
    await _prefs.setString(_kAccess, j['access_token'] as String);
    await _prefs.setString(_kRefresh, j['refresh_token'] as String);
    await _prefs.setInt(_kExpires, j['expires_at'] as int);
  }

  Future<void> _clear() async {
    for (final k in [_kAccess, _kRefresh, _kExpires, _kEmail]) {
      await _prefs.remove(k);
    }
    _auth.add(false);
  }

  @override
  Future<void> signIn(String email, String password) async {
    final res = await _post('login', {
      'email': email.trim(),
      'password': password,
    });
    if (res.statusCode != 200) throw ApiException(res.statusCode);
    await _save(res.body);
    await _prefs.setString(_kEmail, email.trim());
    _auth.add(true);
  }

  @override
  Future<void> forgotPassword(String email) async {
    final res = await _post('forgot-password', {'email': email.trim()});
    if (res.statusCode != 202) throw ApiException(res.statusCode);
  }

  @override
  Future<void> resetPassword(String token, String password) async {
    final res = await _post('reset-password', {
      'token': token,
      'password': password,
    });
    if (res.statusCode != 204) throw ApiException(res.statusCode);
  }

  @override
  Future<void> updateName(String name) =>
      _send('PUT', 'me', {'full_name': name.trim()});

  @override
  Future<void> changePassword(String current, String next) =>
      _send('POST', 'me/password', {
        'current_password': current,
        'new_password': next,
        'refresh_token': _prefs.getString(_kRefresh),
      });

  @override
  Future<void> signOut() async {
    final refresh = _prefs.getString(_kRefresh);
    await _clear();
    try {
      await _post('logout', {'refresh_token': refresh});
    } catch (_) {
      // Sin conexión: el token caducará solo en el servidor.
    }
  }

  Future<void>? _refreshing;

  Future<void> _refresh() async {
    // Otra pestaña puede haber renovado ya la sesión.
    await _prefs.reload();
    if (_fresh) return;
    final res = await _post('refresh', {
      'refresh_token': _prefs.getString(_kRefresh),
    });
    if (res.statusCode == 200) return _save(res.body);
    if (res.statusCode == 401) await _clear();
    throw Exception('Error ${res.statusCode}');
  }

  bool get _fresh =>
      (_prefs.getInt(_kExpires) ?? 0) -
          DateTime.now().millisecondsSinceEpoch ~/ 1000 >
      60;

  Future<dynamic> _get(String path) => _send('GET', path);

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    if (!_fresh) {
      // El token de refresco es de un solo uso: una renovación a la vez.
      await (_refreshing ??= _refresh().whenComplete(() => _refreshing = null));
    }
    final request = http.Request(method, Uri.parse('$baseUrl/api/$path'))
      ..headers['Authorization'] = 'Bearer ${_prefs.getString(_kAccess)}';
    if (body != null) {
      request.headers.addAll(_json);
      request.body = jsonEncode(body);
    }
    final res = await http.Response.fromStream(await _client.send(request));
    // La cuenta se dio de baja.
    if (res.statusCode == 401) await _clear();
    if (res.statusCode >= 300) {
      throw ApiException.fromResponse(res.statusCode, res.body);
    }
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  String _inClub(String path, String? clubId) =>
      clubId == null ? path : '$path?club_id=$clubId';

  @override
  Future<void> saveTeam({
    String? id,
    required String name,
    required String category,
    String division = '',
  }) => _send('PUT', 'teams/${id ?? const Uuid().v4()}', {
    'name': name,
    'category': category,
    'division': division,
  });

  @override
  Future<List<Category>> listCategories() async => [
    for (final j in await _get('categories') as List<dynamic>)
      Category.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> saveCategory({
    String? id,
    required String name,
    required int football,
  }) => _send('PUT', 'admin/categories/${id ?? const Uuid().v4()}', {
    'name': name,
    'football': football,
  });

  @override
  Future<void> deleteCategory(String id) =>
      _send('DELETE', 'admin/categories/$id');

  @override
  Future<List<RosterPlayer>> listPlayers(String teamId) async => [
    for (final j in await _get('teams/$teamId/players') as List<dynamic>)
      RosterPlayer.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> addPlayers(String teamId, List<RosterPlayer> players) => _send(
    'POST',
    'teams/$teamId/players',
    [for (final p in players) p.toJson()],
  );

  @override
  Future<void> updatePlayer(RosterPlayer player) =>
      _send('PUT', 'players/${player.id}', player.toJson());

  @override
  Future<void> deletePlayer(String id) => _send('DELETE', 'players/$id');

  @override
  Future<List<StaffMember>> listStaff(String teamId) async => [
    for (final j in await _get('teams/$teamId/staff') as List<dynamic>)
      StaffMember.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> saveStaff(String teamId, List<StaffMember> staff) =>
      _send('PUT', 'teams/$teamId/staff', [for (final s in staff) s.toJson()]);

  @override
  Future<void> applyActa(
    MatchInfo match, {
    required int ourScore,
    required int rivalScore,
    required List<ActaLineupEntry> lineup,
  }) => _send('PUT', 'matches/${match.id}', {
    'team_id': match.teamId,
    'opponent': match.opponent,
    'date': match.date.toUtc().toIso8601String(),
    'is_home': match.isHome,
    'competition': match.competition,
    'status': 'finished',
    'period': match.period,
    'our_score': ourScore,
    'rival_score': rivalScore,
    'clock_seconds': match.clockSeconds,
    'paused': false,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
    'lineup': [
      for (final p in lineup)
        {
          'number': p.number,
          'name': p.name,
          'role': p.starter ? 'starter' : 'substitute',
          'on_field': false,
          'sent_off': false,
        },
    ],
  });

  @override
  Future<String> federationPage(String url) async {
    final j = await _send('POST', 'federation-page', {'url': url});
    return (j as Map<String, dynamic>)['html'] as String;
  }

  @override
  Future<List<Club>> listClubs() async => [
    for (final j in await _get('admin/clubs') as List<dynamic>)
      Club.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> createClub(String name) =>
      _send('POST', 'admin/clubs', {'name': name});

  @override
  Future<void> approveClub(String id) =>
      _send('POST', 'admin/clubs/$id/approve');

  @override
  Future<void> rejectClub(String id) => _send('DELETE', 'admin/clubs/$id');

  @override
  Future<void> registerClub({
    required String clubName,
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await _post('register-club', {
      'club_name': clubName,
      'full_name': fullName,
      'email': email,
      'password': password,
      // La pantalla no envía nada sin la casilla marcada.
      'accept_privacy': true,
    });
    if (res.statusCode != 202) throw ApiException(res.statusCode);
  }

  @override
  Future<List<ClubUser>> listUsers(String clubId) async => [
    for (final j in await _get(_inClub('admin/users', clubId)) as List<dynamic>)
      ClubUser.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> createUser({
    required String clubId,
    required String email,
    required String password,
    required String role,
    required String fullName,
  }) => _send('POST', 'admin/users', {
    'club_id': clubId,
    'email': email,
    'password': password,
    'role': role,
    'full_name': fullName,
  });

  @override
  Future<void> updateUser(
    String id, {
    required String role,
    required String fullName,
    String? password,
  }) => _send('PUT', 'admin/users/$id', {
    'role': role,
    'full_name': fullName,
    'password': password,
  });

  @override
  Future<void> deleteUser(String id) => _send('DELETE', 'admin/users/$id');

  @override
  Future<void> setUserTeams(String id, List<String> teamIds) =>
      _send('PUT', 'admin/users/$id/teams', {'team_ids': teamIds});

  /// Consulta [path] periódicamente mientras alguien escucha. Si falla después
  /// de haber cargado, se conservan los últimos datos.
  Stream<List<T>> _poll<T>(
    String path,
    T Function(Map<String, dynamic>) parse,
  ) {
    late final StreamController<List<T>> out;
    Timer? timer;
    var loaded = false;
    var busy = false;

    Future<void> tick() async {
      if (busy || !signedIn) return;
      busy = true;
      try {
        final rows = await _get(path) as List<dynamic>;
        if (out.isClosed) return;
        out.add([for (final r in rows) parse(r as Map<String, dynamic>)]);
        loaded = true;
      } catch (e, st) {
        if (!loaded && !out.isClosed) out.addError(e, st);
      } finally {
        busy = false;
      }
    }

    out = StreamController<List<T>>(
      onListen: () {
        tick();
        timer = Timer.periodic(pollEvery, (_) => tick());
      },
      onCancel: () {
        timer?.cancel();
        out.close();
      },
    );
    return out.stream;
  }

  @override
  Future<Profile?> loadProfile() async {
    if (!signedIn) return null;
    final j = await _get('me') as Map<String, dynamic>;
    return Profile(
      fullName: j['full_name'] as String,
      role: j['role'] as String,
      clubId: j['club_id'] as String?,
      clubName: j['club_name'] as String,
      email: _prefs.getString(_kEmail) ?? '',
    );
  }

  @override
  Stream<List<Team>> watchTeams({String? clubId}) =>
      _poll(_inClub('teams', clubId), Team.fromJson);

  @override
  Stream<List<MatchInfo>> watchMatches({String? clubId}) =>
      _poll(_inClub('matches', clubId), MatchInfo.fromJson);

  @override
  Future<List<LineupPlayer>> listLineup(String matchId) async => [
    for (final j in await _get('matches/$matchId/lineup') as List<dynamic>)
      LineupPlayer.fromJson(j as Map<String, dynamic>),
  ];

  @override
  Future<void> saveMatch({
    required String id,
    required String teamId,
    required String opponent,
    required DateTime date,
    required bool isHome,
    String? competition,
    bool finished = false,
    int ourScore = 0,
    int rivalScore = 0,
  }) => _send('PUT', 'matches/$id', {
    'team_id': teamId,
    'opponent': opponent,
    'date': date.toUtc().toIso8601String(),
    'is_home': isHome,
    'competition': competition,
    'status': finished ? 'finished' : 'scheduled',
    'period': 0,
    'our_score': ourScore,
    'rival_score': rivalScore,
    'clock_seconds': 0,
    'paused': false,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
    'lineup': <Object>[],
  });

  @override
  Stream<List<LineupPlayer>> watchLineup(String matchId) =>
      _poll('matches/$matchId/lineup', LineupPlayer.fromJson);
}
