import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../match_live/presentation/providers.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../data/api_client.dart';
import 'providers.dart';

/// Ajustes → sincronización con el club. La sesión se inicia al abrir la app.
class SyncCard extends ConsumerStatefulWidget {
  const SyncCard({super.key});

  @override
  ConsumerState<SyncCard> createState() => _SyncCardState();
}

class _SyncCardState extends ConsumerState<SyncCard> {
  bool _busy = false;
  String? _message;

  static String _downloaded(int teams) =>
      teams == 0 ? '' : ' Equipos descargados: $teams.';

  Future<void> _sync() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final n = await ref
          .read(syncServiceProvider)
          .syncAll(
            teams: ref.read(teamRepositoryProvider),
            matches: ref.read(matchRepositoryProvider),
            live: ref.read(liveRepositoryProvider),
          );
      if (mounted) {
        setState(() {
          _message =
              'Sincronizado: ${n.matches} partidos.${_downloaded(n.added)}'
              '${n.skipped == 0 ? '' : ' Equipos omitidos por falta de permiso: ${n.skipped}.'}';
        });
      }
    } on SyncException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'No se pudo conectar con el servidor.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final club = ref.watch(syncClubProvider).value;
    const title = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sincronización', style: title),
            const SizedBox(height: 8),
            if (!ApiClient.configured)
              const Text(
                'Desactivado: esta versión se compiló sin API_URL. La app funciona solo en este dispositivo.',
              )
            else if (club != null) ...[
              Text(
                'Conectado al club ${club.isEmpty ? '' : club}. Los partidos '
                'en juego se envían solos.',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : _sync,
                icon: const Icon(Icons.sync),
                label: const Text('Sincronizar ahora'),
              ),
            ],
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(_message!),
            ],
          ],
        ),
      ),
    );
  }
}
