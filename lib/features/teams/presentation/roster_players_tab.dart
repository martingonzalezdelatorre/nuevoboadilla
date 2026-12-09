import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/pitch_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../domain/position_group.dart';
import '../domain/team.dart';
import 'providers.dart';
import 'roster_import_dialog.dart';
import 'teams_page.dart' show confirmDialog;

/// Pestaña «Jugadores»: filtros, tabla de la plantilla y, al lado, el campo
/// con la alineación del próximo partido.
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
      return SurfaceCard(
        child: EmptyState(
          icon: Icons.groups_outlined,
          message: l.noPlayers,
          action: OutlinedButton.icon(
            onPressed: () =>
                showRosterImport(context, teamId: widget.teamId, roster: list),
            icon: const Icon(Icons.upload_file),
            label: Text(l.importPlayers),
          ),
        ),
      );
    }

    // Dorsales habituales repetidos en la plantilla (aviso suave).
    final counts = <int, int>{};
    for (final p in list.where((p) => p.active)) {
      counts[p.defaultNumber] = (counts[p.defaultNumber] ?? 0) + 1;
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
        const SizedBox(height: 12),
        if (shown.isEmpty)
          const SurfaceCard(
            child: EmptyState(
              icon: Icons.search_off,
              message: 'Ningún jugador coincide con los filtros.',
            ),
          )
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 640;
                return Column(
                  children: [
                    if (wide) const _TableHead(),
                    for (var i = 0; i < shown.length; i++) ...[
                      if (i > 0 || wide)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _PlayerRow(
                        player: shown[i],
                        wide: wide,
                        duplicated:
                            shown[i].active &&
                            (counts[shown[i].defaultNumber] ?? 0) > 1,
                      ),
                    ],
                  ],
                );
              },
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
              const SizedBox(width: AppSpace.gap),
              Expanded(flex: 4, child: panel),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            table,
            const SizedBox(height: AppSpace.gap),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: search,
          onChanged: (_) => onSearch(),
          decoration: const InputDecoration(
            hintText: 'Buscar por nombre o dorsal',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Todos'),
              selected: group == null,
              onSelected: (_) => onGroup(null),
            ),
            for (final g in groups)
              ChoiceChip(
                label: Text(g.label),
                selected: group == g,
                onSelected: (_) => onGroup(g),
              ),
            const SizedBox(height: 28, child: VerticalDivider(width: 12)),
            ChoiceChip(
              label: const Text('Activos'),
              selected: status == _Status.active,
              onSelected: (v) => onStatus(v ? _Status.active : _Status.all),
            ),
            ChoiceChip(
              label: Text(l.inactive),
              selected: status == _Status.inactive,
              onSelected: (v) => onStatus(v ? _Status.inactive : _Status.all),
            ),
          ],
        ),
      ],
    );
  }
}

class _TableHead extends StatelessWidget {
  const _TableHead();

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text('DORSAL', style: style)),
          Expanded(flex: 5, child: Text('JUGADOR', style: style)),
          Expanded(flex: 4, child: Text('POSICIÓN', style: style)),
          SizedBox(width: 72, child: Text('ACTIVO', style: style)),
          const SizedBox(width: 96),
        ],
      ),
    );
  }
}

/// Color del dorsal según la línea del campo.
Color _lineColor(PositionGroup g) => switch (g) {
  PositionGroup.goalkeeper => AppColors.amber,
  PositionGroup.defender => AppColors.blue,
  PositionGroup.midfielder => AppColors.greenStrong,
  PositionGroup.forward => AppColors.rose,
  PositionGroup.none => AppColors.night,
};

class _PlayerRow extends ConsumerWidget {
  const _PlayerRow({
    required this.player,
    required this.wide,
    required this.duplicated,
  });

  final Player player;
  final bool wide;
  final bool duplicated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final repo = ref.read(teamRepositoryProvider);
    final badge = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: duplicated
            ? scheme.error
            : player.active
            ? _lineColor(PositionGroup.of(player.position))
            : scheme.outline,
      ),
      child: Text(
        '${player.defaultNumber}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    );
    final avatar = CircleAvatar(
      radius: 19,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      backgroundImage: player.photo != null ? MemoryImage(player.photo!) : null,
      child: player.photo == null ? const Icon(Icons.person, size: 22) : null,
    );
    final name = Text(
      player.fullName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: player.active ? null : scheme.onSurfaceVariant,
      ),
    );
    final position = player.position ?? '—';
    final actions = [
      Switch(
        value: player.active,
        onChanged: (v) => repo.savePlayer(player.copyWith(active: v)),
      ),
      IconButton(
        tooltip: l.delete,
        icon: const Icon(Icons.delete_outline),
        onPressed: () async {
          final ok = await confirmDialog(
            context,
            l.confirmDeletePlayer(player.fullName),
          );
          if (ok) await repo.deletePlayer(player.id!);
        },
      ),
    ];
    void open() => context.go('/teams/${player.teamId}/players/${player.id}');

    if (wide) {
      return InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Row(
                  children: [
                    badge,
                    if (duplicated)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: scheme.error,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Row(
                  children: [
                    avatar,
                    const SizedBox(width: 12),
                    Expanded(child: name),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  position,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
              SizedBox(width: 72, child: actions[0]),
              SizedBox(
                width: 96,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: actions[1],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return InkWell(
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            badge,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name,
                  Text(
                    [position, if (!player.active) l.inactive].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// Campo con los titulares del próximo partido programado y su banquillo.
class _LineupPanel extends ConsumerWidget {
  const _LineupPanel({required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider(teamId)).value ?? const [];
    final next =
        (matches.where((m) => m.status == MatchStatus.scheduled).toList()
              ..sort((a, b) => a.date.compareTo(b.date)))
            .firstOrNull;
    Widget body;
    if (next == null) {
      body = const EmptyState(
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
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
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
            return EmptyState(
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
              const SizedBox(height: 14),
              Text('Suplentes', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              if (bench.isEmpty)
                Text(
                  'Sin suplentes convocados.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in bench)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: CircleAvatar(
                          backgroundColor: AppColors.night,
                          foregroundColor: Colors.white,
                          child: Text(
                            '${e.number}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        label: Text(e.player.fullName),
                      ),
                  ],
                ),
            ],
          );
        },
      );
    }
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            next == null ? 'Alineación' : 'Alineación · vs ${next.opponent}',
            icon: Icons.stadium_outlined,
          ),
          const SizedBox(height: 14),
          body,
          if (next != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => context.go('/teams/$teamId/matches/${next.id}'),
              icon: const Icon(Icons.tune),
              label: const Text('Gestionar titulares y suplentes'),
            ),
          ],
        ],
      ),
    );
  }
}
