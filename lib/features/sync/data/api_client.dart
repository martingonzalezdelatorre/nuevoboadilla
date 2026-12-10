import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/database/app_database.dart';

/// Dirección de la API (carpeta `server/`), que se pasa al compilar:
/// `--dart-define=API_URL=https://...`. Sin ella la sincronización queda
/// desactivada y la app funciona igual que antes (solo local).
const apiUrl = String.fromEnvironment('API_URL');

class SyncException implements Exception {
  const SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// La cuenta conectada no puede escribir en ese equipo.
class ForbiddenSyncException extends SyncException {
  const ForbiddenSyncException(super.message);
}

/// Cliente mínimo de la API sobre `http`. La sesión se guarda en la tabla de
/// ajustes.
class ApiClient {
  ApiClient(this._db, {http.Client? client, this.baseUrl = apiUrl})
    : _client = client ?? http.Client();
  final AppDatabase _db;
  final http.Client _client;
  final String baseUrl;

  static bool get configured => apiUrl.isNotEmpty;

  static const _kAccess = 'sync.access';
  static const _kRefresh = 'sync.refresh';
  static const _kExpires = 'sync.expires';
  static const kClub = 'sync.club';
  static const kClubName = 'sync.clubName';
  static const kEmail = 'sync.email';
  static const kUserName = 'sync.userName';
  static const kRole = 'sync.role';

  // ---------------------------------------------------------- ajustes ---

  Future<String?> getSetting(String key) async {
    final r = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return r?.value;
  }

