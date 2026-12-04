import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/sync/cloud.dart';
import '../../../core/sync/sync_controller.dart';

/// Tarjeta de Ajustes con la cuenta y el estado de la sincronización. No se
/// muestra si la app no tiene configurada la nube.
class CloudCard extends ConsumerWidget {
  const CloudCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cloud = ref.watch(cloudProvider);
    if (!cloud.configured) return const SizedBox.shrink();
    final sync = ref.watch(syncControllerProvider);
    final uid = ref.watch(cloudUserIdProvider).value;
    if (uid == null) return const SizedBox.shrink();

    final syncing = sync.phase == SyncPhase.syncing;
    final (icon, text) = switch (sync.phase) {
      SyncPhase.syncing => (Icons.sync, 'Sincronizando…'),
      SyncPhase.error => (
        Icons.cloud_off,
        'Sin conexión o error. Se reintentará solo.',
      ),
      SyncPhase.idle when sync.lastSync == null => (
        Icons.cloud_queue,
        'Pendiente de sincronizar',
      ),
      SyncPhase.idle => (
        sync.pending == 0 ? Icons.cloud_done : Icons.cloud_upload,
        sync.pending == 0
            ? 'Todo sincronizado · ${DateFormat.Hm('es').format(sync.lastSync!)}'
            : '${sync.pending} cambios por subir',
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cuenta y nube',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(cloud.userEmail ?? ''),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(text)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: syncing
                      ? null
                      : () => ref.read(syncControllerProvider.notifier).syncNow(),
                  icon: const Icon(Icons.sync),
                  label: const Text('Sincronizar ahora'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _confirmSignOut(context, ref),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final pending = ref.read(syncControllerProvider).pending;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: Text(
          pending > 0
              ? 'Hay $pending cambios sin subir. Seguirán en este dispositivo '
                    'y se subirán cuando vuelvas a entrar.'
              : 'Los datos seguirán en este dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    ref.read(syncControllerProvider.notifier).stop();
    await ref.read(cloudProvider).signOut();
  }
}
