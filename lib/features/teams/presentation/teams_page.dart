import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/presentation/providers.dart'
    show liveRepositoryProvider;
import '../../match_setup/domain/match_setup.dart' show MatchStatus;
import '../../match_setup/presentation/providers.dart' show matchesProvider;
import '../../sync/presentation/providers.dart' show canManageTeamsProvider;
import '../domain/team.dart';
import 'providers.dart';
import 'teams_layout.dart';
import 'teams_visuals.dart';

enum _TeamAction { edit, delete }

/// Ganados, empatados y perdidos de cada equipo con sus partidos terminados
/// (el marcador sale de lo importado o de los eventos, como en «Mi club»).
final _teamRecordsProvider = FutureProvider.autoDispose<Map<int, TeamRecord>>((
  ref,
) async {
  final teams = await ref.watch(teamsProvider.future);
  final live = ref.read(liveRepositoryProvider);
  final out = <int, TeamRecord>{};
  for (final t in teams) {
    final scores = <(int, int)>[];
    for (final m in await ref.watch(matchesProvider(t.id!).future)) {
      if (m.status != MatchStatus.finished) continue;
      final state = await live.load(m.id!);
      scores.add((state.ourScore, state.rivalScore));
    }
    final record = TeamRecord.fromScores(scores);
    if (record != null) out[t.id!] = record;
  }
  return out;
});

/// Lista de equipos con alta, edición y borrado.
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    final canManage = ref.watch(canManageTeamsProvider);
    final categories = ref.watch(categoriesProvider).value ?? defaultCategories;
    final texts = textsOf(l);
    // Balance de cada equipo; llega después de la lista, sin bloquearla.
    final records = ref.watch(_teamRecordsProvider).value ?? const {};

    return Scaffold(
      // En móvil se llega desde Inicio; con menú lateral no hace falta volver.
      appBar: isWide(context)
          ? null
          : AppBar(leading: BackButton(onPressed: () => context.go('/'))),
      // Acción frecuente abajo, al alcance del pulgar.
      floatingActionButton: !canManage || (teams.value ?? const []).isEmpty
          ? null
          : FloatingAction(
              label: l.newTeam,
              icon: Icons.add,
              onPressed: () => context.go('/teams/new'),
            ),
      body: teams.when(
        loading: () => TeamsSkeleton(texts: texts),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.teamsLoadError),
              const SizedBox(height: BqSpace.md),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(BqTouch.min, BqTouch.comfy),
                ),
                onPressed: () => ref.invalidate(teamsProvider),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
        data: (list) => TeamsLayout(
          texts: texts,
          categoryOrder: [for (final c in categories) c.name],
          emptyMessage: l.noTeams,
          emptyHint: l.teamsEmptyHint,
          emptyAction: canManage
              ? BqButton(
                  label: l.newTeam,
                  icon: Icons.add,
                  onPressed: () => context.go('/teams/new'),
                )
              : null,
          teams: [
            for (final team in list)
              TeamItem(
                name: team.name,
                category: team.category,
                football: footballFor(team.category, categories),
                detail: l.teamPlayersCount(
                  ref.watch(playersProvider(team.id!)).value?.length ?? 0,
                ),
                record: records[team.id],
                onTap: () => context.go('/teams/${team.id}'),
                menu: canManage ? _menu(context, ref, team) : null,
              ),
          ],
        ),
      ),
    );
  }

  /// Textos de la lista, de `app_es.arb`.
  static TeamsTexts textsOf(AppLocalizations l) => TeamsTexts(
    title: l.teams,
    subtitle: l.teamsSubtitle,
    searchHint: l.teamsSearchHint,
    all: l.teamsFilterAll,
    noMatch: l.teamsNoMatch,
    noCategory: l.teamsNoCategory,
    football: l.teamsFootball,
    teamCount: l.teamsCount,
    categoryCount: l.teamsCategoryCount,
    liveCount: l.teamsLiveCount,
    recordLabel: l.teamsRecordLabel,
  );

  Widget _menu(BuildContext context, WidgetRef ref, Team team) {
    final l = AppLocalizations.of(context);
    final t = tokensOf(context);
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

    return PopupMenuButton<_TeamAction>(
      tooltip: l.teamActions(team.name),
      icon: Icon(Icons.more_vert, color: t.textMuted),
      iconSize: 24,
      constraints: const BoxConstraints(minWidth: 220),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(BqTouch.min),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onSelected: (action) async {
        if (action == _TeamAction.edit) {
          context.go('/teams/${team.id}/edit');
          return;
        }
        final repo = ref.read(teamRepositoryProvider);
        final ok = await confirmDialog(context, l.confirmDeleteTeam(team.name));
        if (ok) await repo.deleteTeam(team.id!);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _TeamAction.edit,
          height: BqTouch.min,
          child: line(Icons.edit_outlined, l.editTeam),
        ),
        PopupMenuItem(
          value: _TeamAction.delete,
          height: BqTouch.min,
          child: line(Icons.delete_outline, l.delete, color: t.danger),
        ),
      ],
    );
  }
}

/// Diálogo de confirmación reutilizable.
Future<bool> confirmDialog(BuildContext context, String message) async {
  final l = AppLocalizations.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(c).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return r ?? false;
}
