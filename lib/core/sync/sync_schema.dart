import 'package:drift/drift.dart';

import 'sync_spec.dart';

/// Expresión SQL que genera un UUID v4 (para rellenar filas ya existentes al
/// migrar; las filas nuevas lo reciben desde Dart).
const _uuidSql =
    "lower(hex(randomblob(4)))||'-'||lower(hex(randomblob(2)))||'-4'||"
    "substr(lower(hex(randomblob(2))),2)||'-'||"
    "substr('89ab',abs(random())%4+1,1)||substr(lower(hex(randomblob(2))),2)"
    "||'-'||lower(hex(randomblob(6)))";

/// Condición de los triggers: no marcar nada mientras la sincronización está
/// aplicando cambios llegados de la nube.
const _notApplying =
    "IFNULL((SELECT value FROM sync_meta WHERE key = 'applying'), '0') <> '1'";

/// Crea (si no existen) las tablas auxiliares, los índices únicos de `uuid` y
/// los triggers que marcan como pendiente (`dirty`) todo cambio local y
/// registran los borrados en `sync_tombstones`.
///
/// Es idempotente: se llama al crear la base y al migrar a la versión 6.
Future<void> installSyncSchema(DatabaseConnectionUser db) async {
  await db.customStatement(
    'CREATE TABLE IF NOT EXISTS sync_meta ('
    'key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
  );
  await db.customStatement(
    "INSERT OR IGNORE INTO sync_meta(key, value) VALUES ('applying', '0')",
  );
  await db.customStatement(
    'CREATE TABLE IF NOT EXISTS sync_tombstones ('
    'id INTEGER PRIMARY KEY AUTOINCREMENT, '
    'table_name TEXT NOT NULL, uuid TEXT NOT NULL)',
  );

  for (final t in syncTables) {
    await db.customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_${t.name}_uuid '
      'ON ${t.name}(uuid)',
    );
    await db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_${t.name}_dirty ON ${t.name}(dirty)',
    );
    await _triggers(db, t.name, deleteKey: 'OLD.uuid', onlyIfUuid: true);
  }
  // Ajustes: la clave es la identidad.
  await _triggers(db, 'app_settings', deleteKey: 'OLD."key"');
}

Future<void> _triggers(
  DatabaseConnectionUser db,
  String table, {
  required String deleteKey,
  bool onlyIfUuid = false,
}) async {
  // Cualquier UPDATE hecho por la app (que no toque dirty/rev) marca la fila
  // como pendiente y sube su revisión.
  await db.customStatement(
    'CREATE TRIGGER IF NOT EXISTS sync_${table}_au AFTER UPDATE ON $table '
    'WHEN NEW.dirty IS OLD.dirty AND NEW.rev IS OLD.rev AND $_notApplying '
    'BEGIN UPDATE $table SET dirty = 1, rev = rev + 1 '
    'WHERE rowid = NEW.rowid; END',
  );
  // Los borrados (también los de cascada) se anotan para subirlos.
  await db.customStatement(
    'CREATE TRIGGER IF NOT EXISTS sync_${table}_ad AFTER DELETE ON $table '
    'WHEN ${onlyIfUuid ? 'OLD.uuid IS NOT NULL AND ' : ''}$_notApplying '
    "BEGIN INSERT INTO sync_tombstones(table_name, uuid) "
    "VALUES ('$table', $deleteKey); END",
  );
}

/// Migración v5 → v6: añade las columnas de sincronización a las tablas ya
/// existentes, rellena los uuid y instala triggers e índices. Las filas
/// existentes quedan como pendientes de subir (`dirty` = 1 por defecto).
Future<void> migrateToSyncSchema(DatabaseConnectionUser db) async {
  // Tolerante: si la tabla se acaba de crear en esta misma migración (p. ej.
  // `app_settings` al venir de la v2) ya trae las columnas.
  Future<void> addColumn(String table, String ddl) async {
    final name = ddl.split(' ').first;
    final cols = await db.customSelect('PRAGMA table_info($table)').get();
    if (cols.any((r) => r.read<String>('name') == name)) return;
    await db.customStatement('ALTER TABLE $table ADD COLUMN $ddl');
  }

  for (final t in syncTables) {
    await addColumn(t.name, 'uuid TEXT NULL');
    await addColumn(t.name, 'dirty INTEGER NOT NULL DEFAULT 1');
    await addColumn(t.name, 'rev INTEGER NOT NULL DEFAULT 0');
  }
  await addColumn('app_settings', 'dirty INTEGER NOT NULL DEFAULT 1');
  await addColumn('app_settings', 'rev INTEGER NOT NULL DEFAULT 0');

  for (final t in syncTables) {
    await db.customStatement(
      'UPDATE ${t.name} SET uuid = ($_uuidSql) WHERE uuid IS NULL',
    );
  }
  await installSyncSchema(db);
}
