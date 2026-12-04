import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/drift_team_repository.dart';
import 'package:banquillo_core/banquillo_core.dart';
import '../domain/team_repository.dart';

/// Base de datos única de la app (se cierra al destruir el contenedor).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => DriftTeamRepository(ref.watch(databaseProvider)),
);

final teamsProvider = StreamProvider<List<Team>>(
  (ref) => ref.watch(teamRepositoryProvider).watchTeams(),
);

final playersProvider = StreamProvider.family<List<Player>, int>(
  (ref, teamId) => ref.watch(teamRepositoryProvider).watchPlayers(teamId),
);
