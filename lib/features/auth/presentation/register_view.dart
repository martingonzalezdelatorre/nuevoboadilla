import 'package:flutter/material.dart';

import 'login_view.dart';

/// Datos del alta de un club.
typedef ClubRegistration = ({
  String club,
  String name,
  String email,
  String password,
});

/// Alta de un club desde el login: nombre del club, datos de quien lo
/// administra y aceptación de la privacidad. [onSubmit] devuelve el error o
/// `null` si la solicitud se envió; el club queda pendiente de aprobación.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key, required this.onSubmit, required this.onBack});

  final Future<String?> Function(ClubRegistration data) onSubmit;
  final VoidCallback onBack;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _form = GlobalKey<FormState>();
  final _club = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _accepted = false;
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _club.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    if (!_accepted) {
      setState(() => _error = 'Acepta la política de privacidad.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit((
      club: _club.text.trim(),
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    ));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _sent = error == null;
    });
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;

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
              const SizedBox(height: 28),
              Text(
                _sent ? 'Solicitud enviada' : 'Registra tu club',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _sent
                    ? 'Revisaremos tu solicitud y, cuando la aprobemos, podrás '
                          'iniciar sesión con ${_email.text.trim()}.'
                    : 'Revisamos cada solicitud antes de dar acceso.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              if (!_sent) ...[
                TextFormField(
                  controller: _club,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del club',
                    prefixIcon: Icon(Icons.shield_outlined),
                    counterText: '',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 200,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Tu nombre y apellidos',
                    prefixIcon: Icon(Icons.person_outline),
                    counterText: '',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: 256,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline),
                    counterText: '',
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Introduce un correo válido'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: _hidden,
                  maxLength: 128,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Contraseña (mínimo 8 caracteres)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    counterText: '',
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
                CheckboxListTile(
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Acepto la política de privacidad',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Enviar solicitud'),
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
