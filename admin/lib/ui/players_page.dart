import 'package:banquillo/features/teams/domain/team.dart' show playerPositions;
import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/app/widgets/team_header.dart';
import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:banquillo/features/stats/presentation/stats_overview.dart';
import 'package:banquillo/features/teams/domain/season.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';
import 'roster_import_dialog.dart';

/// Plantilla de un equipo, para el administrador del club.
class PlayersPage extends ConsumerStatefulWidget {
  const PlayersPage({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends ConsumerState<PlayersPage> {
  int _tab = 0;

  String get teamId => widget.teamId;

  @override
  Widget build(BuildContext context) {
    if (!(ref.watch(profileProvider).value?.isClubAdmin ?? false)) {
      return const PageBody(
        title: 'Plantilla',
        children: [EmptyNote('Solo para el administrador del club.')],
      );
    }
    final team = ref.watch(teamNamesProvider)[teamId];
    final players = ref.watch(playersProvider(teamId));
    final teamMatches = [
      for (final m in ref.watch(matchesProvider).value ?? const <MatchInfo>[])
        if (m.teamId == teamId) m,
    ]..sort((a, b) => a.date.compareTo(b.date));
    return PageBody(
      title: team == null ? 'Plantilla' : 'Plantilla · ${team.name}',
      subtitle: 'Jugadores, calendario y resultados del equipo',
      tabs: PageTabs(
        labels: const ['Jugadores', 'Calendario', 'Resultados'],
        selected: _tab,
        onTab: (i) => setState(() => _tab = i),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => context.go('/admin'),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Mi club'),
        ),
        OutlinedButton.icon(
          // Hace falta la plantilla actual para no repetir jugadores.
          onPressed: players.value == null
              ? null
              : () => showRosterImport(
                  context,
                  teamId: teamId,
                  roster: players.value!,
                ),
          icon: const Icon(Icons.upload),
          label: const Text('Importar jugadores'),
        ),
        FilledButton.icon(
          onPressed: () => _edit(context, ref, null),
          icon: const Icon(Icons.person_add),
          label: const Text('Nuevo jugador'),
        ),
      ],
      children: [
        TeamHeaderCard(
          name: team?.name ?? '',
          club: ref.watch(profileProvider).value?.clubName,
          category: team?.categoryLabel ?? '',
          season: seasonLabel(DateTime.now()),
          figures: [
            ('${players.value?.length ?? 0}', 'Jugadores'),
            ('${teamMatches.length}', 'Partidos'),
          ],
        ),
        const SizedBox(height: 16),
        if (_tab == 1)
          ..._calendar(teamMatches)
        else if (_tab == 2)
          ..._results(teamMatches)
        else
          whenData(players, (list) {
            if (list.isEmpty) {
              return const EmptyNote('Este equipo todavía no tiene jugadores.');
            }
            return Column(
              children: [
                for (final p in list)
                  ListCard(
                    leading: CircleAvatar(
                      radius: 21,
                      backgroundColor: AppColors.greenStrong,
                      foregroundColor: Colors.white,
                      child: Text(
                        '${p.number}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: p.fullName,
                    subtitle: p.position,
                    trailing: Wrap(
                      children: [
                        IconButton(
                          tooltip: 'Editar jugador',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(context, ref, p),
                        ),
                        IconButton(
                          tooltip: 'Dar de baja',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(context, ref, p),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          }),
      ],
    );
  }

  List<Widget> _calendar(List<MatchInfo> matches) {
    final upcoming = [
      for (final m in matches)
        if (m.status != MatchStatus.finished) m,
    ];
    if (upcoming.isEmpty) {
      return const [EmptyNote('No hay partidos programados ni en juego.')];
    }
    return [for (final m in upcoming) MatchCard(match: m)];
  }

  List<Widget> _results(List<MatchInfo> matches) {
    final finished = [
      for (final m in matches.reversed)
        if (m.status == MatchStatus.finished) m,
    ];
    if (finished.isEmpty) {
      return const [EmptyNote('Todavía no hay partidos terminados.')];
    }
    return [
      ResultsOverview([
        for (final m in finished) ClubResult(m.date, m.ourScore, m.rivalScore),
      ]),
      const SizedBox(height: 12),
      for (final m in finished) MatchCard(match: m),
    ];
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    RosterPlayer? player,
  ) async {
    var first = player?.firstName ?? '';
    var last = player?.lastName ?? '';
    var number = player == null ? '' : '${player.number}';
    var position = player?.position;
    final ok = await confirmDialog(
      context,
      player == null ? 'Nuevo jugador' : 'Editar jugador',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: first,
            autofocus: true,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (v) => first = v,
          ),
          TextFormField(
            initialValue: last,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Apellidos'),
            onChanged: (v) => last = v,
          ),
          TextFormField(
            initialValue: number,
            maxLength: 2,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Dorsal'),
            onChanged: (v) => number = v,
          ),
          DropdownButtonFormField<String>(
            initialValue: playerPositions.contains(position) ? position : null,
            decoration: const InputDecoration(labelText: 'Posición'),
            items: [
              for (final p in playerPositions)
                DropdownMenuItem(value: p, child: Text(p)),
            ],
            onChanged: (v) => position = v,
          ),
        ],
      ),
      'Guardar',
    );
    if (!ok || !context.mounted) return;
    final dorsal = int.tryParse(number.trim());
    if (first.trim().isEmpty || dorsal == null || dorsal < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faltan el nombre o el dorsal.')),
      );
      return;
    }
    final saved = RosterPlayer(
      id: player?.id,
      firstName: first.trim(),
      lastName: last.trim(),
      number: dorsal,
      position: position,
    );
    await saveChanges(context, () async {
      final repo = ref.read(repositoryProvider);
      await (player == null
          ? repo.addPlayers(teamId, [saved])
          : repo.updatePlayer(saved));
      ref.invalidate(playersProvider(teamId));
    });
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    RosterPlayer player,
  ) async {
    final ok = await confirmDialog(
      context,
      'Dar de baja',
      Text('${player.fullName} saldrá de la plantilla.'),
      'Dar de baja',
    );
    if (!ok || !context.mounted) return;
    await saveChanges(context, () async {
      await ref.read(repositoryProvider).deletePlayer(player.id!);
      ref.invalidate(playersProvider(teamId));
    });
  }
}
