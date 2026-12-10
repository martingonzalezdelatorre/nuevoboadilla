import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import 'login_art.dart';

/// Ancho a partir del cual se ve el estadio junto al formulario.
const double kLoginSplitWidth = 800;

/// Pantalla de inicio de sesión, la misma en la app y en el panel. Solo dibuja
/// y valida: quien la usa decide cómo se entra con [onSubmit].
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.description,
    required this.onSubmit,
    this.onForgot,
    this.footer = const [],
  });

  /// Texto bajo «Bienvenido».
  final String description;

  /// Inicia sesión; devuelve el mensaje de error o `null` si ha ido bien.
  final Future<String?> Function(String email, String password) onSubmit;

  /// Abre la recuperación de la contraseña; sin él no se ofrece el enlace.
  final VoidCallback? onForgot;

  /// Enlaces y avisos bajo el botón.
  final List<Widget> footer;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSubmit(_email.text.trim(), _password.text);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  /// Tema propio del login: siempre oscuro, igual en la app y en el panel.
  static final theme = () {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.green,
          surface: AppColors.night,
          onSurface: Colors.white,
          onSurfaceVariant: const Color(0xFFB4C0CF),
          error: const Color(0xFFFF8A80),
        );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.night,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1B2A3D),
        border: border(const Color(0xFF2E415A)),
        enabledBorder: border(const Color(0xFF2E415A)),
        focusedBorder: border(AppColors.green, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.greenStrong,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
      ),
    );
  }();

  @override
  Widget build(BuildContext context) =>
      AuthShell(child: Builder(builder: _content));

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FittedBox(fit: BoxFit.scaleDown, child: AuthBrand()),
            const SizedBox(height: 32),
            Text(
              'Bienvenido',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.description,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (v) => (v == null || !v.contains('@'))
                  ? 'Introduce un correo válido'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _hidden,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Contraseña',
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
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Introduce la contraseña' : null,
            ),
            if (widget.onForgot != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : widget.onForgot,
                  child: const Text('¿Has olvidado la contraseña?'),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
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
                  : const Text('Iniciar sesión'),
            ),
            if (widget.footer.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(color: Color(0xFF2E415A)),
              const SizedBox(height: 8),
              ...widget.footer,
            ],
          ],
        ),
      ),
    );
  }
}

class AuthBrand extends StatelessWidget {
  const AuthBrand();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BanquilloLogo(size: 64),
      SizedBox(width: 14),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Banquillo',
            style: TextStyle(
              fontSize: 34,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            'Gestiona · Dirige · Analiza',
            style: TextStyle(fontSize: 13, color: Colors.white),
          ),
        ],
      ),
    ],
  );
}

/// Marco de las pantallas de acceso (login, recuperación): estadio junto al
/// formulario en ancho, arriba en móvil, y siempre en oscuro.
class AuthShell extends StatelessWidget {
  const AuthShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: _LoginViewState.theme,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth >= kLoginSplitWidth) {
              return Row(
                children: [
                  const Expanded(child: StadiumArt()),
                  SizedBox(width: 480, child: _panel()),
                ],
              );
            }
            // En móvil el estadio solo va arriba si queda sitio de sobra.
            if (box.maxHeight < 700) return _panel();
            return Column(
              children: [
                SizedBox(
                  height: box.maxHeight * 0.24,
                  child: const StadiumArt(),
                ),
                Expanded(child: _panel(top: false)),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _panel({bool top = true}) => SafeArea(
    top: top,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: child,
        ),
      ),
    ),
  );
}
