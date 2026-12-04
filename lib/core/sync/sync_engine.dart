import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'sync_remote.dart';
import 'sync_spec.dart';

/// Resumen de una pasada de sincronización.
class SyncResult {
  const SyncResult({this.pushed = 0, this.deleted = 0, this.pulled = 0});
  final int pushed;
  final int deleted;
  final int pulled;
  bool get isEmpty => pushed == 0 && deleted == 0 && pulled == 0;
  @override
  String toString() => 'SyncResult(subidas $pushed, borrados $deleted, bajadas $pulled)';
}

/// Sincroniza la base local (Drift) con la nube.
///
/// 1. **Subida**: las filas marcadas `dirty` por los triggers (ver
///    `sync_schema.dart`) y los borrados anotados en `sync_tombstones`.
/// 2. **Bajada**: los cambios del club con `updated_at` posterior al cursor de
///    cada tabla. Resolución: gana la última escritura; los cambios locales aún
///    sin subir nunca se pisan.
///
/// La base local sigue siendo la fuente de verdad en el campo: nada de lo que
/// hace la app depende de que esta clase funcione.
class SyncEngine {
  SyncEngine(this.db, this.remote, this.clubId, {this.pageSize = 500});

  final AppDatabase db;
  final SyncRemote remote;
  final String clubId;
  final int pageSize;

  bool _running = false;

  /// Una pasada completa (subir y luego bajar). Si ya hay una en marcha no hace
  /// nada. Los errores de red se propagan: la pasada se reintenta más tarde.
  Future<SyncResult> syncOnce() async {
    if (_running) return const SyncResult();
    _running = true;
    try {
      var pushed = 0, deleted = 0, pulled = 0;
      // Ajustes del club (nombre, escudo) y tablas, padres antes que hijos.
      pushed += await _pushSettings();
      for (final t in syncTables) {
        pushed += await _push(t);
      }
      deleted += await _pushTombstones();
      pulled += await _pullClub();
      for (final t in syncTables) {
        pulled += await _pull(t);
      }
      return SyncResult(pushed: pushed, deleted: deleted, pulled: pulled);
    } finally {
      _running = false;
    }
  }

  // ───────────────────────────── metadatos ──────────────────────────────

  Future<String?> _meta(String key) async {
    final r = await db
        .customSelect(
          'SELECT value FROM sync_meta WHERE key = ?',
          variables: [Variable<String>(key)],
        )
        .getSingleOrNull();
    return r?.read<String>('value');
  }

  Future<void> _setMeta(String key, String value) => db.customStatement(
    'INSERT INTO sync_meta(key, value) VALUES (?, ?) '
    'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
    [key, value],
  );

  // ──────────────────────────── conversiones ────────────────────────────

  Object? _toRemote(SyncColumn c, Object? v) {
    if (v == null) return null;
    switch (c.type) {
      case SyncType.bool_:
        return v == 1 || v == true;
      case SyncType.date:
        return DateTime.fromMillisecondsSinceEpoch(
          (v as int) * 1000,
          isUtc: true,
        ).toIso8601String();
      case SyncType.blob:
        return base64Encode(v as Uint8List);
      case SyncType.int_:
      case SyncType.text:
        return v;
    }
  }

  Variable<Object> _toLocal(SyncColumn c, Object? v) {
    if (v == null) return const Variable<Object>(null);
    switch (c.type) {
      case SyncType.bool_:
        return Variable<Object>((v == true || v == 1) ? 1 : 0);
      case SyncType.date:
        return Variable<Object>(
          DateTime.parse(v as String).millisecondsSinceEpoch ~/ 1000,
        );
      case SyncType.blob:
        return Variable<Object>(base64Decode(v as String));
      case SyncType.int_:
        return Variable<Object>((v as num).toInt());
      case SyncType.text:
        return Variable<Object>(v as String);
    }
  }

  // ─────────────────────────────── subida ───────────────────────────────

