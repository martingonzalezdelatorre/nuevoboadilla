import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_player_card.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/pitch_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../stats/presentation/season_stats_page.dart'
    show seasonStatsProvider;
import '../domain/position_group.dart';
import '../domain/team.dart';
import 'roster_import_dialog.dart';
import 'roster_widgets.dart';
import 'player_form_dialog.dart';
import 'teams_visuals.dart';

/// Pestaña «Jugadores»: filtros, tarjetas de la plantilla con sus minutos
/// frente al reparto justo y, al lado, el campo con la alineación del próximo
/// partido.
class RosterPlayersTab extends ConsumerStatefulWidget {
  const RosterPlayersTab({super.key, required this.teamId, required this.list});

  final int teamId;
  final List<Player> list;

  @override
  ConsumerState<RosterPlayersTab> createState() => _RosterPlayersTabState();
}

enum _Status { all, active, inactive }

class _RosterPlayersTabState extends ConsumerState<RosterPlayersTab> {
  final _search = TextEditingController();
  PositionGroup? _group;
  _Status _status = _Status.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = widget.list;
    if (list.isEmpty) {
      return BqPanel(
        child: FriendlyEmpty(
          icon: Icons.groups_outlined,
          message: l.noPlayers,
          hint: l.rosterEmptyHint,
          actions: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(BqTouch.min, BqTouch.comfy),
              ),
              onPressed: () => showRosterImport(
                context,
                teamId: widget.teamId,
                roster: list,
              ),
              icon: const Icon(Icons.upload_file),
              label: Text(l.importPlayers),
            ),
            BqButton(
              label: l.newPlayer,
              icon: Icons.person_add,
              kind: BqButtonKind.primary,
              onPressed: () => showPlayerForm(context, teamId: widget.teamId),
            ),
          ],
        ),
      );
    }

    // Minutos acumulados en la temporada (vacío mientras carga).
    final stats =
        ref.watch(seasonStatsProvider(widget.teamId)).value ?? const [];
    final minutesOf = {for (final s in stats) s.player.id: s.minutes};
    final activeCount = list.where((p) => p.active).length;
    final totalMinutes = [
      for (final p in list)
        if (p.active) minutesOf[p.id] ?? 0,
    ].fold<int>(0, (a, b) => a + b);
    final fair = activeCount == 0 ? 0 : (totalMinutes / activeCount).ceil();

    // Dorsales habituales repetidos en la plantilla (aviso suave).
    final byNumber = <int, List<Player>>{};
    for (final p in list.where((p) => p.active)) {
      byNumber.putIfAbsent(p.defaultNumber, () => []).add(p);
    }
    final query = _search.text.trim().toLowerCase();
    final shown = [
      for (final p in list)
        if ((_group == null || PositionGroup.of(p.position) == _group) &&
            (_status == _Status.all ||
                (_status == _Status.active) == p.active) &&
            (query.isEmpty ||
                p.fullName.toLowerCase().contains(query) ||
                '${p.defaultNumber}' == query))
          p,
    ]..sort((a, b) => a.defaultNumber.compareTo(b.defaultNumber));
    final groups = [
      for (final g in PositionGroup.values)
        if (list.any((p) => PositionGroup.of(p.position) == g)) g,
    ];

    Widget tile(Player p) => RosterPlayerTile(
      key: ValueKey(p.id),
      player: p,
      roster: list,
      minutes: minutesOf[p.id] ?? 0,
      targetMinutes: fair,
      duplicateOf: p.active
          ? (byNumber[p.defaultNumber] ?? const [])
                .where((o) => o.id != p.id)
                .firstOrNull
          : null,
    );

    final cards = shown.isEmpty
        ? const BqPanel(
            child: FriendlyEmpty(
              icon: Icons.search_off,
              message: 'Ningún jugador coincide con los filtros.',
            ),
          )
        : LayoutBuilder(
            builder: (context, box) {
              // Dos columnas cuando caben (tablet); una en el móvil.
              final columns = box.maxWidth >= 720 ? 2 : 1;
              const gap = BqSpace.sm;
              final width =
                  (box.maxWidth - gap * (columns - 1)) / columns - 0.01;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final p in shown) SizedBox(width: width, child: tile(p)),
                ],
              );
            },
          );

    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Filters(
          search: _search,
          onSearch: () => setState(() {}),
          groups: groups,
          group: _group,
          onGroup: (g) => setState(() => _group = g),
          status: _status,
          onStatus: (s) => setState(() => _status = s),
        ),
        const SizedBox(height: BqSpace.md),
        FairShareStrip(targetMinutes: fair),
        const SizedBox(height: BqSpace.md),
        AnimatedSwitcher(
          duration: BqMotion.fast,
          child: KeyedSubtree(
            key: ValueKey('$_group$_status$query'),
            child: cards,
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        final panel = _LineupPanel(teamId: widget.teamId);
        if (box.maxWidth >= 1000) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: table),
              const SizedBox(width: BqSpace.lg),
              Expanded(flex: 4, child: panel),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            table,
            const SizedBox(height: BqSpace.lg),
            panel,
          ],
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.search,
    required this.onSearch,
    required this.groups,
    required this.group,
    required this.onGroup,
    required this.status,
    required this.onStatus,
  });

  final TextEditingController search;
  final VoidCallback onSearch;
  final List<PositionGroup> groups;
  final PositionGroup? group;
  final ValueChanged<PositionGroup?> onGroup;
  final _Status status;
  final ValueChanged<_Status> onStatus;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = tokensOf(context);
    const gap = SizedBox(width: BqSpace.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: search,
          onChanged: (_) => onSearch(),
          decoration: const InputDecoration(
            hintText: 'Buscar por nombre o dorsal',
            prefixIcon: Icon(Icons.search),
            constraints: BoxConstraints(minHeight: BqTouch.comfy),
          ),
        ),
        const SizedBox(height: BqSpace.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              RosterFilterChip(
                label: 'Todos',
                selected: group == null,
                onSelected: (_) => onGroup(null),
              ),
              for (final g in groups) ...[
                gap,
                RosterFilterChip(
                  label: g.label,
                  selected: group == g,
                  onSelected: (_) => onGroup(g),
                ),
              ],
              const SizedBox(width: BqSpace.md),
              SizedBox(
                height: 28,
                child: VerticalDivider(width: 1, color: t.outline),
              ),
              const SizedBox(width: BqSpace.md),
              RosterFilterChip(
                label: 'Activos',
                selected: status == _Status.active,
                onSelected: (v) => onStatus(v ? _Status.active : _Status.all),
              ),
              gap,
              RosterFilterChip(
                label: l.inactive,
                selected: status == _Status.inactive,
                onSelected: (v) => onStatus(v ? _Status.inactive : _Status.all),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Campo con los titulares del próximo partido programado y su banquillo.
class _LineupPanel extends ConsumerWidget {
  const _LineupPanel({required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tokensOf(context);
    final matches = ref.watch(matchesProvider(teamId)).value ?? const [];
    final next =
        (matches.where((m) => m.status == MatchStatus.scheduled).toList()
              ..sort((a, b) => a.date.compareTo(b.date)))
            .firstOrNull;
    Widget body;
    if (next == null) {
      body = const FriendlyEmpty(
        icon: Icons.stadium_outlined,
        message:
            'No hay ningún partido programado. Crea uno para preparar '
            'la alineación.',
      );
    } else {
      final setup = ref.watch(
        matchSetupProvider((teamId: teamId, matchId: next.id)),
      );
      body = setup.when(
        loading: () => const SkeletonPulse(
          child: SkeletonBox(height: 220, radius: BqRadius.md),
        ),
        error: (e, _) => Text('$e'),
        data: (data) {
          final called = data.entries.where((e) => e.called).toList();
          final starters = [
            for (final e in called)
              if (e.role == PlayerRole.starter) e,
          ];
          final bench = [
            for (final e in called)
              if (e.role != PlayerRole.starter) e,
          ];
          if (called.isEmpty) {
            return FriendlyEmpty(
              icon: Icons.how_to_reg_outlined,
              message:
                  'Todavía no hay convocatoria para el partido contra '
                  '${next.opponent}.',
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PitchView(
                players: [
                  for (final e in starters)
                    PitchPlayer(
                      number: e.number,
                      name: e.player.firstName,
                      position: e.player.position,
                    ),
                ],
              ),
              const SizedBox(height: BqSpace.lg),
              Text('Suplentes'.toUpperCase(), style: t.label),
              const SizedBox(height: BqSpace.sm),
              if (bench.isEmpty)
                Text(
                  'Sin suplentes convocados.',
                  style: TextStyle(color: t.textMuted),
                )
              else
                Wrap(
                  spacing: BqSpace.sm,
                  runSpacing: BqSpace.sm,
                  children: [
                    for (final e in bench)
                      Container(
                        padding: const EdgeInsets.all(BqSpace.xs),
                        decoration: BoxDecoration(
                          borderRadius: BqRadius.smAll,
                          border: Border.all(color: t.outline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BqJersey(number: e.number, size: 32),
                            const SizedBox(width: BqSpace.sm),
                            Text(
                              e.player.fullName,
                              style: TextStyle(
                                color: t.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: BqSpace.sm),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      );
    }
    return BqPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.stadium_outlined, size: 20, color: t.textMuted),
              const SizedBox(width: BqSpace.sm),
              Expanded(
                child: Text(
                  next == null
                      ? 'Alineación'
                      : 'Alineación · vs ${next.opponent}',
                  style: TextStyle(
                    color: t.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BqSpace.md),
          body,
          if (next != null) ...[
            const SizedBox(height: BqSpace.md),
            BqButton(
              kind: BqButtonKind.tonal,
              expand: true,
              icon: Icons.tune,
              label: 'Gestionar titulares y suplentes',
              onPressed: () => context.go('/teams/$teamId/matches/${next.id}'),
            ),
          ],
        ],
      ),
    );
  }
}
