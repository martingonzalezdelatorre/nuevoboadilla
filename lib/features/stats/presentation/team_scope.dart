import 'package:flutter/material.dart';

import '../../../app/design/bq_tokens.dart';

/// Un equipo tal como lo necesita el selector: sin depender de dónde viene.
class ScopeTeam {
  const ScopeTeam({
    required this.id,
    required this.name,
    this.category = '',
    this.division = '',
  });

  final String id;
  final String name;
  final String category;
  final String division;
}

/// De quién se ven los datos: todo el club, una categoría o un equipo.
class TeamScope {
  const TeamScope.all() : teamId = null, category = null;
  const TeamScope.team(String id) : teamId = id, category = null;
  const TeamScope.category(String name) : teamId = null, category = name;

  final String? teamId;
  final String? category;

  bool get isAll => teamId == null && category == null;

  /// Los equipos de [teams] que entran en este ámbito.
  List<ScopeTeam> select(List<ScopeTeam> teams) => [
    for (final t in teams)
      if (isAll ||
          t.id == teamId ||
          (category != null && _categoryOf(t) == category))
        t,
  ];

  /// Si [teamId] sigue existiendo; si no, vuelve a todo el club.
  TeamScope validFor(List<ScopeTeam> teams) {
    if (isAll) return this;
    return select(teams).isEmpty ? const TeamScope.all() : this;
  }

  String label(List<ScopeTeam> teams) {
    if (isAll) return 'Todo el club';
    if (category != null) return 'Categoría $category';
    return teams.where((t) => t.id == teamId).firstOrNull?.name ?? 'Equipo';
  }

  @override
  bool operator ==(Object other) =>
      other is TeamScope &&
      other.teamId == teamId &&
      other.category == category;

  @override
  int get hashCode => Object.hash(teamId, category);
}

const _noCategory = 'Sin categoría';

String _categoryOf(ScopeTeam t) =>
    t.category.isEmpty ? _noCategory : t.category;

String _plain(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u');

/// Botón que muestra el ámbito elegido y abre un buscador con los equipos
/// agrupados por categoría. Sirve igual con 5 equipos que con 500.
class TeamScopeField extends StatelessWidget {
  const TeamScopeField({
    super.key,
    required this.teams,
    required this.value,
    required this.onChanged,
  });

  final List<ScopeTeam> teams;
  final TeamScope value;
  final ValueChanged<TeamScope> onChanged;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<TeamScope>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => _ScopeSheet(teams: teams, value: value),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final inScope = value.select(teams).length;
    return Semantics(
      button: true,
      label: 'Elegir equipo o categoría: ${value.label(teams)}',
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BqRadius.mdAll,
          side: BorderSide(color: t.outline),
        ),
        child: InkWell(
          borderRadius: BqRadius.mdAll,
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.comfy),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BqSpace.lg,
                vertical: BqSpace.sm,
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: t.brand),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('VER DATOS DE', style: t.label),
                        const SizedBox(height: 2),
                        Text(
                          value.label(teams),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!value.isAll && value.category != null)
                    Padding(
                      padding: const EdgeInsets.only(right: BqSpace.sm),
                      child: Text('$inScope equipos', style: t.label),
                    ),
                  if (!value.isAll)
                    IconButton(
                      tooltip: 'Ver todo el club',
                      icon: const Icon(Icons.close),
                      onPressed: () => onChanged(const TeamScope.all()),
                    )
                  else
                    Icon(Icons.expand_more, color: t.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopeSheet extends StatefulWidget {
  const _ScopeSheet({required this.teams, required this.value});

  final List<ScopeTeam> teams;
  final TeamScope value;

  @override
  State<_ScopeSheet> createState() => _ScopeSheetState();
}

class _ScopeSheetState extends State<_ScopeSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final q = _plain(_query.text.trim());
    final searching = q.isNotEmpty;

    // Categorías con sus equipos, solo con los que coinciden con la búsqueda.
    final groups = <String, List<ScopeTeam>>{};
    for (final team in widget.teams) {
      if (searching && !_plain(team.name).contains(q)) continue;
      groups.putIfAbsent(_categoryOf(team), () => []).add(team);
    }
    final names = groups.keys.toList()..sort();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BqSpace.lg,
              0,
              BqSpace.lg,
              BqSpace.sm,
            ),
            child: TextField(
              controller: _query,
              autofocus: false,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar equipo',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searching
                    ? IconButton(
                        tooltip: 'Borrar búsqueda',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_query.clear),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: BqSpace.xl),
              children: [
                if (!searching)
                  ListTile(
                    minTileHeight: BqTouch.comfy,
                    leading: Icon(Icons.groups, color: t.brand),
                    title: const Text('Todo el club'),
                    trailing: widget.value.isAll
                        ? Icon(Icons.check, color: t.brand)
                        : null,
                    onTap: () =>
                        Navigator.of(context).pop(const TeamScope.all()),
                  ),
                if (groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(BqSpace.xl),
                    child: Text(
                      'Ningún equipo coincide.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.textMuted),
                    ),
                  ),
                for (final category in names)
                  _Group(
                    category: category,
                    teams: groups[category]!,
                    value: widget.value,
                    expanded:
                        searching ||
                        widget.value.category == category ||
                        groups[category]!.any(
                          (x) => x.id == widget.value.teamId,
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.category,
    required this.teams,
    required this.value,
    required this.expanded,
  });

  final String category;
  final List<ScopeTeam> teams;
  final TeamScope value;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final sorted = [...teams]..sort((a, b) => a.name.compareTo(b.name));
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        // La clave fuerza a respetar `expanded` cuando cambia la búsqueda.
        key: PageStorageKey('$category-$expanded'),
        initiallyExpanded: expanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: BqSpace.lg),
        minTileHeight: BqTouch.comfy,
        title: Text(
          category,
          style: TextStyle(
            color: t.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text('${teams.length} equipos', style: t.label),
        children: [
          ListTile(
            minTileHeight: BqTouch.min,
            contentPadding: const EdgeInsets.only(
              left: BqSpace.xl,
              right: BqSpace.lg,
            ),
            leading: Icon(Icons.select_all, color: t.brand),
            title: Text('Toda la categoría $category'),
            trailing: value.category == category
                ? Icon(Icons.check, color: t.brand)
                : null,
            onTap: () =>
                Navigator.of(context).pop(TeamScope.category(category)),
          ),
          for (final team in sorted)
            ListTile(
              minTileHeight: BqTouch.min,
              contentPadding: const EdgeInsets.only(
                left: BqSpace.xl,
                right: BqSpace.lg,
              ),
              title: Text(team.name),
              subtitle: team.division.isEmpty ? null : Text(team.division),
              trailing: value.teamId == team.id
                  ? Icon(Icons.check, color: t.brand)
                  : null,
              onTap: () => Navigator.of(context).pop(TeamScope.team(team.id)),
            ),
        ],
      ),
    );
  }
}