  Future<int> _push(SyncTable t) async {
    final cols = [
      for (final c in t.columns)
        if (c.fkTable != null)
          '(SELECT p.uuid FROM ${c.fkTable} p WHERE p.id = t.${c.q}) AS ${c.q}'
        else
          't.${c.q} AS ${c.q}',
    ].join(', ');
    final rows = await db
        .customSelect(
          'SELECT t.id AS _lid, t.rev AS _rev, t.uuid AS _uuid, $cols '
          'FROM ${t.name} t WHERE t.dirty = 1 ORDER BY t.id',
        )
        .get();
    if (rows.isEmpty) return 0;

    final payload = <Map<String, Object?>>[];
    final sent = <(int, int)>[]; // (id local, rev leída)
    for (final r in rows) {
      final uuid = r.read<String?>('_uuid');
      if (uuid == null) continue;
      final m = <String, Object?>{'id': uuid, 'club_id': clubId};
      var ok = true;
      for (final c in t.columns) {
        final v = r.data[c.local];
        if (v == null && c.fkTable != null && !c.nullable) {
          ok = false; // el padre aún no tiene uuid: se reintenta luego
          break;
        }
        m[c.remote] = _toRemote(c, v);
      }
      if (!ok) continue;
      payload.add(m);
      sent.add((r.read<int>('_lid'), r.read<int>('_rev')));
    }

    for (var i = 0; i < payload.length; i += 200) {
      final end = i + 200 > payload.length ? payload.length : i + 200;
      await remote.upsert(t.name, payload.sublist(i, end));
    }
    // Se marca como limpia solo si nadie la tocó mientras tanto (`rev`).
    for (final (id, rev) in sent) {
      await db.customUpdate(
        'UPDATE ${t.name} SET dirty = 0 WHERE id = ? AND rev = ?',
        variables: [Variable<int>(id), Variable<int>(rev)],
      );
    }
    return sent.length;
  }

  Future<int> _pushTombstones() async {
    final rows = await db
        .customSelect(
          'SELECT id, table_name, uuid FROM sync_tombstones ORDER BY id',
        )
        .get();
    if (rows.isEmpty) return 0;
    final byTable = <String, List<String>>{};
    var crestCleared = false;
    for (final r in rows) {
      final table = r.read<String>('table_name');
      final uuid = r.read<String>('uuid');
      if (table == 'app_settings') {
        if (uuid == 'club_crest') crestCleared = true;
        continue;
      }
      (byTable[table] ??= []).add(uuid);
    }
    // Hijos antes que padres no es necesario: es un borrado lógico (UPDATE).
    for (final e in byTable.entries) {
      for (var i = 0; i < e.value.length; i += 200) {
        final end = i + 200 > e.value.length ? e.value.length : i + 200;
        await remote.markDeleted(e.key, e.value.sublist(i, end));
      }
    }
    if (crestCleared) await remote.updateClub(clubId, {'crest': null});
    final maxId = rows.last.read<int>('id');
    await db.customUpdate(
      'DELETE FROM sync_tombstones WHERE id <= ?',
      variables: [Variable<int>(maxId)],
    );
    return rows.length;
  }

  Future<int> _pushSettings() async {
    final rows = await db
        .customSelect(
          'SELECT "key", value, rev FROM app_settings WHERE dirty = 1',
        )
        .get();
    if (rows.isEmpty) return 0;
    final fields = <String, Object?>{};
    for (final r in rows) {
      switch (r.read<String>('key')) {
        case 'club_name':
          fields['name'] = r.read<String>('value');
        case 'club_crest':
          fields['crest'] = r.read<String>('value');
      }
    }
    if (fields.isNotEmpty) await remote.updateClub(clubId, fields);
    for (final r in rows) {
      await db.customUpdate(
        'UPDATE app_settings SET dirty = 0 WHERE "key" = ? AND rev = ?',
        variables: [
          Variable<String>(r.read<String>('key')),
          Variable<int>(r.read<int>('rev')),
        ],
      );
    }
    return rows.length;
  }

  // ─────────────────────────────── bajada ───────────────────────────────

  Future<int> _pullClub() async {
    final club = await remote.fetchClub(clubId);
    if (club == null) return 0;
    var changed = 0;
    await db.transaction(() async {
      await _setMeta('applying', '1');
      Future<bool> dirty(String key) async {
        final r = await db
            .customSelect(
              'SELECT dirty FROM app_settings WHERE "key" = ?',
              variables: [Variable<String>(key)],
            )
            .getSingleOrNull();
        return r != null && r.read<int>('dirty') == 1;
      }

      Future<void> apply(String key, Object? value) async {
        if (await dirty(key)) return; // el cambio local pendiente gana
        if (value == null || (value is String && value.isEmpty)) {
          changed += await db.customUpdate(
            'DELETE FROM app_settings WHERE "key" = ?',
            variables: [Variable<String>(key)],
            updates: {db.appSettings},
            updateKind: UpdateKind.delete,
          );
        } else {
          changed += await db.customUpdate(
            'INSERT INTO app_settings("key", value, dirty, rev) '
            'VALUES (?, ?, 0, 0) ON CONFLICT("key") DO UPDATE SET '
            'value = excluded.value, dirty = 0 '
            'WHERE app_settings.value <> excluded.value',
            variables: [Variable<String>(key), Variable<String>(value as String)],
            updates: {db.appSettings},
          );
        }
      }

      await apply('club_name', club['name']);
      await apply('club_crest', club['crest']);
      await _setMeta('applying', '0');
    });
    return changed;
  }

