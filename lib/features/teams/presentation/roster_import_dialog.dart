import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/import/import_source_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/roster_import.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'providers.dart';

/// Abre el diálogo para importar jugadores desde una lista (pegada, archivo,
/// foto…). [initialText] precarga el texto, p. ej. al compartirlo desde otra
/// app.
Future<void> showRosterImport(
  BuildContext context, {
  required int teamId,
  required List<Player> roster,
  String? initialText,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _RosterImportDialog(
      teamId: teamId,
      roster: roster,
      initialText: initialText,
    ),
  );
}

class _RosterImportDialog extends ConsumerStatefulWidget {
  const _RosterImportDialog({
    required this.teamId,
    required this.roster,
    this.initialText,
  });
  final int teamId;
  final List<Player> roster;
  final String? initialText;

  @override
  ConsumerState<_RosterImportDialog> createState() =>
      _RosterImportDialogState();
}

class _RosterImportDialogState extends ConsumerState<_RosterImportDialog> {
  final _text = TextEditingController();
  List<ImportEntry> _entries = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) _load(widget.initialText!);
  }

  void _load(String text) {
    _text.text = text;
    _entries = parseRoster(text, roster: widget.roster);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import(List<ImportEntry> entries) async {
    setState(() => _saving = true);
    await ref.read(teamRepositoryProvider).addPlayers([
      for (final e in entries) e.toPlayer(widget.teamId),
    ]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final fresh = _entries.where((e) => !e.alreadyInRoster).toList();
    return AlertDialog(
      title: Text(l.importPlayers),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.importHint),
              const SizedBox(height: 12),
              ImportSourceBar(onText: (t) => setState(() => _load(t))),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 5,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'GARCIA RUIZ, MARCOS\n7 SANZ ROMERO, MARIO',
                ),
                onChanged: (v) => setState(
                  () => _entries = parseRoster(v, roster: widget.roster),
                ),
              ),
              const SizedBox(height: 8),
              for (final e in _entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    e.alreadyInRoster
                        ? l.importSkipped(e.fullName)
                        : '${e.number}  ${e.fullName}',
                    style: e.alreadyInRoster
                        ? TextStyle(color: scheme.error)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: fresh.isEmpty || _saving ? null : () => _import(fresh),
          child: Text(l.importCount(fresh.length)),
        ),
      ],
    );
  }
}
