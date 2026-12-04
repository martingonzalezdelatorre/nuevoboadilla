import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../teams/presentation/providers.dart';
import '../data/drift_live_repository.dart';
import 'package:banquillo_core/banquillo_core.dart';
import '../domain/live_repository.dart';

final liveRepositoryProvider = Provider<LiveMatchRepository>(
  (ref) => DriftLiveRepository(ref.watch(databaseProvider)),
);

/// Estado completo del partido; se actualiza solo al cambiar la BBDD.
final liveMatchProvider = StreamProvider.autoDispose.family<LiveMatch, int>((
  ref,
  matchId,
) {
  return ref.watch(liveRepositoryProvider).watch(matchId);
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

/// Un cambio preparado: sale [out] (en el campo) y entra [inn] (del banquillo),
/// ambos como matchPlayerId. No se aplica hasta pulsar «Realizar cambios».
typedef PendingSub = ({int out, int inn});

/// Cambios preparados y aún sin aplicar.
class PendingSubsNotifier extends Notifier<List<PendingSub>> {
  @override
  List<PendingSub> build() => const [];

  /// Añade el cambio; si alguno de los dos ya estaba en otro cambio preparado,
  /// ese se sustituye.
  void add(int out, int inn) => state = [
    for (final s in state)
      if (s.out != out && s.inn != inn) s,
    (out: out, inn: inn),
  ];

  /// Quita el cambio preparado en el que interviene [matchPlayerId].
  void removeFor(int matchPlayerId) => state = [
    for (final s in state)
      if (s.out != matchPlayerId && s.inn != matchPlayerId) s,
  ];

  void clear() => state = const [];
}

final pendingSubsProvider =
    NotifierProvider.autoDispose<PendingSubsNotifier, List<PendingSub>>(
      PendingSubsNotifier.new,
    );
