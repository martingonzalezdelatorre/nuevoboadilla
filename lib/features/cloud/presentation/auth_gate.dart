import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/sync/cloud.dart';
import '../../../core/sync/cloud_binding.dart';
import '../../../core/sync/sync_controller.dart';
import '../../club/presentation/providers.dart';

/// Puerta de la nube. Sin configuración de Supabase deja pasar (modo solo
/// local, como siempre). Con ella pide: sesión → club → primera sincronización
/// y, una vez dentro, mantiene la sincronización en marcha.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(cloudProvider).configured) return child;
    return ref
        .watch(cloudUserIdProvider)
        .when(
          loading: () => const _Splash(),
          error: (e, _) => _Splash(message: '$e'),
          data: (uid) =>
              uid == null ? const LoginPage() : _ClubStep(userId: uid, child: child),
        );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: message == null
          ? const CircularProgressIndicator()
          : Padding(padding: const EdgeInsets.all(24), child: Text(message!)),
    ),
  );
}

class _ClubStep extends ConsumerWidget {
  const _ClubStep({required this.userId, required this.child});
  final String userId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(cloudBindingProvider)
        .when(
          loading: () => const _Splash(),
          error: (e, _) => _Splash(message: '$e'),
          data: (b) {
            if (b == null || b.userId != userId) {
              return ClubPickerPage(userId: userId, previous: b);
            }
            if (!b.firstSyncDone) return FirstSyncPage(binding: b);
            return _SyncHost(clubId: b.clubId, child: child);
          },
        );
  }
}

/// Mantiene viva la sincronización mientras se usa la app.
class _SyncHost extends ConsumerStatefulWidget {
  const _SyncHost({required this.clubId, required this.child});
  final String clubId;
  final Widget child;

  @override
  ConsumerState<_SyncHost> createState() => _SyncHostState();
}

class _SyncHostState extends ConsumerState<_SyncHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final c = ref.read(syncControllerProvider.notifier);
      if (!ref.read(syncControllerProvider).running) c.start(widget.clubId);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ───────────────────────────── Inicio de sesión ─────────────────────────────

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final cloud = ref.read(cloudProvider);
    try {
      if (_signUp) {
        final confirm = await cloud.signUp(_email.text.trim(), _password.text);
        if (confirm && mounted) {
          setState(() {
            _signUp = false;
            _info = 'Te hemos enviado un correo para confirmar la cuenta. '
                'Confírmala y entra.';
          });
        }
      } else {
        await cloud.signIn(_email.text.trim(), _password.text);
      }
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.cloud_outlined,
                      size: 64,
                      color: AppTheme.pitch,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _signUp ? 'Crear cuenta' : 'Iniciar sesión',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tus equipos y partidos se guardan en la nube y se '
                      'sincronizan entre dispositivos.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Escribe un correo válido'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(),
                      ),
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Mínimo 6 caracteres'
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (_info != null) ...[
                      const SizedBox(height: 12),
                      Text(_info!),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_signUp ? 'Crear cuenta' : 'Entrar'),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _signUp = !_signUp;
                              _error = null;
                            }),
                      child: Text(
                        _signUp
                            ? 'Ya tengo cuenta'
                            : 'No tengo cuenta: crear una',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _friendly(Object e) {
  final s = '$e';
  if (s.contains('Invalid login credentials')) {
    return 'Correo o contraseña incorrectos.';
  }
  if (s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('Failed host lookup')) {
    return 'Sin conexión. Inténtalo cuando tengas red.';
  }
  return s.replaceFirst(RegExp(r'^\w*Exception: '), '');
}

// ───────────────────────────── Elegir club ─────────────────────────────

class ClubPickerPage extends ConsumerStatefulWidget {
  const ClubPickerPage({super.key, required this.userId, this.previous});
  final String userId;

  /// Enlace anterior de este dispositivo (de otra cuenta), si lo había.
  final CloudBinding? previous;

  @override
  ConsumerState<ClubPickerPage> createState() => _ClubPickerPageState();
}

class _ClubPickerPageState extends ConsumerState<ClubPickerPage> {
  late Future<List<ClubMembership>> _memberships;
  final _newName = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _memberships = ref.read(cloudProvider).memberships();
    final local = ref.read(clubNameProvider).value;
    if (local != null) _newName.text = local;
  }

  @override
  void dispose() {
    _newName.dispose();
    super.dispose();
  }

  Future<void> _choose(String clubId) async {
    if (widget.previous != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Cambiar de cuenta'),
          content: const Text(
            'Este dispositivo tiene los datos de otra cuenta o club. Para '
            'usar este club se borrarán los datos de este dispositivo '
            '(siguen en la nube).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Borrar y continuar'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _busy = true);
    await ref
        .read(cloudBindingProvider.notifier)
        .bind(userId: widget.userId, clubId: clubId);
  }

  Future<void> _create() async {
    final name = _newName.text.trim();
    if (name.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await ref.read(cloudProvider).createClub(name);
      setState(() => _busy = false);
      await _choose(id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _friendly(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = ref.watch(cloudProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Elige tu club'),
        actions: [
          TextButton(
            onPressed: () => cloud.signOut(),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Sesión: ${cloud.userEmail ?? ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<ClubMembership>>(
                future: _memberships,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snap.hasError) {
                    return Text(_friendly(snap.error!));
                  }
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Todavía no perteneces a ningún club. Pide a un '
                        'administrador que te invite con este correo, o crea '
                        'uno nuevo abajo.',
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final m in list)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.shield_outlined),
                            title: Text(m.name),
                            subtitle: Text(
                              m.isAdmin ? 'Administrador' : 'Entrenador',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _busy ? null : () => _choose(m.clubId),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const Divider(height: 32),
              Text(
                'Crear un club nuevo',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Los datos que ya tengas en este dispositivo se subirán a él.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newName,
                decoration: const InputDecoration(
                  labelText: 'Nombre del club',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _create(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _create,
                child: const Text('Crear club'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Primera sincronización ─────────────────────────

class FirstSyncPage extends ConsumerStatefulWidget {
  const FirstSyncPage({super.key, required this.binding});
  final CloudBinding binding;

  @override
  ConsumerState<FirstSyncPage> createState() => _FirstSyncPageState();
}

class _FirstSyncPageState extends ConsumerState<FirstSyncPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final c = ref.read(syncControllerProvider.notifier);
    final running = ref.read(syncControllerProvider).running;
    final ok = running ? await c.syncNow() : (await _startAndCheck(c));
    if (ok && mounted) {
      await ref.read(cloudBindingProvider.notifier).markFirstSyncDone();
    }
  }

  Future<bool> _startAndCheck(SyncController c) async {
    await c.start(widget.binding.clubId);
    return ref.read(syncControllerProvider).phase != SyncPhase.error;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(syncControllerProvider);
    final failed = s.phase == SyncPhase.error;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!failed) const CircularProgressIndicator(),
              if (failed) const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 16),
              Text(
                failed
                    ? 'No se pudo sincronizar. Revisa la conexión.'
                    : 'Sincronizando con la nube…',
                textAlign: TextAlign.center,
              ),
              if (failed) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: _run, child: const Text('Reintentar')),
                TextButton(
                  onPressed: () => ref.read(cloudProvider).signOut(),
                  child: const Text('Cerrar sesión'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
