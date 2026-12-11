import 'dart:convert';
import 'dart:math';

import '../../match_live/domain/live_match.dart';
import '../../match_live/domain/live_repository.dart';
import '../../match_setup/domain/match_repository.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../teams/domain/team.dart' as d;
import '../../teams/domain/team_repository.dart';
import 'api_client.dart';

/// Sincroniza con el panel: descarga los equipos asignados al entrenador y sube
/// equipos, partidos y alineaciones.
/// Los ids locales (enteros) se asignan a UUID guardados en los ajustes.
class SyncService {
  SyncService(this._rest, {Random? random})
    : _random = random ?? Random.secure();
  final ApiClient _rest;
  final Random _random;

  Future<bool> get enabled async =>
      ApiClient.configured && await _rest.signedIn;

  String _uuid() {
    final b = List<int>.generate(16, (_) => _random.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    String h(int s, int e) =>
        b.sublist(s, e).map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h(0, 4)}-${h(4, 6)}-${h(6, 8)}-${h(8, 10)}-${h(10, 16)}';
  }

  Future<String> _remoteId(String kind, int localId) async {
    final key = 'sync.$kind.$localId';
    final saved = await _rest.getSetting(key);
    if (saved != null) return saved;
    final id = _uuid();
    await _rest.setSetting(key, id);
    return id;
  }

  // Nombre y categoría tal como quedaron en la última sincronización. Dice
  // quién ha cambiado un equipo desde entonces: el móvil o el panel.
  static String _snapshot(String name, String category) =>
      jsonEncode([name, category]);

  /// Trae los equipos que el entrenador tiene asignados (los que haya creado el
  /// club incluidos), con los jugadores que el club haya dado de alta. Devuelve
  /// cuántos equipos se han añadido a este móvil.
  Future<int> pullTeams(TeamRepository teams) async {
    final club = await _rest.getSetting(ApiClient.kClub);
    if (club == null) throw const SyncException('Sesión no iniciada.');
    final remote = await _rest.getList('teams');
    await _pullCategories();

    // Equipos de este móvil ya enlazados con este club, y los todavía libres.
    final linked = <String, d.Team>{};
    final free = <d.Team>[];
    for (final team in await teams.watchTeams().first) {
      final owner = await _rest.getSetting('sync.teamclub.${team.id}');
      final id = await _rest.getSetting('sync.team.${team.id}');
      if (owner == null) {
        free.add(team);
      } else if (owner == club && id != null) {
        linked[id] = team;
      }
    }

    var added = 0;
    for (final row in remote) {
      final id = row['id'] as String;
      var name = (row['name'] as String).trim();
      // La app admite 80 caracteres.
      if (name.length > 80) name = name.substring(0, 80).trim();
      if (name.isEmpty) continue;
      final category = row['category'] as String? ?? '';
      final snapshot = _snapshot(name, category);

      final local = linked.remove(id);
      if (local != null) {
        final key = 'sync.teamsnapshot.${local.id}';
        final last = await _rest.getSetting(key);
        // Cambiado en el panel y no en el móvil: manda el panel.
        if (last == _snapshot(local.name, local.category) && last != snapshot) {
          await teams.saveTeam(
            d.Team(id: local.id, name: name, category: category),
          );
          await _rest.setSetting(key, snapshot);
        }
        await _pullPlayers(teams, local.id!, id);
        continue;
      }

      // Si el entrenador ya lo había creado a mano, se usa ese y no se duplica.
      final same = free
          .where(
            (t) =>
                t.name.trim().toLowerCase() == name.toLowerCase() &&
                (t.category == category ||
                    t.category.isEmpty ||
                    category.isEmpty),
          )
          .firstOrNull;
      final int localId;
      if (same != null) {
        free.remove(same);
        localId = same.id!;
        await teams.saveTeam(
          d.Team(id: localId, name: name, category: category),
        );
      } else {
        localId = await teams.saveTeam(d.Team(name: name, category: category));
        added++;
      }
      await _rest.setSetting('sync.team.$localId', id);
      await _rest.setSetting('sync.teamclub.$localId', club);
      await _rest.setSetting('sync.teamsnapshot.$localId', snapshot);
      await _pullPlayers(teams, localId, id);
    }

    // Los que el panel ya no devuelve se volverán a enviar, y la API decidirá.
    for (final team in linked.values) {
      await _rest.setSetting('sync.teamsnapshot.${team.id}', null);
    }
    return added;
  }

  /// Catálogo de categorías (fútbol 7 u 11). Si falla, se conserva el que haya.
  Future<void> _pullCategories() async {
    try {
      final rows = await _rest.getList('categories');
      if (rows.isEmpty) return;
      await _rest.setSetting(
        d.categoriesSettingKey,
        d.encodeCategories([
          for (final r in rows)
            d.TeamCategory(r['name'] as String, r['football'] as int),
        ]),
      );
    } catch (_) {
      // Una API anterior no tiene catálogo.
    }
  }

  static String _playerSnapshot(d.Player p) =>
      jsonEncode([p.firstName, p.lastName, p.defaultNumber, p.position]);

  /// Nombre sin mayúsculas ni tildes, para reconocer a quien ya estaba.
  static String _nameKey(String name) {
    var s = name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    const from = 'áéíóúü';
    const to = 'aeiouu';
    for (var i = 0; i < from.length; i++) {
      s = s.replaceAll(from[i], to[i]);
    }
    return s;
  }

