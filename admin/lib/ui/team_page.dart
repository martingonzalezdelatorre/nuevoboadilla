import 'package:banquillo/app/design/bq_button.dart';
import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:banquillo/features/stats/presentation/stats_overview.dart';
import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:banquillo/features/teams/presentation/teams_visuals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'calendar_import_dialog.dart';
import 'common.dart';
import 'players_page.dart';

/// Ruta de la página de un equipo; [tab] abre una pestaña concreta.
String teamRoute(String teamId, {String? tab}) =>
    tab == null ? '/teams/$teamId' : '/teams/$teamId?tab=$tab';

enum TeamTab {
  data('Datos', 'datos'),
  trainers('Entrenadores', 'entrenadores'),
  roster('Plantilla', 'plantilla'),
  matches('Partidos', 'partidos'),
  stats('Estadísticas', 'estadisticas');

  const TeamTab(this.label, this.key);
  final String label;
  final String key;
}

/// Pestañas de cada perfil: el entrenador solo ve plantilla, partidos y
/// estadísticas (datos y entrenadores los cambian el administrador de club y
/// el coordinador).
List<TeamTab> teamTabsFor(Profile? profile) => (profile?.managesTeams ?? false)
    ? TeamTab.values
    : const [TeamTab.roster, TeamTab.matches, TeamTab.stats];

/// Partidos terminados de [teamId], del más antiguo al más reciente.
List<MatchInfo> finishedMatchesOf(Iterable<MatchInfo> matches, String teamId) =>
    [
      for (final m in matches)
        if (m.teamId == teamId && m.status == MatchStatus.finished) m,
    ]..sort((a, b) => a.date.compareTo(b.date));

/// Ganados, empatados y perdidos de [teamId]; `null` sin partidos terminados.
TeamRecord? teamRecordFor(Iterable<MatchInfo> matches, String teamId) =>
    TeamRecord.fromScores([
      for (final m in finishedMatchesOf(matches, teamId))
        (m.ourScore, m.rivalScore),
    ]);

/// Como [whenData], pero con el esqueleto de la lista mientras carga.
Widget whenTeamsData<T>(AsyncValue<T> v, Widget Function(T) build) => v.when(
  data: build,
  loading: () => const SkeletonList(count: 4),
  error: (e, _) => Padding(
    padding: const EdgeInsets.all(BqSpace.lg),
    child: Text('No se pudieron cargar los datos: $e'),
  ),
);

/// Todo un equipo en una página: ficha con sus datos, resumen de la
/// temporada y pestañas de datos, entrenadores, plantilla, partidos y
/// estadísticas.
class TeamPage extends ConsumerStatefulWidget {
  const TeamPage({super.key, required this.teamId, this.initialTab});

  final String teamId;
  final String? initialTab;

