import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/teams/presentation/providers.dart';
import '../database/app_database.dart';
import 'sync_engine.dart';

/// Con qué cuenta y club está enlazado este dispositivo. Se guarda en
/// `sync_meta` (en la propia base) para que sobreviva a reinicios y funcione
/// sin conexión.
class CloudBinding {
  const CloudBinding({
    required this.userId,
    required this.clubId,
    required this.firstSyncDone,
  });
  final String userId;
  final String clubId;

  /// `true` cuando ya se hizo la primera sincronización completa (hasta
  /// entonces la app espera para no pedir datos que ya están en la nube).
  final bool firstSyncDone;
}

Future<String?> _get(AppDatabase db, String key) async =>
    (await db
            .customSelect(
              'SELECT value FROM sync_meta WHERE key = ?',
              variables: [Variable<String>(key)],
            )
            .getSingleOrNull())
        ?.read<String>('value');

Future<void> _set(AppDatabase db, String key, String value) =>
    db.customStatement(
      'INSERT INTO sync_meta(key, value) VALUES (?, ?) '
      'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
      [key, value],
    );

class CloudBindingNotifier extends AsyncNotifier<CloudBinding?> {
  AppDatabase get _db => ref.read(databaseProvider);

  @override
  Future<CloudBinding?> build() async {
    final user = await _get(_db, 'bound_user');
    final club = await _get(_db, 'bound_club');
    if (user == null || club == null) return null;
    return CloudBinding(
      userId: user,
      clubId: club,
      firstSyncDone: await _get(_db, 'first_sync_done') == '1',
    );
  }

  /// Enlaza el dispositivo con un club. Si antes estaba enlazado con otra
  /// cuenta u otro club, borra los datos locales (son de otro club).
  Future<void> bind({required String userId, required String clubId}) async {
    final old = state.value;
    final changed = old != null && (old.userId != userId || old.clubId != clubId);
    if (changed) await SyncEngine.wipeLocalData(_db);
    await _set(_db, 'bound_user', userId);
    await _set(_db, 'bound_club', clubId);
    await _set(_db, 'first_sync_done', changed || old == null ? '0' : '1');
    state = AsyncData(await build());
  }

  Future<void> markFirstSyncDone() async {
    await _set(_db, 'first_sync_done', '1');
    state = AsyncData(await build());
  }

  /// Deshace el enlace (sin borrar datos locales).
  Future<void> unbind() async {
    await _db.customStatement(
      "DELETE FROM sync_meta WHERE key IN ('bound_user','bound_club','first_sync_done')",
    );
    state = const AsyncData(null);
  }
}

final cloudBindingProvider =
    AsyncNotifierProvider<CloudBindingNotifier, CloudBinding?>(
      CloudBindingNotifier.new,
    );