  /// Altas, cambios y bajas hechos por el club en la plantilla. Los jugadores
  /// añadidos en el móvil no se tocan, y las fotos se conservan.
  Future<void> _pullPlayers(
    TeamRepository teams,
    int teamId,
    String remoteTeam,
  ) async {
    final remote = await _rest.getList('teams/$remoteTeam/players');
    final linked = <String, d.Player>{};
    final free = <d.Player>[];
    for (final p in await teams.watchPlayers(teamId).first) {
      final id = await _rest.getSetting('sync.player.${p.id}');
      if (id == null) {
        free.add(p);
      } else {
        linked[id] = p;
      }
    }

    for (final row in remote) {
      final id = row['id'] as String;
      var first = (row['first_name'] as String).trim();
      if (first.length > 80) first = first.substring(0, 80).trim();
      if (first.isEmpty) continue;
      final last = (row['last_name'] as String? ?? '').trim();
      var local = linked.remove(id);
      final isLinked = local != null;
      if (local == null) {
        final name = _nameKey('$first $last');
        local = free.where((p) => _nameKey(p.fullName) == name).firstOrNull;
        free.remove(local);
      }
      final player = d.Player(
        id: local?.id,
        teamId: teamId,
        firstName: first,
        lastName: last,
        defaultNumber: row['number'] as int,
        position: row['position'] as String? ?? local?.position,
        photo: local?.photo,
        active: local?.active ?? true,
        birthDate: local?.birthDate,
        playerCode: local?.playerCode,
      );
      final snapshot = _playerSnapshot(player);
      if (isLinked) {
        // Igual que con los equipos: solo si en el móvil no se ha tocado.
        final key = 'sync.playersnapshot.${local!.id}';
        final before = await _rest.getSetting(key);
        if (before != _playerSnapshot(local) || before == snapshot) continue;
        await teams.savePlayer(player, checkUnique: false);
        await _rest.setSetting(key, snapshot);
      } else {
        final localId = await teams.savePlayer(player, checkUnique: false);
        await _rest.setSetting('sync.player.$localId', id);
        await _rest.setSetting('sync.playersnapshot.$localId', snapshot);
      }
    }

    // Dados de baja en el panel: se desactivan, sin borrar su historial.
    for (final p in linked.values) {
      await teams.savePlayer(p.copyWith(active: false), checkUnique: false);
      await _rest.setSetting('sync.player.${p.id}', null);
    }
  }

  Future<String> pushTeam(d.Team team) async {
    // Un equipo ya subido a un club no se copia nunca a otro, aunque en este
    // móvil se inicie sesión con una cuenta distinta.
    final club = await _rest.getSetting(ApiClient.kClub);
    if (club == null) throw const SyncException('Sesión no iniciada.');
    final clubKey = 'sync.teamclub.${team.id}';
    final linked = await _rest.getSetting(clubKey);
    if (linked != null && linked != club) {
      throw const ForbiddenSyncException('Ese equipo pertenece a otro club.');
    }
    final id = await _remoteId('team', team.id!);
    // Sin cambios en el móvil no se envía, para no pisar los del panel.
    final snapshotKey = 'sync.teamsnapshot.${team.id}';
    final snapshot = _snapshot(team.name, team.category);
    if (await _rest.getSetting(snapshotKey) == snapshot) return id;
    await _rest.put('teams/$id', {
      'name': team.name,
      'category': team.category,
    });
    await _rest.setSetting(clubKey, club);
    await _rest.setSetting(snapshotKey, snapshot);
    return id;
  }

  /// Sube el partido (con su marcador y reloj) y reemplaza su alineación.
  Future<void> pushMatch(LiveMatch live, d.Team team, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final teamId = await pushTeam(team);
    final matchId = await _remoteId('match', live.info.id!);
    final phase = live.clock.phase;
    await _rest.put('matches/$matchId', {
      'team_id': teamId,
      'opponent': live.info.opponent,
      'date': live.info.date.toUtc().toIso8601String(),
      'is_home': live.info.isHome,
      'competition': live.info.competition,
      'status': live.info.status.name,
      'period': live.clock.current?.index ?? 0,
      'our_score': live.ourScore,
      'rival_score': live.rivalScore,
      'clock_seconds': live.clock.secondAt(at),
      'paused':
          phase == ClockPhase.paused || phase == ClockPhase.betweenPeriods,
      'updated_at': at.toUtc().toIso8601String(),
      'lineup': [
        for (final p in live.players)
          {
            'number': p.number,
            'name': '${p.player.firstName} ${p.player.lastName}'.trim(),
            'position': p.player.position,
            'role': p.role.name,
            'on_field': p.isOnField(live.clock),
            'sent_off': p.sentOff,
          },
      ],
    });
  }

  /// Descarga los equipos asignados y sube equipos y partidos pendientes o en
  /// juego. Devuelve cuántos equipos se añadieron, cuántos partidos se subieron
  /// y cuántos equipos se omitieron por no tener permiso sobre ellos.
  Future<({int added, int matches, int skipped})> syncAll({
    required TeamRepository teams,
    required MatchRepository matches,
    required LiveMatchRepository live,
  }) async {
    final added = await pullTeams(teams);
    var count = 0;
    var skipped = 0;
    for (final team in await teams.watchTeams().first) {
      try {
        await pushTeam(team);
        for (final m in await matches.watchMatches(team.id!).first) {
          if (m.status == MatchStatus.finished || m.id == null) continue;
          await pushMatch(await live.load(m.id!), team);
          count++;
        }
      } on ForbiddenSyncException {
        skipped++;
      }
    }
    return (added: added, matches: count, skipped: skipped);
  }
}
