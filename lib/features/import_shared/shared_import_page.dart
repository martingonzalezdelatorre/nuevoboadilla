import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets/page_frame.dart';
import '../../core/import/import_sources.dart';
import '../../core/import/text_extractors.dart';
import '../../l10n/app_localizations.dart';
import '../match_setup/presentation/calendar_import_dialog.dart';
import '../teams/domain/team.dart';
import '../teams/presentation/providers.dart';
import '../teams/presentation/roster_import_dialog.dart';
import 'shared_content.dart';

/// Pantalla que se abre al compartir un texto, enlace, imagen o archivo hacia
/// la app: se elige qué es (jugadores o calendario) y de qué equipo, y se pasa
/// al diálogo de importación de siempre con el texto ya cargado.
class SharedImportPage extends ConsumerStatefulWidget {
  const SharedImportPage({super.key, required this.content});
  final SharedContent content;

  @override
  ConsumerState<SharedImportPage> createState() => _SharedImportPageState();
}

class _SharedImportPageState extends ConsumerState<SharedImportPage> {
  late ImportKind _kind = widget.content.guessedKind;
  int? _teamId;
  bool _busy = false;

  Future<String> _readText(ImportKind kind) async {
    final c = widget.content;
    final separator = kind == ImportKind.roster ? ', ' : '\n';
    final path = c.filePath;
    if (path != null) {
      final dot = path.lastIndexOf('.');
      return ImportSources.fromFile(
        path,
        extension: dot < 0 ? '' : path.substring(dot + 1).toLowerCase(),
        cellSeparator: separator,
      );
    }
    final link = c.link;
    if (link != null) {
      final page = await ImportSources.url(link);
      // El calendario lee la página entera; una lista de jugadores, su texto.
      return kind == ImportKind.calendar ? page : htmlToText(page);
    }
    return c.text ?? '';
  }

  Future<void> _continue(List<Team> teams) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final teamId = _teamId ?? teams.first.id!;
    setState(() => _busy = true);
    try {
      final text = await _readText(_kind);
      if (!mounted) return;
      if (_kind == ImportKind.roster) {
        final roster = await ref.read(playersProvider(teamId).future);
        if (!mounted) return;
        await showRosterImport(
          context,
          teamId: teamId,
          roster: roster,
          initialText: text,
        );
      } else {
        await showCalendarImport(context, teamId: teamId, initialText: text);
      }
      if (mounted) {
        context.go(
          _kind == ImportKind.roster
              ? '/teams/$teamId'
              : '/teams/$teamId/matches',
        );
      }
    } on ImportException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(l, e.error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _message(AppLocalizations l, ImportError e) => switch (e) {
    ImportError.emptyClipboard => l.importErrEmptyClipboard,
    ImportError.unsupportedFile => l.importErrUnsupported,
    ImportError.noOcr => l.importErrNoOcr,
    ImportError.nothingRead => l.importErrNothing,
    ImportError.network => l.importErrNetwork,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider).value ?? const <Team>[];
    final teamId = teams.any((t) => t.id == _teamId)
        ? _teamId
        : (teams.isEmpty ? null : teams.first.id);

    return Scaffold(
      body: PageFrame(
        title: l.sharedTitle,
        maxWidth: 640,
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Inicio'),
          ),
        ],
        children: [
          SegmentedButton<ImportKind>(
            segments: [
              ButtonSegment(
                value: ImportKind.roster,
                icon: const Icon(Icons.groups_outlined),
                label: Text(l.sharedKindRoster),
              ),
              ButtonSegment(
                value: ImportKind.calendar,
                icon: const Icon(Icons.event_outlined),
                label: Text(l.sharedKindCalendar),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 16),
          if (teams.isEmpty)
            Text(l.sharedNoTeams)
          else
            DropdownButtonFormField<int>(
              key: ValueKey(teamId),
              initialValue: teamId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.sharedWhichTeam),
              items: [
                for (final t in teams)
                  DropdownMenuItem(
                    value: t.id,
                    child: Text(
                      t.category.isEmpty ? t.name : '${t.name} · ${t.category}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _teamId = v),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: teams.isEmpty || _busy ? null : () => _continue(teams),
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.sharedContinue),
          ),
        ],
      ),
    );
  }
}
