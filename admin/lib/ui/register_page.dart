import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/features/auth/presentation/login_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/admin_repository.dart';
import '../data/providers.dart';

/// Web pública (`landing/`), donde está la política de privacidad.
const _landingUrl = String.fromEnvironment(
  'LANDING_URL',
  defaultValue: 'http://localhost:5091',
);

/// Alta pública de un club. La solicitud queda pendiente hasta que la aprueba
/// el administrador.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _club = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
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
    try {
      await ref
          .read(repositoryProvider)
          .registerClub(
            clubName: _club.text.trim(),
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
      if (mounted) setState(() => _sent = true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _error = switch (e.status) {
            409 => 'Ya hay un club con ese nombre o una cuenta con ese correo.',
            429 => 'Demasiados intentos. Prueba dentro de un rato.',
            _ => 'No se pudo enviar la solicitud (${e.status}).',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo conectar con el servidor.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required String? Function(String) validator,
    bool obscure = false,
    int maxLength = 200,
    TextInputType? keyboard,
    Iterable<String>? autofill,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      autofillHints: autofill,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        counterText: '',
      ),
      validator: (v) => validator(v ?? ''),
      onFieldSubmitted: (_) => _submit(),
    ),
  );

  List<Widget> _formFields(BuildContext context) {
    String? required(String v) => v.trim().isEmpty ? 'Obligatorio' : null;
    return [
      const Text(
        'Revisamos cada solicitud antes de dar acceso.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      _field(_club, 'Nombre del club', validator: required),
      _field(
        _name,
        'Tu nombre y apellidos',
        validator: required,
        autofill: const [AutofillHints.name],
      ),
      _field(
        _email,
        'Correo electrónico',
        maxLength: 256,
        keyboard: TextInputType.emailAddress,
        autofill: const [AutofillHints.email],
        validator: (v) => v.contains('@') ? null : 'Introduce un correo válido',
      ),
      _field(
        _password,
        'Contraseña (mínimo 8 caracteres)',
        obscure: true,
        maxLength: 128,
        autofill: const [AutofillHints.newPassword],
        validator: (v) => v.length < 8 ? 'Mínimo 8 caracteres' : null,
      ),
      CheckboxListTile(
        value: _accepted,
        onChanged: (v) => setState(() => _accepted = v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: const Text('Acepto la política de privacidad'),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => launchUrl(Uri.parse('$_landingUrl/privacidad.html')),
          child: const Text('Leer la política de privacidad'),
        ),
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
        onPressed: _busy ? null : _submit,
        child: _busy
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Enviar solicitud'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.hero),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SurfaceCard(
                radius: 28,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: _sent
                              ? Icon(
                                  Icons.mark_email_read,
                                  size: 56,
                                  color: theme.colorScheme.primary,
                                )
                              : const BanquilloLogo(size: 64),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _sent ? 'Solicitud enviada' : 'Registra tu club',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        if (_sent)
                          Text(
                            'Te avisaremos en ${_email.text.trim()} cuando el '
                            'club esté aprobado. Después podrás entrar con ese '
                            'correo y tu contraseña.',
                            textAlign: TextAlign.center,
                          )
                        else
                          ..._formFields(context),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Volver al inicio de sesión'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
