import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../teams/presentation/providers.dart';
import '../../teams/presentation/teams_page.dart' show confirmDialog;
import '../../match_live/presentation/providers.dart';
import '../domain/match_setup.dart';
import 'calendar_import_dialog.dart';
import 'matches_layout.dart';
import 'providers.dart';

/// Lista de partidos de un equipo (histórico y próximos).
class MatchesPage extends ConsumerWidget {
  const MatchesPage({super.key, required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final matches = ref.watch(matchesProvider(teamId));
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == teamId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/teams/$teamId')),
        title: Text(team?.name ?? ''),
      ),
      // Acciones principales abajo, al alcance del pulgar.
      bottomNavigationBar: _MatchesBar(
        onImport: () => showCalendarImport(context, teamId: teamId),
        onNew: () => context.go('/teams/$teamId/matches/new'),
      ),
      body: matches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => MatchesLayout(
          emptyMessage: l.noMatches,
          subtitle: 'Partidos de ${team?.name ?? 'tu equipo'}',
          matches: [
            for (final m in list) matchItem(context, ref, m, team?.name ?? ''),
          ],
        ),
      ),
    );
  }
}

/// Barra inferior de la lista de partidos: importar el calendario y crear
/// un partido nuevo (la acción principal, en lima y grande).
class _MatchesBar extends StatelessWidget {
  const _MatchesBar({required this.onImport, required this.onNew});
  final VoidCallback onImport;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.all(BqSpace.md),
              child: Row(
                children: [
                  IconButton.outlined(
                    tooltip: l.importCalendar,
                    icon: const Icon(Icons.upload_file),
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(BqTouch.primary),
                      side: BorderSide(color: t.outline),
                    ),
                    onPressed: () {
                      BqHaptics.tap();
                      onImport();
                    },
                  ),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: BqButton(
                      label: l.newMatch,
                      icon: Icons.add,
                      kind: BqButtonKind.accent,
                      large: true,
                      expand: true,
                      onPressed: onNew,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botones «Importar calendario» y «Nuevo partido».
List<Widget> matchActions(
  BuildContext context, {
  required VoidCallback onImport,
  required VoidCallback onNew,
}) {
  final l = AppLocalizations.of(context);
  return [
    IconButton(
      tooltip: l.importCalendar,
      icon: const Icon(Icons.upload_file),
      onPressed: onImport,
    ),
    const SizedBox(width: BqSpace.sm),
    Flexible(
      child: BqButton(
        label: l.newMatch,
        icon: Icons.add,
        kind: BqButtonKind.accent,
        onPressed: onNew,
      ),
    ),
  ];
}

/// Fila de «Partidos» para un partido guardado en la app.
MatchItem matchItem(
  BuildContext context,
  WidgetRef ref,
  MatchInfo match,
  String teamName, {
  bool menu = true,
}) {
  final l = AppLocalizations.of(context);
  final live = match.status == MatchStatus.scheduled
      ? null
      : ref.watch(liveMatchProvider(match.id!)).value;
  final base = '/teams/${match.teamId}/matches/${match.id}';
  return MatchItem(
    date: match.date,
    team: teamName,
    opponent: match.opponent,
    isHome: match.isHome,
    competition: match.competition,
    state: switch (match.status) {
      MatchStatus.scheduled => MatchState.scheduled,
      MatchStatus.inProgress => MatchState.live,
      MatchStatus.finished => MatchState.finished,
    },
    score: live == null ? null : '${live.ourScore} - ${live.rivalScore}',
    // Programado: preparar. En juego: pantalla en vivo. Terminado: resumen.
    onTap: () => context.go(switch (match.status) {
      MatchStatus.scheduled => base,
      MatchStatus.inProgress => '$base/live',
      MatchStatus.finished => '$base/summary',
    }),
    menu: !menu
        ? null
        : PopupMenuButton<void>(
            tooltip: 'Acciones del partido contra ${match.opponent}',
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () async {
                  final repo = ref.read(matchRepositoryProvider);
                  final ok = await confirmDialog(
                    context,
                    l.confirmDeleteMatch(match.opponent),
                  );
                  if (ok) await repo.deleteMatch(match.id!);
                },
                child: ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: Text(l.delete),
                ),
              ),
            ],
          ),
  );
}

/// Fila de un partido. [teamName] se muestra en las listas de varios equipos.
class MatchTile extends ConsumerWidget {
  const MatchTile({super.key, required this.match, this.teamName});
  final MatchInfo match;
  final String? teamName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final status = switch (match.status) {
      MatchStatus.scheduled => l.statusScheduled,
      MatchStatus.inProgress => l.statusInProgress,
      MatchStatus.finished => l.statusFinished,
    };
    final date = DateFormat('EEE d MMM yyyy · HH:mm', 'es').format(match.date);
    // Resultado de los partidos terminados (nuestros goles - los del rival).
    final score = match.status == MatchStatus.finished
        ? ref.watch(liveMatchProvider(match.id!)).value
        : null;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(match.isHome ? Icons.home : Icons.directions_bus),
        title: Text(
          match.opponent,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            ?teamName,
            date,
            match.isHome ? l.home : l.away,
            if ((match.competition ?? '').isNotEmpty) match.competition!,
            status,
          ].join(' · '),
        ),
        // Programado: preparar. En juego: pantalla en vivo. Terminado: resumen.
        onTap: () => context.go(switch (match.status) {
          MatchStatus.scheduled => '/teams/${match.teamId}/matches/${match.id}',
          MatchStatus.inProgress =>
            '/teams/${match.teamId}/matches/${match.id}/live',
          MatchStatus.finished =>
            '/teams/${match.teamId}/matches/${match.id}/summary',
        }),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (score != null)
              Text(
                // Siempre "nosotros - rival".
                '${score.ourScore} - ${score.rivalScore}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  l.confirmDeleteMatch(match.opponent),
                );
                if (ok) {
                  await ref
                      .read(matchRepositoryProvider)
                      .deleteMatch(match.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
