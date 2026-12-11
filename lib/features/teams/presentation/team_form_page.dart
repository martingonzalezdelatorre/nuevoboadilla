import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import 'providers.dart';
import 'teams_visuals.dart';

/// Vista de alta/edición de un equipo ([teamId] nulo = alta).
class TeamFormPage extends ConsumerWidget {
  const TeamFormPage({super.key, this.teamId});
  final int? teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final title = teamId == null ? l.newTeam : l.editTeam;
    if (teamId == null) return _TeamForm(title: title);

    final teams = ref.watch(teamsProvider);
    return teams.when(
      loading: () => Scaffold(
        body: PageFrame(title: title, children: const [SkeletonList(count: 2)]),
      ),
      error: (e, _) => Scaffold(
        body: PageFrame(title: title, children: [Text('$e')]),
      ),
      data: (list) {
        final team = list.where((t) => t.id == teamId).firstOrNull;
        return _TeamForm(title: title, team: team);
      },
    );
  }
}

class _TeamForm extends ConsumerStatefulWidget {
  const _TeamForm({required this.title, this.team});
  final String title;
  final Team? team;

  @override
  ConsumerState<_TeamForm> createState() => _TeamFormState();
}

class _TeamFormState extends ConsumerState<_TeamForm> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.team?.name);
  late String? _category = (widget.team?.category.isNotEmpty ?? false)
      ? widget.team!.category
      : null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    await ref
        .read(teamRepositoryProvider)
        .saveTeam(
          Team(
            id: widget.team?.id,
            name: _name.text.trim(),
            category: _category ?? '',
          ),
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider).value ?? defaultCategories;
    // Conserva categorías antiguas de texto libre que no estén en la lista.
    final options = [
      for (final c in categories) (c.name, '${c.name} · Fútbol ${c.football}'),
      if (_category != null && footballFor(_category!, categories) == null)
        (_category!, _category!),
    ];
    return Scaffold(
      // Guardar y cancelar abajo, al alcance del pulgar.
      bottomNavigationBar: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(BqSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: BqButton(
                      label: l.cancel,
                      kind: BqButtonKind.outline,
                      expand: true,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    flex: 2,
                    child: BqButton(
                      label: l.save,
                      icon: Icons.check,
                      expand: true,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: PageFrame(
        title: widget.title,
        subtitle: 'Nombre y categoría del equipo',
        maxWidth: 640,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(BqTouch.min, BqTouch.min),
            ),
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Volver'),
          ),
        ],
        children: [
          BqPanel(
            padding: const EdgeInsets.all(BqSpace.xl),
            child: Form(
              key: _key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    autofocus: widget.team == null,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: l.teamName),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.required : null,
                  ),
                  const SizedBox(height: BqSpace.lg),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: InputDecoration(labelText: l.teamCategory),
                    isExpanded: true,
                    items: [
                      for (final (value, label) in options)
                        DropdownMenuItem(value: value, child: Text(label)),
                    ],
                    validator: (v) => v == null ? l.required : null,
                    onChanged: (v) => setState(() => _category = v),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
