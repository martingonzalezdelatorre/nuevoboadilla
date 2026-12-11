import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../match_live/domain/live_match.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../teams/presentation/providers.dart';
import '../data/api_client.dart';
import '../data/sync_service.dart';

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(databaseProvider)),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(ref.watch(apiClientProvider)),
);

/// Nombre del club con el que se inició sesión en el panel (`null` = sin sesión).
final syncClubProvider = StreamProvider<String?>(
  (ref) => ref.watch(apiClientProvider).watchSetting(ApiClient.kClubName),
);

/// Correo y nombre de la cuenta conectada (`null` si no se conocen).
final syncEmailProvider = StreamProvider<String?>(
  (ref) => ref.watch(apiClientProvider).watchSetting(ApiClient.kEmail),
);

final syncUserNameProvider = StreamProvider<String?>(
  (ref) => ref.watch(apiClientProvider).watchSetting(ApiClient.kUserName),
);

/// Perfil de la cuenta conectada (`trainer`, `coordinator`…).
final syncRoleProvider = StreamProvider<String?>(
  (ref) => ref.watch(apiClientProvider).watchSetting(ApiClient.kRole),
);

/// La app pide iniciar sesión al abrirse. Solo los tests lo desactivan.
final loginAvailableProvider = Provider<bool>((ref) => true);

/// Hay un inicio de sesión en marcha desde el login de bienvenida.
class SigningIn extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final signingInProvider = NotifierProvider<SigningIn, bool>(SigningIn.new);

/// Envía el partido en curso al panel mientras se juega. Agrupa los cambios:
/// como mucho una subida cada [minGap], salvo cuando cambia el estado del
/// partido (empieza o termina), que se sube al momento. Los fallos de red se
/// ignoran: el partido nunca depende de la conexión.
class SyncController {
  SyncController(this._ref, {this.minGap = const Duration(seconds: 3)});
  final Ref _ref;
  final Duration minGap;

  DateTime? _lastPush;
  MatchStatus? _lastStatus;
  Timer? _timer;
  LiveMatch? _pending;
  bool _busy = false;

  void onLive(LiveMatch live) {
    if (!ApiClient.configured) return;
    _pending = live;
    final statusChanged = live.info.status != _lastStatus;
    final wait = _lastPush == null
        ? Duration.zero
        : minGap - DateTime.now().difference(_lastPush!);
    if (statusChanged || wait <= Duration.zero) {
      _timer?.cancel();
      unawaited(_flush());
    } else {
      _timer ??= Timer(wait, () {
        _timer = null;
        unawaited(_flush());
      });
    }
  }

  Future<void> _flush() async {
    final live = _pending;
    if (live == null || _busy) return;
    _busy = true;
    _pending = null;
    try {
      final service = _ref.read(syncServiceProvider);
      if (!await service.enabled) return;
      final team = (await _ref.read(teamRepositoryProvider).watchTeams().first)
          .where((t) => t.id == live.info.teamId)
          .firstOrNull;
      if (team == null) return;
      await service.pushMatch(live, team);
      _lastPush = DateTime.now();
      _lastStatus = live.info.status;
    } catch (_) {
      // Sin conexión o error del servidor: se reintenta en el próximo cambio.
    } finally {
      _busy = false;
    }
  }

  void dispose() => _timer?.cancel();
}

final syncControllerProvider = Provider<SyncController>((ref) {
  final c = SyncController(ref);
  ref.onDispose(c.dispose);
  return c;
});

/// El perfil conectado puede crear, editar y borrar equipos. Los entrenadores
/// (`trainer`) solo ven los equipos que les asignan y gestionan sus jugadores.
/// Sin sesión (o sin rol conocido) no se restringe nada.
final canManageTeamsProvider = Provider<bool>(
  (ref) => ref.watch(syncRoleProvider).value != 'trainer',
);