  Future<int> _pull(SyncTable t) async {
    var total = 0;
    while (true) {
      final cursor = await _meta('cursor:${t.name}');
      final page = await remote.fetchChanges(
        t.name,
        clubId,
        since: cursor,
        limit: pageSize,
      );
      if (page.isEmpty) break;
      await db.transaction(() async {
        await _setMeta('applying', '1');
        for (final row in page) {
          if (await _applyRow(t, row)) total++;
        }
        await _setMeta('applying', '0');
        await _setMeta('cursor:${t.name}', page.last['updated_at']! as String);
      });
      if (page.length < pageSize) break;
    }
    return total;
  }

  Future<int?> _localId(String table, Object? uuid) async {
    if (uuid == null) return null;
    final r = await db
        .customSelect(
          'SELECT id FROM $table WHERE uuid = ?',
          variables: [Variable<String>(uuid as String)],
        )
        .getSingleOrNull();
    return r?.read<int>('id');
  }

  /// Aplica una fila llegada de la nube. Devuelve `true` si cambió algo.
  Future<bool> _applyRow(SyncTable t, Map<String, Object?> row) async {
    final uuid = row['id']! as String;
    final existing = await db
        .customSelect(
          'SELECT dirty FROM ${t.name} WHERE uuid = ?',
          variables: [Variable<String>(uuid)],
        )
        .getSingleOrNull();
    if (existing != null && existing.read<int>('dirty') == 1) {
      return false; // cambio local pendiente: gana y se subirá en su turno
    }

    if (row['deleted_at'] != null) {
      if (existing == null) return false;
      await db.customUpdate(
        'DELETE FROM ${t.name} WHERE uuid = ?',
        variables: [Variable<String>(uuid)],
        updates: {_tableInfo(t.name)},
        updateKind: UpdateKind.delete,
      );
      return true;
    }

    final values = <Variable<Object>>[];
    for (final c in t.columns) {
      final v = row[c.remote];
      if (c.fkTable != null) {
        final id = await _localId(c.fkTable!, v);
        if (id == null && !c.nullable) return false; // padre desconocido
        values.add(id == null ? const Variable<Object>(null) : Variable<Object>(id));
      } else {
        values.add(_toLocal(c, v));
      }
    }
    final names = t.columns.map((c) => c.q).join(', ');
    final marks = List.filled(t.columns.length, '?').join(', ');
    final sets = t.columns.map((c) => '${c.q} = excluded.${c.q}').join(', ');
    await db.customUpdate(
      'INSERT INTO ${t.name} (uuid, dirty, rev, $names) VALUES (?, 0, 0, $marks) '
      'ON CONFLICT(uuid) DO UPDATE SET $sets, dirty = 0',
      variables: [Variable<String>(uuid), ...values],
      updates: {_tableInfo(t.name)},
    );
    return true;
  }

  TableInfo _tableInfo(String name) =>
      db.allTables.firstWhere((t) => t.actualTableName == name);

  // ───────────────────────────── utilidades ─────────────────────────────

  /// Número de filas y borrados pendientes de subir (para mostrarlo en la UI).
  static Future<int> pendingCount(AppDatabase db) async {
    var n = 0;
    for (final t in [...syncTables.map((e) => e.name), 'app_settings']) {
      final r = await db
          .customSelect('SELECT COUNT(*) AS n FROM $t WHERE dirty = 1')
          .getSingle();
      n += r.read<int>('n');
    }
    final r = await db
        .customSelect('SELECT COUNT(*) AS n FROM sync_tombstones')
        .getSingle();
    return n + r.read<int>('n');
  }

  /// Borra todos los datos locales y los cursores (al cambiar de club o de
  /// cuenta en el mismo dispositivo). No genera borrados que subir.
  static Future<void> wipeLocalData(AppDatabase db) async {
    await db.transaction(() async {
      await db.customStatement(
        "UPDATE sync_meta SET value = '1' WHERE key = 'applying'",
      );
      for (final t in syncTables.reversed) {
        await db.customStatement('DELETE FROM ${t.name}');
      }
      await db.customStatement('DELETE FROM app_settings');
      await db.customStatement('DELETE FROM sync_tombstones');
      await db.customStatement(
        "DELETE FROM sync_meta WHERE key LIKE 'cursor:%'",
      );
      await db.customStatement(
        "UPDATE sync_meta SET value = '0' WHERE key = 'applying'",
      );
    });
  }
}
