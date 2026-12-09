import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/admin_repository.dart';
import '../data/models.dart';
import '../data/providers.dart';

String formatClock(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String formatDate(DateTime d) => DateFormat("EEE d MMM, HH:mm", 'es').format(d);

/// Cuerpo común de las pantallas: título, ancho máximo y desplazamiento.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      automaticallyImplyLeading: false,
      actions: const [ClubSelector()],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    ),
  );
}

/// Elige el club que se ve. Solo aparece para el administrador.
class ClubSelector extends ConsumerWidget {
  const ClubSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeClubProvider);
    final clubs = [
      for (final c in ref.watch(clubsProvider).value ?? const <Club>[])
        if (!c.pending) c,
    ];
    if (active == null || clubs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: DropdownButton<String>(
        value: active,
        underline: const SizedBox.shrink(),
        items: [
          for (final c in clubs)
            DropdownMenuItem(value: c.id, child: Text(c.name)),
        ],
        onChanged: (id) {
          if (id != null) ref.read(selectedClubProvider.notifier).select(id);
        },
      ),
    );
  }
}

/// Convierte un `AsyncValue` en carga / error / contenido.
Widget whenData<T>(AsyncValue<T> v, Widget Function(T) build) => v.when(
  data: build,
  loading: () => const Padding(
    padding: EdgeInsets.all(32),
    child: Center(child: CircularProgressIndicator()),
  ),
  error: (e, _) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text('No se pudieron cargar los datos: $e'),
  ),
);

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(child: Text(text, textAlign: TextAlign.center)),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Insignia del estado del partido.
class StatusChip extends ConsumerWidget {
  const StatusChip(this.match, {super.key});
  final MatchInfo match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    switch (match.status) {
      case MatchStatus.inProgress:
        final now = ref.watch(tickProvider).value ?? DateTime.now();
        final clock = formatClock(match.clockAt(now));
        return Chip(
          avatar: Icon(
            match.paused ? Icons.pause_circle : Icons.circle,
            size: 14,
            color: match.paused ? scheme.onTertiaryContainer : Colors.red,
          ),
          label: Text(match.paused ? 'Pausa $clock' : 'En juego $clock'),
          visualDensity: VisualDensity.compact,
        );
      case MatchStatus.finished:
        return const Chip(
          label: Text('Finalizado'),
          visualDensity: VisualDensity.compact,
        );
      case MatchStatus.scheduled:
        return const Chip(
          label: Text('Programado'),
          visualDensity: VisualDensity.compact,
        );
    }
  }
}

/// Tarjeta de un partido: equipo, rival, marcador y estado.
class MatchCard extends ConsumerWidget {
  const MatchCard({super.key, required this.match, this.showLineup = false});

  final MatchInfo match;
  final bool showLineup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamNamesProvider)[match.teamId];
    final teamName = team?.name ?? 'Equipo';
    final home = match.isHome ? teamName : match.opponent;
    final away = match.isHome ? match.opponent : teamName;
    final started = match.status != MatchStatus.scheduled;
    final score = match.isHome
        ? '${match.ourScore} - ${match.rivalScore}'
        : '${match.rivalScore} - ${match.ourScore}';
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showMatchDetail(context, match, teamName),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$home  ${started ? score : 'vs'}  $away',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  StatusChip(match),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (team != null && team.category.isNotEmpty) team.category,
                  formatDate(match.date),
                  if (match.competition != null &&
                      match.competition!.isNotEmpty)
                    match.competition!,
                ].join(' · '),
              ),
              if (showLineup) ...[
                const Divider(height: 24),
                LineupView(match: match),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Alineación: en un partido en juego, quién está en el campo ahora; en los
/// demás, los titulares y el banquillo.
class LineupView extends ConsumerWidget {
  const LineupView({super.key, required this.match});
  final MatchInfo match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lineup = ref.watch(lineupProvider(match.id));
    return whenData(lineup, (players) {
      if (players.isEmpty) {
        return const Text('Todavía no hay alineación para este partido.');
      }
      final live = match.isLive;
      final first = players.where((p) => live ? p.onField : p.starter).toList();
      final bench = players.where((p) => !first.contains(p)).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            live ? 'En el campo' : 'Titulares',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          _Chips(first),
          if (bench.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Banquillo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            _Chips(bench),
          ],
        ],
      );
    });
  }
}

class _Chips extends StatelessWidget {
  const _Chips(this.players);
  final List<LineupPlayer> players;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final p in players)
        Chip(
          visualDensity: VisualDensity.compact,
          avatar: CircleAvatar(child: Text('${p.number}')),
          label: Text(
            p.sentOff ? '${p.name} (expulsado)' : p.name,
            style: p.sentOff
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
        ),
    ],
  );
}

Future<void> showMatchDetail(
  BuildContext context,
  MatchInfo match,
  String teamName,
) => showDialog<void>(
  context: context,
  builder: (_) => AlertDialog(
    title: Text('$teamName vs ${match.opponent}'),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(child: LineupView(match: match)),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cerrar'),
      ),
    ],
  ),
);

/// Pregunta con un contenido y los botones Cancelar y [ok].
Future<bool> confirmDialog(
  BuildContext context,
  String title,
  Widget content,
  String ok,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(child: content),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(ok),
          ),
        ],
      ),
    ) ??
    false;

/// Ejecuta un cambio y avisa si la API lo rechaza.
Future<void> saveChanges(
  BuildContext context,
  Future<void> Function() action, {
  String conflict = 'Ya existe un club o un usuario con ese nombre o correo.',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on ApiException catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e.status == 409 ? conflict : 'No se pudo guardar (${e.status}).',
        ),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo conectar con el servidor.')),
    );
  }
}