  @override
  ConsumerState<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends ConsumerState<TeamPage> {
  TeamTab? _tab;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final teams = ref.watch(teamsProvider);
    if (profile == null || !teams.hasValue) {
      return const PageBody(
        title: 'Equipo',
        children: [SkeletonList(count: 3)],
      );
    }
    final team = teams.value!.where((t) => t.id == widget.teamId).firstOrNull;
    final (backRoute, backLabel) = profile.isClubAdmin
        ? ('/admin', 'Mi club')
        : profile.isCoordinator
        ? ('/manage-teams', 'Gestión de equipos')
        : ('/teams', 'Equipos');
    final back = TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(BqTouch.min, BqTouch.min),
      ),
      onPressed: () => context.go(backRoute),
      icon: const Icon(Icons.arrow_back),
      label: Text(backLabel),
    );
    if (team == null) {
      return PageBody(
        title: 'Equipo',
        actions: [back],
        children: const [EmptyNote('No se encuentra este equipo.')],
      );
    }
    final tabs = teamTabsFor(profile);
    final wanted =
        _tab ?? tabs.where((t) => t.key == widget.initialTab).firstOrNull;
    final current = tabs.contains(wanted) ? wanted! : tabs.first;

    // Entrenadores del equipo: solo los ve quien gestiona equipos.
    final clubId = profile.clubId;
    final List<ClubUser>? assigned = profile.managesTeams && clubId != null
        ? [
            for (final u
                in ref.watch(usersProvider(clubId)).value ?? const <ClubUser>[])
              if (u.role == 'trainer' && u.teamIds.contains(team.id)) u,
          ]
        : null;
    final matches = ref.watch(matchesProvider).value ?? const <MatchInfo>[];
    final finished = finishedMatchesOf(matches, team.id);
    final playersCount = ref.watch(playersProvider(team.id)).value?.length;

    final header = _TeamHeader(
      team: team,
      playersCount: playersCount,
      trainers: assigned,
    );
    final side = _SidePanel(finished: finished, trainers: assigned);
    final tabsRow = PageTabs(
      labels: [for (final t in tabs) t.label],
      selected: tabs.indexOf(current),
      onTab: (i) => setState(() => _tab = tabs[i]),
    );
    final content = switch (current) {
      TeamTab.data => _DataTab(team: team),
      TeamTab.trainers => _TrainersTab(team: team),
      TeamTab.roster => RosterSection(teamId: team.id),
      TeamTab.matches => _MatchesTab(team: team),
      TeamTab.stats => _StatsTab(team: team),
    };

    return Scaffold(
      body: PageFrame(
        title: 'Equipo',
        subtitle: team.categoryLabel,
        maxWidth: 1100,
        actions: [back],
        children: [
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth >= 760) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: BqSpace.lg),
                          tabsRow,
                          const SizedBox(height: BqSpace.lg),
                          content,
                        ],
                      ),
                    ),
                    const SizedBox(width: BqSpace.lg),
                    SizedBox(width: 300, child: side),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: BqSpace.lg),
                  side,
                  const SizedBox(height: BqSpace.lg),
                  tabsRow,
                  const SizedBox(height: BqSpace.lg),
                  content,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

const _dash = '—';

/// Ficha del equipo: chapa grande, nombre y datos en cuadrícula de etiquetas
/// pequeñas con su valor en negrita.
class _TeamHeader extends StatelessWidget {
  const _TeamHeader({
    required this.team,
    required this.playersCount,
    required this.trainers,
  });

  final Team team;
  final int? playersCount;

  /// Entrenadores asignados; `null` si el perfil no los conoce.
  final List<ClubUser>? trainers;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final trainerNames = [
      for (final u in trainers ?? const <ClubUser>[])
        u.fullName.isEmpty ? u.email : u.fullName,
    ];
    final fields = [
      TeamField('Categoría', team.category.isEmpty ? _dash : team.category),
      TeamField('División', team.division.isEmpty ? _dash : team.division),
      TeamField('Fútbol', team.football == null ? _dash : '${team.football}'),
      TeamField('Jugadores', playersCount == null ? _dash : '$playersCount'),
      if (trainers != null)
        TeamField(
          'Entrenadores',
          trainerNames.isEmpty ? 'Sin entrenador' : trainerNames.join(', '),
        ),
    ];
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NOMBRE',
          style: t.label.copyWith(color: t.textMuted, fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        Text(
          team.name,
          style: TextStyle(
            color: t.text,
            fontSize: 24,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          team.categoryLabel,
          style: TextStyle(color: t.textMuted, fontSize: 13),
        ),
      ],
    );

    Widget grid(int columns, double width) {
      const gap = BqSpace.lg;
      final w = (width - gap * (columns - 1)) / columns - 0.01;
      return Wrap(
        spacing: gap,
        runSpacing: BqSpace.md,
        children: [for (final f in fields) SizedBox(width: w, child: f)],
      );
    }

