import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../teams/presentation/providers.dart';
import '../../teams/presentation/teams_page.dart' show confirmDialog;
import '../../match_live/presentation/providers.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'calendar_import_dialog.dart';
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
        title: Text('${team?.name ?? ''} · ${l.matches}'),
        actions: [
          IconButton(
            tooltip: l.importCalendar,
            icon: const Icon(Icons.upload_file),
            onPressed: () => showCalendarImport(context, teamId: teamId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/teams/$teamId/matches/new'),
        icon: const Icon(Icons.add),
        label: Text(l.newMatch),
      ),
      body: matches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l.noMatches));
          // De arriba abajo: de la primera jornada a la última.
          final sorted = [...list]..sort((a, b) => a.date.compareTo(b.date));
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: sorted.length,
                itemBuilder: (_, i) => MatchTile(match: sorted[i]),
              ),
            ),
          );
        },
      ),
    );
  }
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
