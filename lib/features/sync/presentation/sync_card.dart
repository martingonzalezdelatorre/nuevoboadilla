import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../match_live/presentation/providers.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../data/api_client.dart';
import 'providers.dart';

/// Ajustes → conexión con el panel de administración (coordinadores).
class SyncCard extends ConsumerStatefulWidget {
  const SyncCard({super.key});

  @override
  ConsumerState<SyncCard> createState() => _SyncCardState();
}

class _SyncCardState extends ConsumerState<SyncCard> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static String _downloaded(int teams) =>
      teams == 0 ? '' : ' Equipos descargados: $teams.';

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final msg = await action();
      if (mounted) setState(() => _message = msg);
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
    final rest = ref.read(apiClientProvider);
    final title = const TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Panel de coordinadores', style: title),
            const SizedBox(height: 8),
            if (!ApiClient.configured)
              const Text(
                'Desactivado: esta versión se compiló sin API_URL. La app funciona solo en este dispositivo.',
              )
            else if (club == null) ...[
              const Text(
                'Inicia sesión con tu cuenta de entrenador para que los '
                'coordinadores vean tus partidos y alineaciones.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await rest.signIn(_email.text, _password.text);
                        _password.clear();
                        try {
                          final added = await ref
                              .read(syncServiceProvider)
                              .pullTeams(ref.read(teamRepositoryProvider));
                          return 'Sesión iniciada.${_downloaded(added)}';
                        } catch (_) {
                          return 'Sesión iniciada, pero no se pudieron '
                              'descargar tus equipos y jugadores. Pulsa «Sincronizar '
                              'ahora».';
                        }
                      }),
                child: const Text('Conectar'),
              ),
            ] else ...[
              Text(
                'Conectado al club ${club.isEmpty ? '' : club}. Los partidos '
                'en juego se envían solos.',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            final n = await ref
                                .read(syncServiceProvider)
                                .syncAll(
                                  teams: ref.read(teamRepositoryProvider),
                                  matches: ref.read(matchRepositoryProvider),
                                  live: ref.read(liveRepositoryProvider),
                                );
                            return 'Sincronizado: ${n.matches} partidos.'
                                '${_downloaded(n.added)}'
                                '${n.skipped == 0 ? '' : ' Equipos omitidos por falta de permiso: ${n.skipped}.'}';
                          }),
                    icon: const Icon(Icons.sync),
                    label: const Text('Sincronizar ahora'),
                  ),
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                            await rest.signOut();
                            return null;
                          }),
                    child: const Text('Desconectar'),
                  ),
                ],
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
