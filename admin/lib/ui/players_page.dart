import 'package:banquillo/app/design/bq_button.dart';
import 'package:banquillo/app/design/bq_player_card.dart' show BqJersey;
import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/features/teams/presentation/teams_visuals.dart';
import 'package:banquillo/features/teams/domain/team.dart' show playerPositions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';
import 'roster_import_dialog.dart';
import 'team_page.dart' show whenTeamsData;

/// Minúsculas sin tildes ni espacios de más, para comparar nombres.
String normName(String s) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñ';
  const to = 'aaaaeeeeiiiioooouuuun';
  final b = StringBuffer();
  for (final c in s.toLowerCase().runes) {
    final ch = String.fromCharCode(c);
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Lo que se sabe de un jugador por las alineaciones de sus partidos.
class PlayerTally {
  int called = 0, starts = 0, sentOff = 0;
}

/// Cuenta convocatorias, titularidades y expulsiones de cada jugador de la
/// plantilla. Se une por nombre y, si no coincide, por dorsal. (La API no
/// guarda goles, asistencias, tarjetas amarillas ni minutos.)
Map<String, PlayerTally> tallyPlayers(
  List<RosterPlayer> roster,
  Iterable<List<LineupPlayer>> lineups,
) {
  roster = [
    for (final p in roster)
      if (p.id != null) p,
  ];
  final byName = {for (final p in roster) normName(p.fullName): p.id!};
  final byNumber = <int, String?>{};
  for (final p in roster) {
    byNumber[p.number] = byNumber.containsKey(p.number) ? null : p.id;
  }
  final out = {for (final p in roster) p.id!: PlayerTally()};
  for (final lineup in lineups) {
    for (final l in lineup) {
      final id = byName[normName(l.name)] ?? byNumber[l.number];
      final t = id == null ? null : out[id];
      if (t == null) continue;
      t.called++;
      if (l.starter) t.starts++;
      if (l.sentOff) t.sentOff++;
    }
  }
  return out;
}

/// Plantilla de un equipo: alta, importación, edición y datos por jugador.
/// La ven y la cambian el administrador de club, el coordinador y los
/// entrenadores del equipo.
class RosterSection extends ConsumerWidget {
  const RosterSection({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playersProvider(teamId));
    final lineups = ref.watch(teamLineupsProvider(teamId)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: BqSpace.sm,
          runSpacing: BqSpace.sm,
          children: [
            BqButton(
              label: 'Importar jugadores',
              icon: Icons.upload,
              kind: BqButtonKind.outline,
              // Hace falta la plantilla actual para no repetir jugadores.
              onPressed: players.value == null
                  ? null
                  : () => showRosterImport(
                      context,
                      teamId: teamId,
                      roster: players.value!,
                    ),
            ),
            BqButton(
              label: 'Nuevo jugador',
              icon: Icons.person_add,
              onPressed: () => _edit(context, ref, null),
            ),
          ],
        ),
        const SizedBox(height: BqSpace.lg),
        whenTeamsData(players, (list) {
          if (list.isEmpty) {
            return const EmptyNote('Este equipo todavía no tiene jugadores.');
          }
          final tally = lineups == null
              ? null
              : tallyPlayers(list, lineups.values);
          final sorted = [...list]..sort((a, b) => a.number - b.number);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeamSectionTitle('Plantilla', count: list.length),
              const SizedBox(height: BqSpace.md),
              if (tally != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: BqSpace.md),
                  child: Text(
                    'Convocado, titular y expulsado salen de las alineaciones '
                    'de los partidos. Goles, asistencias, amarillas y minutos '
                    'aún no se sincronizan con la API.',
                    style: TextStyle(color: context.bq.textMuted, fontSize: 13),
                  ),
                ),
              for (final p in sorted) ...[
                _PlayerTile(
                  player: p,
                  tally: tally?[p.id],
                  onEdit: () => _edit(context, ref, p),
                  onDelete: () => _delete(context, ref, p),
                ),
                const SizedBox(height: BqSpace.sm),
              ],
            ],
          );
        }),
      ],
    );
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

enum _PlayerAction { edit, delete }

/// Fila de jugador, con el diseño de la plantilla de la app: dorsal en chapa,
/// nombre, posición, lo que se sabe de sus alineaciones y menú de 48 dp.
class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    required this.player,
    required this.tally,
    required this.onEdit,
    required this.onDelete,
  });

  final RosterPlayer player;
  final PlayerTally? tally;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    Widget line(IconData icon, String label, {Color? color}) {
      final c = color ?? t.text;
      return Row(
        children: [
          Icon(icon, size: 22, color: c),
          const SizedBox(width: BqSpace.md),
          Text(
            label,
            style: TextStyle(
              color: c,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    final position = (player.position ?? '').isEmpty
        ? 'Sin posición'
        : player.position!;
    final tally = this.tally;
    return Container(
      constraints: const BoxConstraints(minHeight: BqTouch.primary),
      padding: const EdgeInsets.only(
        left: BqSpace.md,
        top: BqSpace.xs,
        bottom: BqSpace.xs,
      ),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: Row(
        children: [
          BqJersey(number: player.number, onField: true),
          const SizedBox(width: BqSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  position.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.label,
                ),
                if (tally != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Convocado ${tally.called} · Titular ${tally.starts} · '
                    'Expulsiones ${tally.sentOff}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: t.textMuted, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<_PlayerAction>(
            tooltip: 'Acciones de ${player.fullName}',
            icon: Icon(Icons.more_vert, color: t.textMuted),
            iconSize: 24,
            constraints: const BoxConstraints(minWidth: 220),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(BqTouch.min),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            onSelected: (a) => a == _PlayerAction.edit ? onEdit() : onDelete(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _PlayerAction.edit,
                height: BqTouch.min,
                child: line(Icons.edit_outlined, 'Editar jugador'),
              ),
              PopupMenuItem(
                value: _PlayerAction.delete,
                height: BqTouch.min,
                child: line(
                  Icons.delete_outline,
                  'Dar de baja',
                  color: t.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
