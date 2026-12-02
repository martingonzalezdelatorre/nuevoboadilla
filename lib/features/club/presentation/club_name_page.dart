import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/club_repository.dart';
import 'providers.dart';

/// Primera pantalla tras el splash: pide el nombre oficial del club. Mientras
/// no se rellene, la app no pasa de aquí (ver [ClubGate]).
class ClubNamePage extends ConsumerStatefulWidget {
  const ClubNamePage({super.key});

  @override
  ConsumerState<ClubNamePage> createState() => _ClubNamePageState();
}

class _ClubNamePageState extends ConsumerState<ClubNamePage> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    // Al guardarse, el stream de clubNameProvider abre la app (ClubGate).
    await ref.read(clubRepositoryProvider).setClubName(_name.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 64,
                      color: AppTheme.pitch,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.clubNamePrompt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(l.clubNameHelp, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _name,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      maxLength: 80,
                      decoration: InputDecoration(
                        labelText: l.clubNameHint,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = cleanClubName(v ?? '');
                        if (n.isEmpty) return l.required;
                        if (n.length < 2) return l.clubNameMin;
                        return null;
                      },
                      onFieldSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(l.clubNameContinue),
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

/// Deja pasar a la app solo cuando hay nombre de club guardado; si no, pide
/// el nombre. Va dentro del router para tener Navigator/Overlay.
class ClubGate extends ConsumerWidget {
  const ClubGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final club = ref.watch(clubNameProvider);
    return club.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (name) => name == null ? const ClubNamePage() : child,
    );
  }
}
