import 'package:banquillo/core/sync/sync_remote.dart';

/// Nube en memoria para los tests: imita lo esencial de Supabase (marca
/// `updated_at` puesta por el "servidor", borrado lógico, club).
class FakeSyncRemote implements SyncRemote {
  final Map<String, Map<String, Map<String, Object?>>> tables = {};
  Map<String, Object?> club = {'name': null, 'crest': null};
  int _tick = 0;
  int upsertCalls = 0;
  bool offline = false;

  String _stamp() => DateTime.utc(
    2026,
    1,
    1,
  ).add(Duration(microseconds: ++_tick)).toIso8601String();

  void _check() {
    if (offline) throw Exception('sin red');
  }

  Map<String, Map<String, Object?>> _t(String name) =>
      tables.putIfAbsent(name, () => {});

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) async {
    _check();
    upsertCalls++;
    for (final r in rows) {
      final id = r['id']! as String;
      final old = _t(table)[id];
      _t(table)[id] = {
        ...?old,
        ...r,
        'deleted_at': old?['deleted_at'],
        'updated_at': _stamp(),
      };
    }
  }

  @override
  Future<void> markDeleted(String table, List<String> ids) async {
    _check();
    for (final id in ids) {
      final row = _t(table)[id];
      if (row == null) continue;
      row['deleted_at'] = _stamp();
      row['updated_at'] = _stamp();
    }
  }

  @override
  Future<List<Map<String, Object?>>> fetchChanges(
    String table,
    String clubId, {
    String? since,
    required int limit,
  }) async {
    _check();
    final rows = _t(table).values
        .where((r) => r['club_id'] == clubId)
        .where(
          (r) =>
              since == null || (r['updated_at']! as String).compareTo(since) > 0,
        )
        .toList()
      ..sort(
        (a, b) =>
            (a['updated_at']! as String).compareTo(b['updated_at']! as String),
      );
    return rows.take(limit).map((r) => Map<String, Object?>.from(r)).toList();
  }

  @override
  Future<Map<String, Object?>?> fetchClub(String clubId) async {
    _check();
    return Map<String, Object?>.from(club);
  }

  @override
  Future<void> updateClub(String clubId, Map<String, Object?> fields) async {
    _check();
    club = {...club, ...fields};
  }

  /// Filas vivas (sin borrado lógico) de una tabla.
  List<Map<String, Object?>> live(String table) =>
      _t(table).values.where((r) => r['deleted_at'] == null).toList();
}