    return BqPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: BqSpace.lg,
              vertical: BqSpace.md,
            ),
            decoration: BoxDecoration(
              color: t.brandSoft,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(BqRadius.md),
              ),
            ),
            child: Text(
              'FICHA DEL EQUIPO',
              style: t.label.copyWith(
                color: t.onBrandSoft,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(BqSpace.lg),
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth >= 520) {
                  const badge = 112.0;
                  final rest = box.maxWidth - badge - BqSpace.lg;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TeamBadge(
                        name: team.name,
                        category: team.category,
                        size: badge,
                      ),
                      const SizedBox(width: BqSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name,
                            const SizedBox(height: BqSpace.lg),
                            grid(rest >= 420 ? 3 : 2, rest),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TeamBadge(
                          name: team.name,
                          category: team.category,
                          size: 72,
                        ),
                        const SizedBox(width: BqSpace.md),
                        Expanded(child: name),
                      ],
                    ),
                    const SizedBox(height: BqSpace.lg),
                    grid(2, box.maxWidth),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Columna de resumen: partidos, goles, forma reciente y entrenadores.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.finished, required this.trainers});

  /// Partidos terminados, del más antiguo al más reciente.
  final List<MatchInfo> finished;
  final List<ClubUser>? trainers;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final r = TeamRecord.fromScores([
      for (final m in finished) (m.ourScore, m.rivalScore),
    ]);
    final played = r?.played ?? 0;
    final form = [
      for (final m in finished.reversed.take(5))
        m.ourScore > m.rivalScore
            ? _Result.win
            : m.ourScore == m.rivalScore
            ? _Result.draw
            : _Result.loss,
    ];
    const gap = SizedBox(height: BqSpace.xl);
    return BqPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TeamSectionTitle('Partidos'),
          TeamStatRow('Jugados', '$played'),
          TeamStatRow('Ganados', '${r?.wins ?? 0}'),
          TeamStatRow('Empatados', '${r?.draws ?? 0}'),
          TeamStatRow('Perdidos', '${r?.losses ?? 0}', last: true),
          gap,
          const TeamSectionTitle('Goles'),
          TeamStatRow('A favor', '${r?.goalsFor ?? 0}'),
          TeamStatRow('En contra', '${r?.goalsAgainst ?? 0}'),
          TeamStatRow(
            'Media por partido',
            (r?.goalsPerMatch ?? 0).toStringAsFixed(2),
            last: true,
          ),
          if (form.isNotEmpty) ...[
            gap,
            const TeamSectionTitle('Forma reciente'),
            const SizedBox(height: BqSpace.md),
            Row(
              children: [
                for (final f in form) ...[
                  _FormDot(f),
                  const SizedBox(width: BqSpace.sm),
                ],
              ],
            ),
          ],
          if (trainers != null) ...[
            gap,
            const TeamSectionTitle('Entrenadores'),
            const SizedBox(height: BqSpace.sm),
            if (trainers!.isEmpty)
              Text(
                'Sin entrenador',
                style: TextStyle(color: t.textMuted, fontSize: 14),
              )
            else
              for (final u in trainers!)
                Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    u.fullName.isEmpty ? u.email : u.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

enum _Result { win, draw, loss }

/// Círculo con V, E o D: el color nunca va solo.
class _FormDot extends StatelessWidget {
  const _FormDot(this.result);
  final _Result result;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final (letter, label, color) = switch (result) {
      _Result.win => ('V', 'Victoria', t.goal),
      _Result.draw => ('E', 'Empate', t.textMuted),
      _Result.loss => ('D', 'Derrota', t.danger),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(t.isDark ? 56 : 28),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Nombre, categoría y división del equipo, editables en la propia página.
class _DataTab extends ConsumerStatefulWidget {
  const _DataTab({required this.team});
  final Team team;

  @override
  ConsumerState<_DataTab> createState() => _DataTabState();
}

class _DataTabState extends ConsumerState<_DataTab> {
  late final _name = TextEditingController(text: widget.team.name);
  late final _division = TextEditingController(text: widget.team.division);
  String? _category;
  bool _init = false;

  @override
  void dispose() {
    _name.dispose();
    _division.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El equipo necesita nombre y categoría.')),
      );
      return;
    }
    await saveChanges(
      context,
      () => ref
          .read(repositoryProvider)
          .saveTeam(
            id: widget.team.id,
            name: _name.text.trim(),
            category: _category!,
            division: _division.text.trim(),
          ),
    );
    ref.invalidate(teamsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    return whenTeamsData(categories, (list) {
      if (!_init) {
        _init = true;
        // Una categoría antigua fuera del catálogo obliga a elegir otra.
        _category = list
            .where((c) => c.name == widget.team.category)
            .firstOrNull
            ?.name;
      }
      const field = BoxConstraints(minHeight: BqTouch.comfy);
      return BqPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TeamSectionTitle('Datos del equipo'),
            const SizedBox(height: BqSpace.lg),
            TextFormField(
              controller: _name,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Nombre del equipo',
                constraints: field,
              ),
            ),
            const SizedBox(height: BqSpace.sm),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                constraints: field,
              ),
              items: [
                for (final c in list)
                  DropdownMenuItem(value: c.name, child: Text(c.label)),
              ],
              onChanged: (v) => _category = v,
            ),
            const SizedBox(height: BqSpace.lg),
            TextFormField(
              controller: _division,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'División',
                hintText: 'Preferente, Primera división autonómica…',
                constraints: field,
              ),
            ),
            const SizedBox(height: BqSpace.md),
            Align(
              alignment: Alignment.centerLeft,
              child: BqButton(
                label: 'Guardar datos',
                icon: Icons.save_outlined,
                onPressed: _save,
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Entrenadores del equipo: quitar a los asignados y añadir otros del club.
class _TrainersTab extends ConsumerStatefulWidget {
  const _TrainersTab({required this.team});
  final Team team;

  @override
  ConsumerState<_TrainersTab> createState() => _TrainersTabState();
}

class _TrainersTabState extends ConsumerState<_TrainersTab> {
  String? _toAdd;

  Future<void> _set(String clubId, ClubUser u, {required bool assign}) =>
      saveChanges(context, () async {
        final ids = {...u.teamIds};
        assign ? ids.add(widget.team.id) : ids.remove(widget.team.id);
        try {
          await ref.read(repositoryProvider).setUserTeams(u.id, [...ids]);
        } finally {
          ref.invalidate(usersProvider(clubId));
        }
      });

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final clubId = ref.watch(profileProvider).value?.clubId;
    if (clubId == null) {
      return const EmptyNote('Solo para un club.');
    }
    return whenTeamsData(ref.watch(usersProvider(clubId)), (users) {
      final trainers = [
        for (final u in users)
          if (u.role == 'trainer') u,
      ];
      final assigned = [
        for (final u in trainers)
          if (u.teamIds.contains(widget.team.id)) u,
      ];
      final free = [
        for (final u in trainers)
          if (!u.teamIds.contains(widget.team.id)) u,
      ];
      String label(ClubUser u) => u.fullName.isEmpty ? u.email : u.fullName;
      final toAdd = free.any((u) => u.id == _toAdd) ? _toAdd : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TeamSectionTitle('Entrenadores del equipo'),
          const SizedBox(height: BqSpace.md),
          if (assigned.isEmpty)
            const EmptyNote('Este equipo todavía no tiene entrenador.')
          else
            for (final u in assigned) ...[
              _PersonTile(
                name: label(u),
                detail: u.email,
                category: widget.team.category,
                menu: IconButton(
                  tooltip: 'Quitar',
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(BqTouch.min),
                  ),
                  icon: Icon(Icons.person_remove_outlined, color: t.textMuted),
                  onPressed: () => _set(clubId, u, assign: false),
                ),
              ),
              const SizedBox(height: BqSpace.sm),
            ],
          const SizedBox(height: BqSpace.md),
          _StaffSection(team: widget.team),
          const SizedBox(height: BqSpace.md),
          if (free.isEmpty)
            Text(
              trainers.isEmpty
                  ? 'El club todavía no tiene entrenadores.'
                  : 'Todos los entrenadores del club ya llevan este equipo.',
              style: TextStyle(color: t.textMuted),
            )
          else
            BqPanel(
              child: Wrap(
                spacing: BqSpace.sm,
                runSpacing: BqSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: DropdownButtonFormField<String>(
                      initialValue: toAdd,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Añadir entrenador',
                        constraints: BoxConstraints(minHeight: BqTouch.comfy),
                      ),
                      items: [
                        for (final u in free)
                          DropdownMenuItem(value: u.id, child: Text(label(u))),
                      ],
                      onChanged: (v) => setState(() => _toAdd = v),
                    ),
                  ),
                  BqButton(
                    label: 'Añadir',
                    icon: Icons.person_add_alt,
                    onPressed: toAdd == null
                        ? null
                        : () => _set(
                            clubId,
                            free.firstWhere((u) => u.id == toAdd),
                            assign: true,
                          ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

/// Cuerpo técnico que figura en la federación (entrenador, segundos
/// entrenadores y delegados); se carga al importar la ficha del equipo.
class _StaffSection extends ConsumerWidget {
  const _StaffSection({required this.team});
  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffProvider(team.id)).value ?? const [];
    if (staff.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TeamSectionTitle('Cuerpo técnico (federación)'),
        const SizedBox(height: BqSpace.md),
        for (final s in staff) ...[
          _PersonTile(
            name: s.name,
            detail: s.roleLabel,
            category: team.category,
          ),
          const SizedBox(height: BqSpace.sm),
        ],
      ],
    );
  }
}

/// Fila compacta de una persona (entrenador): chapa, nombre y detalle.
class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.name,
    required this.detail,
    required this.category,
    this.menu,
  });
  final String name;
  final String detail;
  final String category;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      constraints: const BoxConstraints(minHeight: BqTouch.primary),
      padding: EdgeInsets.only(
        left: BqSpace.md,
        top: BqSpace.xs,
        bottom: BqSpace.xs,
        right: menu == null ? BqSpace.md : BqSpace.xs,
      ),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: Row(
        children: [
          TeamBadge(name: name, category: category, size: 40),
          const SizedBox(width: BqSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detail.isNotEmpty && detail != name)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: t.textMuted, fontSize: 13),
                  ),
              ],
            ),
          ),
          ?menu,
        ],
      ),
    );
  }
}