  Future<void> setSetting(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: key, value: value),
          );
    }
  }

  Stream<String?> watchSetting(String key) {
    final q = _db.select(_db.appSettings)..where((s) => s.key.equals(key));
    return q.watchSingleOrNull().map((r) => r?.value);
  }

  // ------------------------------------------------------------- auth ---

  static const _json = {'Content-Type': 'application/json'};

  Future<http.Response> _auth(String action, Map<String, dynamic> body) =>
      _client.post(
        Uri.parse('$baseUrl/auth/$action'),
        headers: _json,
        body: jsonEncode(body),
      );

  /// Alta pública de un club: queda pendiente hasta que lo aprueba el
  /// administrador, así que no inicia sesión.
  Future<void> registerClub({
    required String club,
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _auth('register-club', {
      'club_name': club,
      'full_name': name,
      'email': email,
      'password': password,
      'accept_privacy': true,
    });
    if (res.statusCode == 409) {
      throw const SyncException(
        'Ya hay un club con ese nombre o una cuenta con ese correo.',
      );
    }
    if (res.statusCode == 429) {
      throw const SyncException(
        'Demasiados intentos. Prueba dentro de un rato.',
      );
    }
    if (res.statusCode != 202) throw SyncException('Error ${res.statusCode}');
  }

  /// Pide el correo de recuperación. La API responde igual exista o no la
  /// cuenta, así que solo falla por conexión o exceso de intentos.
  Future<void> forgotPassword(String email) async {
    final res = await _auth('forgot-password', {'email': email.trim()});
    if (res.statusCode == 429) {
      throw const SyncException('Demasiados intentos. Prueba más tarde.');
    }
    if (res.statusCode != 202) throw SyncException('Error ${res.statusCode}');
  }

  Future<void> signIn(String email, String password) async {
    final res = await _auth('login', {
      'email': email.trim(),
      'password': password,
    });
    if (res.statusCode == 401) {
      throw const SyncException('Correo o contraseña incorrectos.');
    }
    if (res.statusCode != 200) throw SyncException('Error ${res.statusCode}');
    final session = jsonDecode(res.body) as Map<String, dynamic>;
    final profile = session['profile'] as Map<String, dynamic>;
    // Solo los entrenadores pueden subir datos.
    if (profile['role'] != 'trainer') {
      await _auth('logout', {'refresh_token': session['refresh_token']});
      throw const SyncException('Usa una cuenta de entrenador.');
    }
    await _saveSession(session);
    await setSetting(kClub, profile['club_id'] as String);
    await setSetting(kClubName, profile['club_name'] as String);
    await setSetting(kEmail, email.trim());
    await setSetting(kUserName, profile['full_name'] as String? ?? '');
    await setSetting(kRole, profile['role'] as String);
  }

  /// Cambia el nombre de la cuenta, en el servidor y en el dispositivo.
  Future<void> updateName(String name) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/api/me'),
      headers: {..._json, 'Authorization': 'Bearer ${await _token()}'},
      body: jsonEncode({'full_name': name.trim()}),
    );
    if (res.statusCode != 204) throw SyncException('Error ${res.statusCode}');
    await setSetting(kUserName, name.trim());
  }

  /// Cambia la contraseña; el servidor pide la actual.
  Future<void> changePassword(String current, String next) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/api/me/password'),
      headers: {..._json, 'Authorization': 'Bearer ${await _token()}'},
      body: jsonEncode({
        'current_password': current,
        'new_password': next,
        'refresh_token': await getSetting(_kRefresh),
      }),
    );
    if (res.statusCode == 403) {
      throw const SyncException('La contraseña actual no es correcta.');
    }
    if (res.statusCode == 400) {
      throw const SyncException(
        'La contraseña nueva debe tener entre 8 y 128 caracteres.',
      );
    }
    if (res.statusCode != 204) throw SyncException('Error ${res.statusCode}');
  }

  Future<void> signOut() async {
    final refresh = await getSetting(_kRefresh);
    for (final k in [
      _kAccess,
      _kRefresh,
      _kExpires,
      kClub,
      kClubName,
      kEmail,
      kUserName,
      kRole,
    ]) {
      await setSetting(k, null);
    }
    if (refresh == null) return;
    try {
      await _auth('logout', {'refresh_token': refresh});
    } catch (_) {
      // Sin conexión: el token caducará solo en el servidor.
    }
  }

  Future<void> _saveSession(Map<String, dynamic> j) async {
    await setSetting(_kAccess, j['access_token'] as String);
    await setSetting(_kRefresh, j['refresh_token'] as String);
    await setSetting(_kExpires, '${j['expires_at']}');
  }

  Future<String>? _refreshing;

  Future<String> _token() async {
    final access = await getSetting(_kAccess);
    if (access == null) throw const SyncException('Sesión no iniciada.');
    final exp = int.tryParse(await getSetting(_kExpires) ?? '') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (exp - now > 60) return access;
    // El token de refresco es de un solo uso: una única renovación a la vez.
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<String> _refresh() async {
    final res = await _auth('refresh', {
      'refresh_token': await getSetting(_kRefresh),
    });
    if (res.statusCode == 401) {
      await signOut();
      throw const SyncException('La sesión caducó. Vuelve a iniciarla.');
    }
    if (res.statusCode != 200) throw SyncException('Error ${res.statusCode}');
    final session = jsonDecode(res.body) as Map<String, dynamic>;
    await _saveSession(session);
    return session['access_token'] as String;
  }

  Future<bool> get signedIn async => await getSetting(_kAccess) != null;

  // -------------------------------------------------------------- REST ---

  /// Lee la lista de `/api/[path]`.
  Future<List<Map<String, dynamic>>> getList(String path) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/api/$path'),
      headers: {'Authorization': 'Bearer ${await _token()}'},
    );
    if (res.statusCode != 200) {
      throw SyncException(
        'No se pudieron descargar los datos (${res.statusCode}).',
      );
    }
    return (jsonDecode(utf8.decode(res.bodyBytes)) as List)
        .cast<Map<String, dynamic>>();
  }

  /// Crea o actualiza el recurso de `/api/[path]`.
  Future<void> put(String path, Map<String, dynamic> body) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/api/$path'),
      headers: {..._json, 'Authorization': 'Bearer ${await _token()}'},
      body: jsonEncode(body),
    );
    if (res.statusCode == 403) {
      throw const ForbiddenSyncException('No tienes asignado ese equipo.');
    }
    if (res.statusCode >= 300) {
      throw SyncException(
        'No se pudieron subir los datos (${res.statusCode}).',
      );
    }
  }
}
