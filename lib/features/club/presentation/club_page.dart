import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/club_repository.dart';
import 'club_crest.dart';
import 'providers.dart';

/// Vista del club (Ajustes → Club): nombre oficial y escudo. Los cambios solo
/// se guardan con «Guardar»; atrás o «Cancelar» los descartan.
class ClubPage extends ConsumerStatefulWidget {
  const ClubPage({super.key});

  @override
  ConsumerState<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends ConsumerState<ClubPage> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: ref.read(clubNameProvider).value ?? '',
  );

  /// Escudo elegido en esta vista; mientras no se toque se muestra el guardado.
  Uint8List? _crest;
  bool _crestTouched = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close() => context.go('/settings');

  Future<void> _pickCrest() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(crestPickerProvider)();
      if (bytes == null || !mounted) return; // cancelado
      setState(() {
        _crest = bytes;
        _crestTouched = true;
      });
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.clubCrestError)));
    }
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final repo = ref.read(clubRepositoryProvider);
    await repo.setClubName(_name.text);
    if (_crestTouched) await repo.setClubCrest(_crest);
    if (mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final crest = _crestTouched ? _crest : ref.watch(clubCrestProvider).value;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _close),
        title: Text(l.club),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: ClubCrest(
                    bytes: crest,
                    size: 128,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickCrest,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(
                      crest == null ? l.clubCrestPick : l.clubCrestChange,
                    ),
                  ),
                  if (crest != null)
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _crest = null;
                        _crestTouched = true;
                      }),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.clubCrestRemove),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Form(
                key: _key,
                child: TextFormField(
                  controller: _name,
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
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _close,
                      child: Text(l.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(l.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
