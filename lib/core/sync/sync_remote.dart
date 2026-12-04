/// Acceso a la nube que necesita el motor de sincronización. La implementación
/// real es `SupabaseSyncRemote`; los tests usan una en memoria.
abstract class SyncRemote {
  /// Inserta o actualiza filas (clave `id`). Las filas ya traen `club_id`.
  Future<void> upsert(String table, List<Map<String, Object?>> rows);

  /// Borrado lógico: pone `deleted_at` a las filas con esos ids.
  Future<void> markDeleted(String table, List<String> ids);

  /// Filas del club cambiadas después de [since] (marca `updated_at` que puso
  /// el servidor, tal cual la devolvió), ordenadas por `updated_at`. Incluye
  /// las borradas (con `deleted_at`). Devuelve como mucho [limit].
  Future<List<Map<String, Object?>>> fetchChanges(
    String table,
    String clubId, {
    String? since,
    required int limit,
  });

  /// Datos del club (`name`, `crest`), o `null` si no existe o no es visible.
  Future<Map<String, Object?>?> fetchClub(String clubId);

  /// Actualiza campos del club (`name`, `crest`). Lo ignora el servidor si el
  /// usuario no es administrador del club.
  Future<void> updateClub(String clubId, Map<String, Object?> fields);
}
