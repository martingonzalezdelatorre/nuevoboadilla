import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/calendar_import.dart';
import '../domain/match_setup.dart';
import 'providers.dart';

/// Abre el diálogo para cargar en un equipo los partidos pendientes de un
/// calendario pegado como texto.
Future<void> showCalendarImport(BuildContext context, {required int teamId}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CalendarImportDialog(teamId: teamId),
  );
}

class _CalendarImportDialog extends ConsumerStatefulWidget {
  const _CalendarImportDialog({required this.teamId});
  final int teamId;

  @override
  ConsumerState<_CalendarImportDialog> createState() =>
      _CalendarImportDialogState();
}

class _CalendarImportDialogState extends ConsumerState<_CalendarImportDialog> {
  final _text = TextEditingController();
  List<CalendarMatch> _parsed = const [];
  String? _team; // nombre de nuestro equipo en el calendario
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import(List<MatchInfo> matches) async {
    setState(() => _saving = true);
    await ref.read(matchRepositoryProvider).addMatches(matches);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final existing = ref.watch(matchesProvider(widget.teamId)).value;
    final teams = calendarTeams(_parsed);
    final team = teams.contains(_team) ? _team : null;
    final own = [
      for (final m in _parsed)
        if (m.home == team || m.away == team) m,
    ];
    final pending = own.where((m) => !m.played).toList();
    // Un equipo no juega dos veces el mismo día: esa fecha ya está cargada.
    final taken = {
      for (final m in existing ?? const <MatchInfo>[])
        DateUtils.dateOnly(m.date),
    };
    final fresh = [
      for (final m in pending)
        if (!taken.contains(m.date))
          MatchInfo(
            teamId: widget.teamId,
            opponent: m.home == team ? m.away : m.home,
            date: DateTime(
              m.date.year,
              m.date.month,
              m.date.day,
              _time.hour,
              _time.minute,
            ),
            isHome: m.home == team,
            competition: l.roundName(m.round),
          ),
    ];
    final day = DateFormat('EEE d MMM yyyy', 'es');

    return AlertDialog(
      title: Text(l.importCalendar),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.calendarHint),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 4,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  hintText: 'JORNADA 1 (24-10-2026)',
                ),
                onChanged: (v) => setState(() => _parsed = parseCalendar(v)),
              ),
              if (_text.text.trim().isNotEmpty && _parsed.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l.calendarUnreadable,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (teams.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(teams.join('|')),
                  initialValue: team,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.whichTeam),
                  items: [
                    for (final t in teams)
                      DropdownMenuItem(
                        value: t,
                        child: Text(t, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _team = v),
                ),
              ],
              if (team != null) ...[
                TextButton.icon(
                  icon: const Icon(Icons.schedule),
                  label: Text(l.provisionalTime(_time.format(context))),
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _time,
                    );
                    if (t != null) setState(() => _time = t);
                  },
                ),
                Text(
                  l.calendarSkipped(
                    own.length - pending.length,
                    pending.length - fresh.length,
                  ),
                ),
                const SizedBox(height: 8),
                for (final m in fresh)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '${day.format(m.date)} · '
                      '${m.isHome ? l.home : l.away} · ${m.opponent}',
                    ),
                  ),
              ],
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
          // Hasta no saber qué hay ya cargado no se puede evitar duplicar.
          onPressed: existing == null || fresh.isEmpty || _saving
              ? null
              : () => _import(fresh),
          child: Text(l.importCount(fresh.length)),
        ),
      ],
    );
  }
}