/// Partidos del equipo: resultados, calendario y la importación del calendario
/// de la federación. Al abrir uno se ve su alineación.
class _MatchesTab extends ConsumerWidget {
  const _MatchesTab({required this.team});
  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = [
      for (final m in ref.watch(matchesProvider).value ?? const <MatchInfo>[])
        if (m.teamId == team.id) m,
    ]..sort((a, b) => a.date.compareTo(b.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: BqButton(
            label: 'Importar calendario de la federación',
            icon: Icons.event_available_outlined,
            kind: BqButtonKind.outline,
            onPressed: () =>
                showCalendarImport(context, team: team, existing: matches),
          ),
        ),
        const SizedBox(height: BqSpace.lg),
        const TeamSectionTitle('Partidos'),
        const SizedBox(height: BqSpace.md),
        if (matches.isEmpty)
          const EmptyNote('Este equipo todavía no tiene partidos.')
        else
          for (final m in matches) MatchCard(match: m),
      ],
    );
  }
}

/// Resultados del equipo con sus partidos terminados (las cifras van en la
/// columna de resumen).
class _StatsTab extends ConsumerWidget {
  const _StatsTab({required this.team});
  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.bq;
    final finished = finishedMatchesOf(
      ref.watch(matchesProvider).value ?? const <MatchInfo>[],
      team.id,
    );
    if (finished.isEmpty) {
      return const EmptyNote('Todavía no hay partidos terminados.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TeamSectionTitle('Evolución de la temporada'),
        const SizedBox(height: BqSpace.md),
        ResultsOverview([
          for (final m in finished)
            ClubResult(m.date, m.ourScore, m.rivalScore),
        ]),
        const SizedBox(height: BqSpace.md),
        Text(
          'El máximo goleador no está disponible: la API no guarda los goles '
          'por jugador.',
          style: TextStyle(color: t.textMuted, fontSize: 13),
        ),
      ],
    );
  }
}
