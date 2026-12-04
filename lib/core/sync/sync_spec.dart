// Descripción de qué tablas se sincronizan y cómo se llaman sus columnas en la
// nube. Es el contrato con `banquillo-admin/supabase/migrations/*_init.sql`.

/// Tipo de una columna local, para convertirla de/hacia JSON.
enum SyncType {
  int_,
  text,
  bool_, // 0/1 local, bool en la nube
  date, // segundos Unix local (Drift), timestamptz ISO-8601 en la nube
  blob, // bytes local, base64 (texto) en la nube
}

class SyncColumn {
  const SyncColumn(
    this.local,
    this.type, {
    String? remote,
    this.fkTable,
    this.nullable = true,
  }) : remote = remote ?? local;

  /// Nombre SQL de la columna local.
  final String local;
  final String remote;
  final SyncType type;

  /// Si es una clave ajena a otra tabla sincronizada (el id local se cambia por
  /// el uuid de la fila referenciada, y al revés).
  final String? fkTable;
  final bool nullable;

  /// Expresión SQL entrecomillada de la columna local.
  String get q => '"$local"';
}

class SyncTable {
  const SyncTable(this.name, this.columns);

  /// Nombre de la tabla (igual en local y en la nube).
  final String name;
  final List<SyncColumn> columns;
}

/// Tablas sincronizadas, en orden de dependencias (los padres antes que los
/// hijos). Al subir se respeta este orden y al bajar también.
const syncTables = <SyncTable>[
  SyncTable('teams', [
    SyncColumn('name', SyncType.text, nullable: false),
    SyncColumn('category', SyncType.text, nullable: false),
    SyncColumn('created_at', SyncType.date, nullable: false),
  ]),
  SyncTable('players', [
    SyncColumn(
      'team_id',
      SyncType.int_,
      fkTable: 'teams',
      nullable: false,
    ),
    SyncColumn('first_name', SyncType.text, nullable: false),
    SyncColumn('last_name', SyncType.text, nullable: false),
    SyncColumn('default_number', SyncType.int_, nullable: false),
    SyncColumn('position', SyncType.text),
    SyncColumn('photo', SyncType.blob, remote: 'photo_b64'),
    SyncColumn('active', SyncType.bool_, nullable: false),
  ]),
  SyncTable('matches', [
    SyncColumn('team_id', SyncType.int_, fkTable: 'teams', nullable: false),
    SyncColumn('opponent', SyncType.text, nullable: false),
    SyncColumn('date', SyncType.date, nullable: false),
    SyncColumn('is_home', SyncType.bool_, nullable: false),
    SyncColumn('competition', SyncType.text),
    SyncColumn('status', SyncType.text, nullable: false),
    SyncColumn('current_period', SyncType.int_, nullable: false),
    SyncColumn('players_on_field', SyncType.int_, nullable: false),
    SyncColumn('num_periods', SyncType.int_, nullable: false),
    SyncColumn('period_minutes', SyncType.int_, nullable: false),
    SyncColumn('unlimited_subs', SyncType.bool_, nullable: false),
    SyncColumn('break_minutes', SyncType.int_, nullable: false),
    SyncColumn('formation', SyncType.text),
    SyncColumn('finished_at', SyncType.date),
    SyncColumn('imported_our_score', SyncType.int_),
    SyncColumn('imported_rival_score', SyncType.int_),
  ]),
  SyncTable('match_players', [
    SyncColumn('match_id', SyncType.int_, fkTable: 'matches', nullable: false),
    SyncColumn('player_id', SyncType.int_, fkTable: 'players', nullable: false),
    SyncColumn('match_number', SyncType.int_),
    SyncColumn('role', SyncType.text, nullable: false),
    SyncColumn('sent_off', SyncType.bool_, nullable: false),
    SyncColumn('yellow_count', SyncType.int_, nullable: false),
    SyncColumn('field_slot', SyncType.int_),
  ]),
  SyncTable('match_periods', [
    SyncColumn('match_id', SyncType.int_, fkTable: 'matches', nullable: false),
    SyncColumn('index', SyncType.int_, remote: 'idx', nullable: false),
    SyncColumn('started_at', SyncType.date, nullable: false),
    SyncColumn('ended_at', SyncType.date),
  ]),
  SyncTable('period_pauses', [
    SyncColumn(
      'period_id',
      SyncType.int_,
      fkTable: 'match_periods',
      nullable: false,
    ),
    SyncColumn('paused_at', SyncType.date, nullable: false),
    SyncColumn('resumed_at', SyncType.date),
  ]),
  SyncTable('player_stints', [
    SyncColumn(
      'match_player_id',
      SyncType.int_,
      fkTable: 'match_players',
      nullable: false,
    ),
    SyncColumn('enter_second', SyncType.int_, nullable: false),
    SyncColumn('exit_second', SyncType.int_),
    SyncColumn('period', SyncType.int_, nullable: false),
    SyncColumn('closed_by_period', SyncType.bool_, nullable: false),
  ]),
  SyncTable('match_events', [
    SyncColumn('match_id', SyncType.int_, fkTable: 'matches', nullable: false),
    SyncColumn('type', SyncType.text, nullable: false),
    SyncColumn('second', SyncType.int_, nullable: false),
    SyncColumn('period', SyncType.int_, nullable: false),
    // Punteros sin clave ajena en SQLite: pueden quedar a null si la fila a la
    // que apuntan se borró.
    SyncColumn('match_player1_id', SyncType.int_, fkTable: 'match_players'),
    SyncColumn('match_player2_id', SyncType.int_, fkTable: 'match_players'),
    SyncColumn('stint_out_id', SyncType.int_, fkTable: 'player_stints'),
    SyncColumn('stint_in_id', SyncType.int_, fkTable: 'player_stints'),
  ]),
];

/// Todas las tablas con columnas `dirty`/`rev` (las sincronizadas + ajustes).
final syncTriggerTables = <String>[
  for (final t in syncTables) t.name,
  'app_settings',
];

