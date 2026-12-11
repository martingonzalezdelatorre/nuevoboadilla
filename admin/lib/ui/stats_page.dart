import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:banquillo/features/stats/presentation/stats_overview.dart';
import 'package:banquillo/features/stats/presentation/team_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Balance de partidos acumulado de un equipo o de un grupo de ellos.
class _Tally {
  int played = 0, wins = 0, draws = 0, losses = 0, scored = 0, conceded = 0;

  void add(ClubResult r) {
    played++;
    scored += r.ourScore;
    conceded += r.rivalScore;
    if (r.ourScore > r.rivalScore) {
      wins++;
    } else if (r.ourScore == r.rivalScore) {
      draws++;
    } else {
      losses++;
    }
  }

  int get diff => scored - conceded;
  List<int> get cells => [played, wins, draws, losses, scored, conceded, diff];
}

class _Line {
  const _Line(this.label, this.tally, {this.note = '', this.onTap});
  final String label;
  final String note;
  final _Tally tally;
  final VoidCallback? onTap;
}

/// Resultados del club, de una categoría o de un equipo, a partir de los
/// marcadores. Con muchos equipos se elige el ámbito en un buscador y las
/// tablas solo enseñan lo que tiene partidos.
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  TeamScope _scope = const TeamScope.all();
  bool _showEmpty = false;

  static ClubResult _result(MatchInfo m) =>
      ClubResult(m.date, m.ourScore, m.rivalScore);

  @override
  Widget build(BuildContext context) {
    final teams = [
      for (final t in ref.watch(teamsProvider).value ?? const <Team>[])
        ScopeTeam(
          id: t.id,
          name: t.name,
          category: t.category,
          division: t.division,
        ),
    ];
    final scope = _scope.validFor(teams);
    final inScope = scope.select(teams);
    final ids = {for (final t in inScope) t.id};
    return PageBody(
      title: 'Estadísticas',
      subtitle: 'Resultados de los partidos terminados',
      children: [
        whenData(ref.watch(matchesProvider), (all) {
          final finished = [
            for (final m in all)
              if (m.status == MatchStatus.finished && ids.contains(m.teamId)) m,
          ];
          final byTeam = <String, _Tally>{};
          for (final m in finished) {
            byTeam.putIfAbsent(m.teamId, _Tally.new).add(_result(m));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (teams.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: TeamScopeField(
                      teams: teams,
                      value: scope,
                      onChanged: (v) => setState(() {
                        _scope = v;
                        _showEmpty = false;
                      }),
                    ),
                  ),
                ),
              const SizedBox(height: BqSpace.lg),
              ResultsOverview([for (final m in finished) _result(m)]),
              ..._breakdown(teams, scope, inScope, byTeam),
            ],
          );
        }),
      ],
    );
  }

  List<Widget> _breakdown(
    List<ScopeTeam> teams,
    TeamScope scope,
    List<ScopeTeam> inScope,
    Map<String, _Tally> byTeam,
  ) {
    if (teams.isEmpty) {
      return const [
        SectionTitle('Comparativa de equipos'),
        EmptyNote('Todavía no hay equipos.'),
      ];
    }
    // Un solo equipo ya está resumido arriba.
    if (scope.teamId != null) return const [];

    final out = <Widget>[];
    if (scope.isAll) {
      final perCategory = <String, _Tally>{};
      final counts = <String, int>{};
      for (final t in inScope) {
        final c = t.category.isEmpty ? 'Sin categoría' : t.category;
        counts[c] = (counts[c] ?? 0) + 1;
        final tally = byTeam[t.id];
        final into = perCategory.putIfAbsent(c, _Tally.new);
        if (tally != null) {
          into
            ..played += tally.played
            ..wins += tally.wins
            ..draws += tally.draws
            ..losses += tally.losses
            ..scored += tally.scored
            ..conceded += tally.conceded;
        }
      }
      final lines = [
        for (final e in perCategory.entries)
          if (e.value.played > 0)
            _Line(
              e.key,
              e.value,
              note: '${counts[e.key]} equipos',
              onTap: e.key == 'Sin categoría'
                  ? null
                  : () => setState(() => _scope = TeamScope.category(e.key)),
            ),
      ];
      if (lines.isNotEmpty) {
        out
          ..add(const SectionTitle('Por categoría'))
          ..add(_StatsTable(first: 'Categoría', lines: lines));
      }
    }

    final withMatches = [
      for (final t in inScope)
        if (byTeam[t.id] != null)
          _Line(
            t.name,
            byTeam[t.id]!,
            onTap: () => setState(() => _scope = TeamScope.team(t.id)),
          ),
    ];
    final without = inScope.where((t) => byTeam[t.id] == null).toList();
    out.add(const SectionTitle('Equipos'));
    if (withMatches.isEmpty) {
      out.add(const EmptyNote('Todavía no hay partidos terminados.'));
    } else {
      out.add(_StatsTable(first: 'Equipo', lines: withMatches));
    }
    if (without.isNotEmpty) {
      out.add(
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _showEmpty = !_showEmpty),
            icon: Icon(_showEmpty ? Icons.expand_less : Icons.expand_more),
            label: Text(
              _showEmpty
                  ? 'Ocultar equipos sin partidos'
                  : '${without.length} equipos sin partidos terminados',
            ),
          ),
        ),
      );
      if (_showEmpty) {
        out.add(
          Wrap(
            spacing: BqSpace.sm,
            runSpacing: BqSpace.sm,
            children: [for (final t in without) Chip(label: Text(t.name))],
          ),
        );
      }
    }
    return out;
  }
}

/// Tabla de balances ordenable pulsando la cabecera. Pulsar una fila abre ese
/// equipo o categoría.
class _StatsTable extends StatefulWidget {
  const _StatsTable({required this.first, required this.lines});

  final String first;
  final List<_Line> lines;

  @override
  State<_StatsTable> createState() => _StatsTableState();
}

class _StatsTableState extends State<_StatsTable> {
  static const _headers = ['PJ', 'V', 'E', 'D', 'GF', 'GC', 'DG'];

  // Columna 0 = nombre; 1.. = cifras. Por defecto, más partidos primero.
  int _column = 1;
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final lines = [...widget.lines]
      ..sort((a, b) {
        final c = _column == 0
            ? a.label.compareTo(b.label)
            : a.tally.cells[_column - 1].compareTo(b.tally.cells[_column - 1]);
        return _ascending ? c : -c;
      });
    void sort(int column, bool ascending) => setState(() {
      _column = column;
      _ascending = ascending;
    });
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              sortColumnIndex: _column,
              sortAscending: _ascending,
              columnSpacing: 20,
              showCheckboxColumn: false,
              columns: [
                DataColumn(label: Text(widget.first), onSort: sort),
                for (final h in _headers)
                  DataColumn(label: Text(h), numeric: true, onSort: sort),
              ],
              rows: [
                for (final l in lines)
                  DataRow(
                    onSelectChanged: l.onTap == null ? null : (_) => l.onTap!(),
                    cells: [
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.label, overflow: TextOverflow.ellipsis),
                              if (l.note.isNotEmpty)
                                Text(
                                  l.note,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ),
                      for (final v in l.tally.cells) DataCell(Text('$v')),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
