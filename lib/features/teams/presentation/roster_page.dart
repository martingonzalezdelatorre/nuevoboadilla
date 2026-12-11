import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/team_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/calendar_import_dialog.dart';
import '../../match_setup/presentation/matches_layout.dart';
import '../../match_setup/presentation/matches_page.dart'
    show matchActions, matchItem;
import '../../match_setup/presentation/providers.dart';
import '../../sync/presentation/providers.dart' show canManageTeamsProvider;
import '../../stats/presentation/season_stats_page.dart';
import '../domain/season.dart';
import '../domain/team.dart';
import 'player_form_dialog.dart';
import 'providers.dart';
import 'roster_import_dialog.dart';
import 'roster_players_tab.dart';
import 'teams_visuals.dart';

/// Plantel de un equipo: cabecera con club, equipo, categoría y temporada, y
/// pestañas con jugadores, cuerpo técnico, calendario y estadísticas.
class RosterPage extends ConsumerStatefulWidget {
  const RosterPage({super.key, required this.teamId});
  final int teamId;

  @override
  ConsumerState<RosterPage> createState() => _RosterPageState();
}

class _RosterPageState extends ConsumerState<RosterPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final teamId = widget.teamId;
    final players = ref.watch(playersProvider(teamId));
    final matches = ref.watch(matchesProvider(teamId)).value ?? const [];
    final club = ref.watch(clubNameProvider).value;
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == teamId)
        .firstOrNull;
    final roster = players.value ?? const <Player>[];

    final iconStyle = IconButton.styleFrom(
      minimumSize: const Size.square(BqTouch.min),
    );

    return Scaffold(
      // Acción frecuente abajo, al alcance del pulgar.
      floatingActionButton: _tab == 0 && roster.isNotEmpty
          ? FloatingAction(
              label: l.newPlayer,
              icon: Icons.person_add,
              onPressed: () => showPlayerForm(context, teamId: teamId),
            )
          : null,
      body: PageFrame(
        title: 'Plantel',
        subtitle: 'Jugadores, calendario y estadísticas del equipo',
        maxWidth: 1180,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(BqTouch.min, BqTouch.min),
            ),
            onPressed: () => context.go('/teams'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Equipos'),
          ),
          IconButton.filledTonal(
            style: iconStyle,
            tooltip: l.importPlayers,
            icon: const Icon(Icons.upload_file),
            // Hace falta la plantilla cargada para detectar repetidos.
            onPressed: players.hasValue
                ? () => showRosterImport(
                    context,
                    teamId: teamId,
                    roster: players.requireValue,
                  )
                : null,
          ),
          if (ref.watch(canManageTeamsProvider))
            IconButton.filledTonal(
              style: iconStyle,
              tooltip: l.editTeam,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.go('/teams/$teamId/edit'),
            ),
        ],
        tabs: PageTabs(
          labels: const [
            'Jugadores',
            'Cuerpo técnico',
            'Calendario',
            'Estadísticas',
          ],
          selected: _tab,
          onTab: (i) => setState(() => _tab = i),
        ),
        children: [
          TeamHeaderCard(
            name: team?.name ?? '',
            club: club,
            category: team?.category ?? '',
            season: seasonLabel(DateTime.now()),
            figures: [
              ('${roster.where((p) => p.active).length}', 'Jugadores'),
              (
                '${matches.where((m) => m.status == MatchStatus.finished).length}',
                'Partidos jugados',
              ),
            ],
          ),
          const SizedBox(height: AppSpace.gap),
          switch (_tab) {
            0 => players.when(
              loading: () => const SkeletonList(),
              error: (e, _) => BqPanel(
                child: FriendlyEmpty(icon: Icons.error_outline, message: '$e'),
              ),
              data: (list) => RosterPlayersTab(teamId: teamId, list: list),
            ),
            1 => const BqPanel(
              child: FriendlyEmpty(
                icon: Icons.badge_outlined,
                message:
                    'Banquillo todavía no guarda el cuerpo técnico del '
                    'equipo. Cuando se pueda registrar, aparecerá aquí.',
              ),
            ),
            2 => _CalendarTab(teamId: teamId, teamName: team?.name ?? ''),
            _ => SeasonStatsBody(teamId: teamId, embedded: true),
          },
        ],
      ),
    );
  }
}

/// Pestaña «Calendario»: próximos partidos y resultados del equipo.
class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({required this.teamId, required this.teamName});
  final int teamId;
  final String teamName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider(teamId)).value ?? const [];
    final items = [
      for (final m in [...matches]..sort((a, b) => a.date.compareTo(b.date)))
        (m, matchItem(context, ref, m, teamName)),
    ];
    final upcoming = [
      for (final (m, i) in items)
        if (m.status != MatchStatus.finished) i,
    ];
    final results = [
      for (final (m, i) in items.reversed)
        if (m.status == MatchStatus.finished) i,
    ];
    Widget card(List<MatchItem> list, {required bool showDate}) => SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < list.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 18, endIndent: 18),
            MatchRow(list[i], showDate: showDate),
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: matchActions(
              context,
              onImport: () => showCalendarImport(context, teamId: teamId),
              onNew: () => context.go('/teams/$teamId/matches/new'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          BqPanel(
            child: FriendlyEmpty(
              icon: Icons.calendar_month_outlined,
              message: AppLocalizations.of(context).noMatches,
            ),
          )
        else ...[
          if (upcoming.isNotEmpty) ...[
            const SectionHeader('Próximos partidos'),
            const SizedBox(height: 10),
            card(upcoming, showDate: true),
            const SizedBox(height: 20),
          ],
          if (results.isNotEmpty) ...[
            const SectionHeader('Resultados'),
            const SizedBox(height: 10),
            card(results, showDate: true),
          ],
        ],
      ],
    );
  }
}
