import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../teams/presentation/providers.dart';
import '../data/drift_match_repository.dart';
import '../domain/match_repository.dart';
import 'package:banquillo_core/banquillo_core.dart';

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => DriftMatchRepository(ref.watch(databaseProvider)),
);

final matchesProvider = StreamProvider.family<List<MatchInfo>, int>(
  (ref, teamId) => ref.watch(matchRepositoryProvider).watchMatches(teamId),
);

/// Clave de la pantalla de preparación (equipo + partido opcional).
typedef SetupKey = ({int teamId, int? matchId});

/// Carga inicial de la preparación. autoDispose para releer al reabrir.
final matchSetupProvider = FutureProvider.autoDispose
    .family<MatchSetupData, SetupKey>(
      (ref, key) =>
          ref.watch(matchRepositoryProvider).loadSetup(key.teamId, key.matchId),
    );
