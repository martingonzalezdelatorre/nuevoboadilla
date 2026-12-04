import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/import/import_source_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../domain/calendar_import.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'providers.dart';

/// Abre el diálogo para cargar en un equipo los partidos pendientes de un
/// calendario (enlace, archivo, foto o texto pegado). [initialText] precarga
/// el texto, p. ej. al compartirlo desde otra app.
Future<void> showCalendarImport(
  BuildContext context, {
  required int teamId,
  String? initialText,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _CalendarImportDialog(teamId: teamId, initialText: initialText),
  );
}

class _CalendarImportDialog extends ConsumerStatefulWidget {
  const _CalendarImportDialog({required this.teamId, this.initialText});
  final int teamId;
  final String? initialText;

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
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _load(widget.initialText!);
      _askTeamSoon();
    }
  }

  /// Tras cargar un calendario se busca el equipo del club; si no hay una
  /// coincidencia clara, se abre la ventana para elegirlo.
  void _askTeamSoon() {
    if (_parsed.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _detectTeam();
    });
  }

  /// Equipo del club guardado en el calendario, si es uno solo (con varios,
  /// «Infantil M» ayuda a distinguir el «'M'»). Si no, pregunta.
  Future<void> _detectTeam() async {
    final club = ref.read(clubNameProvider).value;
    final saved = ref
        .read(teamsProvider)
        .value
        ?.where((t) => t.id == widget.teamId)
        .firstOrNull;
    final found = detectTeam(
      calendarTeams(_parsed),
      club: club,
      teamName: saved == null ? null : '${saved.name} ${saved.category}',
    );
    if (found != null) {
      setState(() => _team = found);
    } else {
      await _askTeam();
    }
  }

  Future<void> _askTeam() async {
    final all = calendarTeams(_parsed);
    final club = ref.read(clubNameProvider).value;
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _TeamPickerDialog(all: all, club: club, selected: _team),
    );
    if (picked != null && mounted) setState(() => _team = picked);
  }

  void _load(String text) {
    // Si es la página de la federación se usan sus datos (hora y fecha reales
    // de cada partido) y el campo muestra el calendario ya en texto.
    final calendar = readCalendar(text);
    _text.text = calendar.text;
    _parsed = calendar.matches;
    _team = null; // cada calendario cargado vuelve a preguntar el equipo
  }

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
    // De la primera jornada a la última, por fecha.
    own.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.round.compareTo(b.round);
    });
    // Un equipo no juega dos veces el mismo día: esa fecha ya está cargada.
    final taken = {
      for (final m in existing ?? const <MatchInfo>[])
        DateUtils.dateOnly(m.date),
    };
    // Se importan todos, también los ya jugados (con su resultado).
    final fresh = [
      for (final m in own)
        if (!taken.contains(m.date))
          () {
            final home = m.home == team;
            final goals = m.played ? m.goals : null;
            return MatchInfo(
              teamId: widget.teamId,
              opponent: home ? m.away : m.home,
              date: DateTime(
                m.date.year,
                m.date.month,
                m.date.day,
                m.time?.hour ?? _time.hour,
                m.time?.minute ?? _time.minute,
              ),
              isHome: home,
              competition: l.roundName(m.round),
              status: goals == null
                  ? MatchStatus.scheduled
                  : MatchStatus.finished,
              importedOurScore: goals == null
                  ? null
                  : (home ? goals.home : goals.away),
              importedRivalScore: goals == null
                  ? null
                  : (home ? goals.away : goals.home),
            );
          }(),
    ];
    final day = DateFormat('EEE d MMM yyyy', 'es');

    final hour = DateFormat('HH:mm');
    // La hora provisional solo hace falta si algún partido aún no tiene hora.
    final needsProvisional = own.any((m) => !m.played && m.time == null);

    // Con el equipo elegido solo se ve su calendario; el resto se ignora.
    final Widget body = team == null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.calendarHint),
              const SizedBox(height: 12),
              ImportSourceBar(
                allowLink: true,
                cellSeparator: '\n',
                onText: (t) {
                  setState(() => _load(t));
                  _askTeamSoon();
                },
              ),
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
                FilledButton.icon(
                  icon: const Icon(Icons.groups_outlined),
                  label: Text(l.chooseTeam),
                  onPressed: _detectTeam,
                ),
              ],
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.calendarOfTeam(team),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(onPressed: _askTeam, child: Text(l.changeTeam)),
                  TextButton(
                    onPressed: () => setState(() => _team = null),
                    child: Text(l.otherCalendar),
                  ),
                ],
              ),
              if (needsProvisional)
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
              if (own.length > fresh.length)
                Text(l.calendarSkipped(own.length - fresh.length)),
              const SizedBox(height: 8),
              if (fresh.isEmpty)
                Text(l.noPendingMatches)
              else
                for (final m in fresh)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '${day.format(m.date)} ${hour.format(m.date)} · '
                      '${m.isHome ? l.home : l.away} · ${m.opponent}'
                      '${m.importedOurScore == null ? '' : ' · ${m.importedOurScore} - ${m.importedRivalScore}'}',
                    ),
                  ),
            ],
          );

    return AlertDialog(
      title: Text(l.importCalendar),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: body)),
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

/// Ventana para elegir el equipo propio entre los del calendario. Si hay un
/// nombre de club guardado, primero salen solo los equipos de ese club; con
/// «Ver todos» (o si ninguno encaja) salen todos.
class _TeamPickerDialog extends StatefulWidget {
  const _TeamPickerDialog({
    required this.all,
    required this.club,
    required this.selected,
  });
  final List<String> all;
  final String? club;
  final String? selected;

  @override
  State<_TeamPickerDialog> createState() => _TeamPickerDialogState();
}

class _TeamPickerDialogState extends State<_TeamPickerDialog> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ofClub = clubTeams(widget.all, widget.club);
    final filtered = ofClub.isNotEmpty && !_showAll;
    final teams = filtered ? ofClub : widget.all;
    return AlertDialog(
      title: Text(l.pickTeamTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.pickTeamHelp),
            if (filtered)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.pickTeamClub(widget.club!),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in teams)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t),
                      trailing: t == widget.selected
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => Navigator.pop(context, t),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (filtered && ofClub.length < widget.all.length)
          TextButton(
            onPressed: () => setState(() => _showAll = true),
            child: Text(l.showAllTeams),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
      ],
    );
  }
}
