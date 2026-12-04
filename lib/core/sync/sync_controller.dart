import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/teams/presentation/providers.dart';
import 'cloud.dart';
import 'sync_engine.dart';

enum SyncPhase { idle, syncing, error }

class SyncState {
  const SyncState({
    this.phase = SyncPhase.idle,
    this.lastSync,
    this.error,
    this.pending = 0,
    this.running = false,
  });

  final SyncPhase phase;
  final DateTime? lastSync;
  final String? error;

  /// Cambios locales pendientes de subir.
  final int pending;

  /// `true` si el sincronizador automático está activo (hay sesión y club).
  final bool running;

  SyncState copyWith({
    SyncPhase? phase,
    DateTime? lastSync,
    Object? error = _keep,
    int? pending,
    bool? running,
  }) => SyncState(
    phase: phase ?? this.phase,
    lastSync: lastSync ?? this.lastSync,
    error: identical(error, _keep) ? this.error : error as String?,
    pending: pending ?? this.pending,
    running: running ?? this.running,
  );
}

const _keep = Object();

/// Lanza la sincronización: al arrancar, cada cierto tiempo, poco después de
/// cada cambio local y cuando el usuario lo pide. Nunca bloquea la app: si no
/// hay red solo deja el error anotado y reintenta.
class SyncController extends Notifier<SyncState> {
  Timer? _timer;
  Timer? _debounce;
  StreamSubscription<Set<TableUpdate>>? _updates;
  SyncEngine? _engine;

  static const _interval = Duration(seconds: 45);
  static const _afterChange = Duration(seconds: 4);

  @override
  SyncState build() {
    ref.onDispose(_cancel);
    return const SyncState();
  }

  void _cancel() {
    _timer?.cancel();
    _debounce?.cancel();
    _updates?.cancel();
    _timer = _debounce = null;
    _updates = null;
  }

  /// Activa la sincronización automática para un club.
  Future<void> start(String clubId) async {
    _cancel();
    final db = ref.read(databaseProvider);
    _engine = SyncEngine(db, ref.read(cloudProvider).remote, clubId);
    state = state.copyWith(running: true);
    _timer = Timer.periodic(_interval, (_) => syncNow());
    _updates = db.tableUpdates().listen((_) {
      // Los cambios de la propia sincronización también llegan aquí: se ignoran
      // mientras corre y la pasada siguiente no encuentra nada que hacer.
      if (state.phase == SyncPhase.syncing) return;
      _debounce?.cancel();
      _debounce = Timer(_afterChange, syncNow);
    });
    await syncNow();
  }

  /// Desactiva la sincronización (al cerrar sesión).
  void stop() {
    _cancel();
    _engine = null;
    state = state.copyWith(running: false, phase: SyncPhase.idle, error: null);
  }

  /// Una pasada ahora. Devuelve `true` si terminó bien.
  Future<bool> syncNow() async {
    final engine = _engine;
    if (engine == null || state.phase == SyncPhase.syncing) return false;
    state = state.copyWith(phase: SyncPhase.syncing, error: null);
    try {
      await engine.syncOnce();
      final pending = await SyncEngine.pendingCount(ref.read(databaseProvider));
      state = state.copyWith(
        phase: SyncPhase.idle,
        lastSync: DateTime.now(),
        pending: pending,
        error: null,
      );
      return true;
    } catch (e) {
      final pending = await SyncEngine.pendingCount(ref.read(databaseProvider));
      state = state.copyWith(
        phase: SyncPhase.error,
        error: '$e',
        pending: pending,
      );
      return false;
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
