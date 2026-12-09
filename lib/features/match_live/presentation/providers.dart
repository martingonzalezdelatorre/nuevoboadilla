import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sync/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../data/drift_live_repository.dart';
import '../domain/live_match.dart';
import '../domain/live_repository.dart';

final liveRepositoryProvider = Provider<LiveMatchRepository>(
  (ref) => DriftLiveRepository(ref.watch(databaseProvider)),
);

/// Estado completo del partido; se actualiza solo al cambiar la BBDD.
final liveMatchProvider = StreamProvider.autoDispose.family<LiveMatch, int>((
  ref,
  matchId,
) {
  final sync = ref.read(syncControllerProvider);
  // Cada cambio del partido se envía también al panel de administración.
  return ref.watch(liveRepositoryProvider).watch(matchId).map((live) {
    sync.onLive(live);
    return live;
  });
});

/// "Ahora" cada segundo. Solo sirve para repintar: el tiempo de partido
/// siempre se calcula con marcas de tiempo (MatchClock), nunca contando ticks.
final tickProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

/// Jugador seleccionado para hacer un cambio (matchPlayerId).
class SelectionNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void select(int? id) => state = id;
}

final selectionProvider = NotifierProvider.autoDispose<SelectionNotifier, int?>(
  SelectionNotifier.new,
);
