import 'package:banquillo/features/match_setup/domain/calendar_import.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/admin_repository.dart';
import '../data/models.dart';
import '../data/providers.dart';

/// Importa a un equipo los partidos de un calendario de la federación (rffm.es):
/// se pega el enlace o el texto, se reconoce el equipo del club y se crean los
/// partidos que aún no existen (uno por día). Usa el mismo lector que la app.
Future<void> showCalendarImport(
  BuildContext context, {
  required Team team,
  required List<MatchInfo> existing,
}) => showDialog<void>(
  context: context,
  builder: (_) => _CalendarImportDialog(team: team, existing: existing),
);

class _CalendarImportDialog extends ConsumerStatefulWidget {
  const _CalendarImportDialog({required this.team, required this.existing});

  final Team team;
  final List<MatchInfo> existing;

  @override
  ConsumerState<_CalendarImportDialog> createState() =>
      _CalendarImportDialogState();
}

class _CalendarImportDialogState extends ConsumerState<_CalendarImportDialog> {
  final _input = TextEditingController();
  List<CalendarMatch> _parsed = const [];
  String? _own; // nombre de nuestro equipo en el calendario
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final raw = _input.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final isLink = RegExp(r'^https?://', caseSensitive: false).hasMatch(raw);
      final text = isLink
          ? await ref.read(repositoryProvider).federationPage(raw)
          : raw;
      final calendar = readCalendar(text);
      _parsed = calendar.matches;
      if (_parsed.isEmpty) {
        _message = 'No se han encontrado partidos en ese calendario.';
      } else {
        final club = ref.read(profileProvider).value?.clubName;
        _own = detectTeam(
          calendarTeams(_parsed),
          club: club,
          teamName: '${widget.team.name} ${widget.team.category}',
        );
        if (_own == null) {
          _message = 'Elige cuál es tu equipo en el calendario.';
        }
      }
    } on ApiException catch (e) {
      _message = switch (e.status) {
        400 => 'Solo se pueden abrir páginas de la federación (rffm.es).',
        429 => 'Demasiados intentos. Espera un minuto.',
        502 => 'La web de la federación no responde.',
        _ => 'No se pudo completar (${e.status}).',
      };
    } catch (_) {
      _message = 'No se pudo leer el calendario.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Partidos propios que aún no están: un equipo no juega dos veces el mismo día.
  List<CalendarMatch> get _fresh {
    final taken = {for (final m in widget.existing) DateUtils.dateOnly(m.date)};
    return [
      for (final m in _parsed)
        if ((m.home == _own || m.away == _own) &&
            !taken.contains(DateUtils.dateOnly(m.date)))
          m,
    ]..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> _import(List<CalendarMatch> fresh) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    var done = 0;
    try {
      final repo = ref.read(repositoryProvider);
      for (final m in fresh) {
        final home = m.home == _own;
        final goals = m.played ? m.goals : null;
        await repo.saveMatch(
          id: const Uuid().v4(),
          teamId: widget.team.id,
          opponent: home ? m.away : m.home,
          date: DateTime(
            m.date.year,
            m.date.month,
            m.date.day,
            m.time?.hour ?? 10,
            m.time?.minute ?? 0,
          ),
          isHome: home,
          competition: 'Jornada ${m.round}',
          finished: goals != null,
          ourScore: goals == null ? 0 : (home ? goals.home : goals.away),
          rivalScore: goals == null ? 0 : (home ? goals.away : goals.home),
        );
        done++;
      }
      ref.invalidate(matchesProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            done == 1
                ? 'Se importó 1 partido.'
                : 'Se importaron $done partidos.',
          ),
        ),
      );
    } on ApiException catch (e) {
      ref.invalidate(matchesProvider);
      _message = 'Se importaron $done partidos y falló uno (${e.status}).';
    } catch (_) {
      ref.invalidate(matchesProvider);
      _message = 'No se pudieron guardar los partidos.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teams = calendarTeams(_parsed);
    final fresh = _own == null ? const <CalendarMatch>[] : _fresh;
    final day = DateFormat('EEE d MMM', 'es');
    return AlertDialog(
      title: Text('Importar calendario de ${widget.team.name}'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pega el enlace del calendario en rffm.es, o el texto copiado '
                'de la página.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _input,
                minLines: 1,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Enlace o texto del calendario',
                  suffixIcon: IconButton(
                    tooltip: 'Cargar calendario',
                    icon: const Icon(Icons.search),
                    onPressed: _busy ? null : _load,
                  ),
                ),
                onSubmitted: (_) => _load(),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_message!),
                ),
              if (teams.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: teams.contains(_own) ? _own : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tu equipo en el calendario',
                  ),
                  items: [
                    for (final t in teams)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() => _own = v),
                ),
              ],
              if (_own != null) ...[
                const SizedBox(height: 12),
                Text(
                  fresh.isEmpty
                      ? 'No hay partidos nuevos que importar.'
                      : '${fresh.length} partidos nuevos',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                for (final m in fresh.take(8))
                  Text(
                    '${day.format(m.date)} · '
                    '${m.home == _own ? 'vs ${m.away}' : 'en ${m.home}'}'
                    '${m.played ? ' · ${m.score}' : ''}',
                  ),
                if (fresh.length > 8) Text('… y ${fresh.length - 8} más'),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy || fresh.isEmpty ? null : () => _import(fresh),
          child: Text(fresh.isEmpty ? 'Importar' : 'Importar ${fresh.length}'),
        ),
      ],
    );
  }
}
