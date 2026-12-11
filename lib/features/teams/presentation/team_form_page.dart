import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/presentation/providers.dart' show canManageTeamsProvider;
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
    // Los entrenadores no crean ni editan equipos, solo sus jugadores.
    if (!ref.watch(canManageTeamsProvider)) {
      return Scaffold(
        body: PageFrame(
          title: title,
          actions: [
            TextButton.icon(
              onPressed: () => context.go('/teams'),
              icon: const Icon(Icons.arrow_back),
              label: Text(l.teams),
            ),
          ],
          children: [
            BqPanel(
              child: FriendlyEmpty(
                icon: Icons.lock_outline,
                message: l.teamsNoPermission,
              ),
            ),
          ],
        ),
      );
    }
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
                    flex: 2,
                    child: BqButton(
                      label: l.cancel,
                      kind: BqButtonKind.outline,
                      expand: true,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    flex: 3,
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
        subtitle: l.teamFormSubtitle,
        maxWidth: 640,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(BqTouch.min, BqTouch.min),
            ),
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: Text(l.back),
          ),
        ],
        children: [
          BqPanel(
            padding: const EdgeInsets.all(BqSpace.lg),
            child: Form(
              key: _key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TeamSectionTitle(l.teamFormDataTitle),
                  const SizedBox(height: BqSpace.lg),
                  // La chapa se actualiza al escribir: así se ve cómo quedará
                  // el equipo en la lista.
                  Row(
                    children: [
                      ListenableBuilder(
                        listenable: _name,
                        builder: (_, _) => TeamBadge(
                          name: _name.text.isEmpty ? '?' : _name.text,
                          category: _category ?? '',
                          size: 64,
                        ),
                      ),
                      const SizedBox(width: BqSpace.lg),
                      Expanded(
                        child: TextFormField(
                          controller: _name,
                          autofocus: widget.team == null,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: l.teamName,
                            helperText: l.teamFormHintName,
                            helperMaxLines: 2,
                            constraints: const BoxConstraints(
                              minHeight: BqTouch.comfy,
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? l.required
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BqSpace.lg),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: InputDecoration(
                      labelText: l.teamCategory,
                      helperText: l.teamFormHintCategory,
                      helperMaxLines: 2,
                      constraints: const BoxConstraints(
                        minHeight: BqTouch.comfy,
                      ),
                    ),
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
