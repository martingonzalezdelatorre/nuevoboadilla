import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/admin_repository.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'acta_import_dialog.dart';

String formatClock(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String formatDate(DateTime d) => DateFormat("EEE d MMM, HH:mm", 'es').format(d);

/// Cuerpo común de las pantallas de gestión: cabecera con título y acciones,
/// ancho máximo y desplazamiento. El selector de club vive en la barra
/// superior del marco.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    this.tabs,
  });

  /// Pestañas bajo la cabecera.
  final Widget? tabs;
  final String title;
  final String? subtitle;

  /// Botones junto al título.
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageFrame(
      title: title,
      subtitle: subtitle,
      actions: actions,
      tabs: tabs,
      maxWidth: 1000,
      children: children,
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
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: active,
          icon: const Icon(Icons.unfold_more, size: 18),
          borderRadius: BorderRadius.circular(14),
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          items: [
            for (final c in clubs)
              DropdownMenuItem(value: c.id, child: Text(c.name)),
          ],
          onChanged: (id) {
            if (id != null) ref.read(selectedClubProvider.notifier).select(id);
          },
        ),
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
  Widget build(BuildContext context) => EmptyState(message: text);
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
  );
}

/// Fila de una lista de gestión (equipo, jugador, usuario...): icono o avatar,
/// título, detalle y acciones a la derecha, sobre una tarjeta.
class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        onTap: onTap,
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: TextStyle(color: muted, fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Insignia del estado del partido.
class StatusChip extends ConsumerWidget {
  const StatusChip(this.match, {super.key});
  final MatchInfo match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).isDark;
    final (label, color, pulse) = switch (match.status) {
      MatchStatus.inProgress => (
        match.paused
            ? 'Pausa ${formatClock(match.clockAt(ref.watch(tickProvider).value ?? DateTime.now()))}'
            : 'En juego ${formatClock(match.clockAt(ref.watch(tickProvider).value ?? DateTime.now()))}',
        match.paused
            ? AppColors.amber
            : (dark ? AppColors.green : AppColors.greenStrong),
        true,
      ),
      MatchStatus.finished => (
        'Finalizado',
        dark ? const Color(0xFF7FA8FF) : const Color(0xFF2563EB),
        false,
      ),
      MatchStatus.scheduled => (
        'Programado',
        dark ? const Color(0xFF9AA9BC) : const Color(0xFF52627A),
        false,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(dark ? 36 : 26),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            pulse && match.paused ? Icons.pause : Icons.circle,
            size: pulse && match.paused ? 12 : 8,
            color: color,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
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
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SurfaceCard(
        onTap: () => showMatchDetail(context, match, teamName),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TeamAvatar(home, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$home  ${started ? score : 'vs'}  $away',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(match),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              [
                if (team != null && team.category.isNotEmpty) team.category,
                formatDate(match.date),
                if (match.competition != null && match.competition!.isNotEmpty)
                  match.competition!,
              ].join(' · '),
              style: TextStyle(color: muted),
            ),
            if (showLineup) ...[
              const Divider(height: 28),
              LineupView(match: match),
            ],
          ],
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
          const SizedBox(height: 8),
          _Chips(first),
          if (bench.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Banquillo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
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
    runSpacing: 8,
    children: [
      for (final p in players)
        Chip(
          visualDensity: VisualDensity.compact,
          avatar: CircleAvatar(
            backgroundColor: AppColors.greenStrong,
            foregroundColor: Colors.white,
            child: Text(
              '${p.number}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (match.status != MatchStatus.scheduled) ...[
              Text(
                'Resultado: ${match.ourScore} - ${match.rivalScore}'
                '${match.isHome ? ' (local)' : ' (visitante)'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Goleadores, tarjetas, cambios y minutos todavía no se '
                'guardan en la API; solo la alineación y las expulsiones.',
              ),
              const SizedBox(height: 12),
            ],
            LineupView(match: match),
          ],
        ),
      ),
    ),
    actions: [
      // Solo quien puede editar partidos (la API lo vuelve a comprobar).
      TextButton.icon(
        onPressed: () {
          Navigator.of(context).pop();
          showActaImport(context, match: match);
        },
        icon: const Icon(Icons.description_outlined),
        label: const Text('Importar acta'),
      ),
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
          e.playerExists
              ? e.playerExistsMessage
              : e.status == 409
              ? conflict
              : 'No se pudo guardar (${e.status}).',
        ),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo conectar con el servidor.')),
    );
  }
}
