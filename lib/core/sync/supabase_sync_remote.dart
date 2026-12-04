import 'package:supabase_flutter/supabase_flutter.dart';

import 'sync_remote.dart';

/// Implementación de [SyncRemote] sobre Supabase (Postgres + RLS). Los permisos
/// los aplica el servidor: aquí solo se lanzan las consultas.
class SupabaseSyncRemote implements SyncRemote {
  SupabaseSyncRemote(this._client);
  final SupabaseClient _client;

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return;
    await _client.from(table).upsert(rows, onConflict: 'id');
  }

  @override
  Future<void> markDeleted(String table, List<String> ids) async {
    if (ids.isEmpty) return;
    await _client
        .from(table)
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .inFilter('id', ids);
  }

  @override
  Future<List<Map<String, Object?>>> fetchChanges(
    String table,
    String clubId, {
    String? since,
    required int limit,
  }) async {
    var q = _client.from(table).select().eq('club_id', clubId);
    if (since != null) q = q.gt('updated_at', since);
    final rows = await q.order('updated_at', ascending: true).limit(limit);
    return [for (final r in rows) Map<String, Object?>.from(r)];
  }

  @override
  Future<Map<String, Object?>?> fetchClub(String clubId) async {
    final r = await _client
        .from('clubs')
        .select('name, crest')
        .eq('id', clubId)
        .maybeSingle();
    return r == null ? null : Map<String, Object?>.from(r);
  }

  @override
  Future<void> updateClub(String clubId, Map<String, Object?> fields) async {
    if (fields.isEmpty) return;
    // Si el usuario no es admin, RLS no deja ninguna fila que actualizar: no es
    // un error (el entrenador simplemente no cambia el club).
    await _client.from('clubs').update(fields).eq('id', clubId);
  }
}
