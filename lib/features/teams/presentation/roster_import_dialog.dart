import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/import/import_source_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/player_identity.dart';
import '../domain/roster_import.dart';
import '../domain/team.dart';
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

  /// Jugadores de la lista que ya están en otro equipo, por clave de nombre.
  Map<String, PlayerConflict> _elsewhere = const {};
  int _checkRun = 0;

  void _load(String text) {
    _text.text = text;
    _parse(text);
  }

  void _parse(String text) {
    _entries = parseRoster(text, roster: widget.roster);
    _checkElsewhere();
  }

  /// Busca en los demás equipos a los que se van a importar.
  Future<Map<String, PlayerConflict>> _findElsewhere(
    Iterable<ImportEntry> entries,
  ) async {
    final repo = ref.read(teamRepositoryProvider);
    final found = <String, PlayerConflict>{};
    for (final e in entries.where((e) => !e.alreadyInRoster)) {
      final c = await repo.findPlayerConflict(
        teamId: widget.teamId,
        firstName: e.firstName,
        lastName: e.lastName,
      );
      if (c != null) found[playerNameKey(e.firstName, e.lastName)] = c;
    }
    return found;
  }

  Future<void> _checkElsewhere() async {
    final run = ++_checkRun;
    final found = await _findElsewhere(_entries);
    if (!mounted || run != _checkRun) return;
    setState(() => _elsewhere = found);
  }

  PlayerConflict? _conflictOf(ImportEntry e) =>
      _elsewhere[playerNameKey(e.firstName, e.lastName)];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import(List<ImportEntry> entries) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    // Se vuelve a comprobar por si otro equipo cambió desde la vista previa.
    final elsewhere = await _findElsewhere(entries);
    final ok = [
      for (final e in entries)
        if (!elsewhere.containsKey(playerNameKey(e.firstName, e.lastName))) e,
    ];
    try {
      await ref.read(teamRepositoryProvider).addPlayers([
        for (final e in ok) e.toPlayer(widget.teamId),
      ]);
    } on PlayerExistsException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.playerExistsInTeam(e.playerName, e.teamName))),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (elsewhere.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l.importOmittedOtherTeams(elsewhere.length))),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final fresh = _entries
        .where((e) => !e.alreadyInRoster && _conflictOf(e) == null)
        .toList();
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
                onChanged: (v) => setState(() => _parse(v)),
              ),
              const SizedBox(height: 8),
              for (final e in _entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    e.alreadyInRoster
                        ? l.importSkipped(e.fullName)
                        : _conflictOf(e) != null
                        ? l.importOtherTeam(
                            e.fullName,
                            _conflictOf(e)!.teamName,
                          )
                        : '${e.number}  ${e.fullName}',
                    style: e.alreadyInRoster || _conflictOf(e) != null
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
