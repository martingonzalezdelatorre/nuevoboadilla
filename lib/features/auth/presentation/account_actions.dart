import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sync/data/api_client.dart';
import '../../sync/presentation/providers.dart';

/// Ajustes → Cuenta: cambiar el nombre y la contraseña, y cerrar la sesión.
class AccountActions extends ConsumerWidget {
  const AccountActions({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on SyncException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo conectar con el servidor.')),
      );
    }
  }

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final api = ref.read(apiClientProvider);
    final name = await askName(
      context,
      ref.read(syncUserNameProvider).value ?? '',
    );
    if (name == null || !context.mounted) return;
    await _run(context, () => api.updateName(name), 'Nombre actualizado.');
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final api = ref.read(apiClientProvider);
    final result = await askPassword(context);
    if (result == null || !context.mounted) return;
    await _run(
      context,
      () => api.changePassword(result.$1, result.$2),
      'Contraseña cambiada.',
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final api = ref.read(apiClientProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          'Tendrás que volver a iniciar sesión para usar la app. Los datos '
          'de este dispositivo se mantienen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok == true) await api.signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Editar nombre'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _editName(context, ref),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Cambiar contraseña'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _changePassword(context, ref),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          onTap: () => _signOut(context, ref),
        ),
      ],
    ),
  );
}

/// Pide el nombre nuevo; `null` si se cancela. Lo usan la app y el panel.
Future<String?> askName(BuildContext context, String current) =>
    showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(current),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.current);
  final String current;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar nombre'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(labelText: 'Nombre completo'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (_controller.text.trim().isNotEmpty) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}

/// Pide la contraseña actual y la nueva (dos veces); `null` si se cancela.
Future<(String, String)?> askPassword(BuildContext context) =>
    showDialog<(String, String)>(
      context: context,
      builder: (context) => const _PasswordDialog(),
    );

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Cambiar contraseña'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _current,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Introduce la actual' : null,
            ),
            TextFormField(
              controller: _next,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña nueva'),
              validator: (v) =>
                  (v == null || v.length < 8) ? 'Mínimo 8 caracteres' : null,
            ),
            TextFormField(
              controller: _repeat,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Repite la contraseña nueva',
              ),
              validator: (v) => v != _next.text ? 'No coinciden' : null,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, (_current.text, _next.text));
          }
        },
        child: const Text('Cambiar'),
      ),
    ],
  );
}
