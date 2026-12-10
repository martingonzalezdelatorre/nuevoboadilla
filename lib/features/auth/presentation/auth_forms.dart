import 'package:flutter/material.dart';

import 'login_view.dart';

/// Pedir el correo de recuperación. [onSubmit] devuelve el error o `null`.
class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({
    super.key,
    required this.onSubmit,
    required this.onBack,
  });

  final Future<String?> Function(String email) onSubmit;
  final VoidCallback onBack;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit(_email.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) => AuthShell(
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final muted = theme.colorScheme.onSurfaceVariant;
        return Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FittedBox(fit: BoxFit.scaleDown, child: AuthBrand()),
              const SizedBox(height: 32),
              Text(
                _sent ? 'Revisa tu correo' : 'Recupera tu contraseña',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _sent
                    ? 'Si ${_email.text.trim()} tiene una cuenta, te hemos '
                          'enviado un enlace para elegir una contraseña nueva. '
                          'Caduca en una hora.'
                    : 'Escribe el correo de tu cuenta y te enviaremos un '
                          'enlace para elegir una contraseña nueva.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 24),
              if (!_sent) ...[
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Introduce un correo válido'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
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
                      : const Text('Enviar enlace'),
                ),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: widget.onBack,
                child: const Text('Volver a iniciar sesión'),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Elegir la contraseña nueva con el enlace del correo.
class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({
    super.key,
    required this.onSubmit,
    required this.onDone,
  });

  /// Devuelve el error o `null` si se cambió.
  final Future<String?> Function(String password) onSubmit;
  final VoidCallback onDone;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit(_password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _done = error == null;
    });
  }

  @override
  Widget build(BuildContext context) => AuthShell(
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FittedBox(fit: BoxFit.scaleDown, child: AuthBrand()),
              const SizedBox(height: 32),
              Text(
                _done ? 'Contraseña cambiada' : 'Nueva contraseña',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _done
                    ? 'Ya puedes iniciar sesión con tu contraseña nueva.'
                    : 'Elige una contraseña de al menos 8 caracteres.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              if (!_done) ...[
                TextFormField(
                  controller: _password,
                  obscureText: _hidden,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: 'Contraseña nueva',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _hidden
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 8)
                      ? 'Mínimo 8 caracteres'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _repeat,
                  obscureText: _hidden,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Repite la contraseña',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (v) => v != _password.text ? 'No coinciden' : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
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
                      : const Text('Cambiar contraseña'),
                ),
              ] else
                FilledButton(
                  onPressed: widget.onDone,
                  child: const Text('Ir a iniciar sesión'),
                ),
            ],
          ),
        );
      },
    ),
  );
}
