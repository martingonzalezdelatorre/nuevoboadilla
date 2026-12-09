import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/match_setup.dart';
import '../domain/acta_import.dart' show ActaImportPlan;
import 'acta_import_dialog.dart';
import 'providers.dart';

/// Preparación del partido: datos, configuración y convocatoria.
class MatchSetupPage extends ConsumerWidget {
  const MatchSetupPage({super.key, required this.teamId, this.matchId});
  final int teamId;
  final int? matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(
      matchSetupProvider((teamId: teamId, matchId: matchId)),
    );
    return data.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (d) => _SetupForm(
        initial: d,
        title: matchId == null ? l.newMatch : l.prepareMatch,
      ),
    );
  }
}

class _SetupForm extends ConsumerStatefulWidget {
  const _SetupForm({required this.initial, required this.title});
  final MatchSetupData initial;
  final String title;

  @override
  ConsumerState<_SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends ConsumerState<_SetupForm> {
  final _formKey = GlobalKey<FormState>();
  late MatchInfo _match = widget.initial.match;
  late List<CallupEntry> _entries = widget.initial.entries;
  late final _opponent = TextEditingController(text: _match.opponent);
  late final _competition = TextEditingController(
    text: _match.competition ?? '',
  );

  /// Acta cargada y aún sin guardar: al guardar sustituye convocatoria y
  /// minutos y el partido pasa a terminado.
  ActaImportPlan? _pendingActa;

  bool get _locked => _match.status != MatchStatus.scheduled;

  @override
  void dispose() {
    _opponent.dispose();
    _competition.dispose();
    super.dispose();
  }

  void _setConfig(MatchConfig c) =>
      setState(() => _match = _match.copyWith(config: c));

  void _updateEntry(int index, CallupEntry e) =>
      setState(() => _entries = [..._entries]..[index] = e);

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _match.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_match.date),
    );
    if (t == null) return;
    setState(
      () => _match = _match.copyWith(
        date: DateTime(d.year, d.month, d.day, t.hour, t.minute),
      ),
    );
  }

  Future<void> _editNumber(int index) async {
    final e = _entries[index];
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: '${e.number}');
    final result = await showDialog<int?>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${l.matchNumber} · ${e.player.fullName}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.matchNumber),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, -1), // -1 = dorsal habitual
            child: Text(l.resetNumber),
          ),
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(ctrl.text);
              if (n != null && n >= 0 && n <= 99) Navigator.pop(c, n);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (result == null) return;
    if (result == -1 || result == e.player.defaultNumber) {
      _updateEntry(index, e.copyWith(clearMatchNumber: true));
    } else {
      _updateEntry(index, e.copyWith(matchNumber: result));
    }
  }

  /// Guarda la preparación. Con [goLive] abre la pantalla del partido
  /// (donde se pulsa "Empezar partido"; allí se revalida todo).
  Future<void> _save({bool goLive = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final comp = _competition.text.trim();
    final m = _match.copyWith(
      opponent: _opponent.text.trim(),
      competition: comp,
      clearCompetition: comp.isEmpty,
    );
    final repo = ref.read(matchRepositoryProvider);
    final id = await repo.saveSetup(m, _entries);
    final plan = _pendingActa;
    if (plan != null) await repo.applyActa(id, plan); // pasa a terminado
    if (!mounted) return;
    context.go(
      plan != null
          ? '/teams/${m.teamId}/matches/$id/summary'
          : goLive
          ? '/teams/${m.teamId}/matches/$id/live'
          : '/teams/${m.teamId}/matches',
    );
  }

  /// Descarta lo editado y deja el formulario como estaba al entrar.
  void _cancel() {
    setState(() {
      _match = widget.initial.match;
      _entries = widget.initial.entries;
      _opponent.text = _match.opponent;
      _competition.text = _match.competition ?? '';
      _pendingActa = null;
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final issues = SetupValidator.validate(_match.config, _entries);
    final ready = SetupValidator.isReady(issues);

    final details = _DetailsSection(
      match: _match,
      opponent: _opponent,
      competition: _competition,
      onHome: (v) => setState(() => _match = _match.copyWith(isHome: v)),
      onPickDate: _pickDate,
      onConfig: _setConfig,
    );
    final callup = _CallupSection(
      entries: _entries,
      issues: issues,
      ready: ready,
      config: _match.config,
      onChanged: _updateEntry,
      onEditNumber: _editNumber,
    );

    final body = Form(
      key: _formKey,
      child: isWide(context)
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpace.content),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: details,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                        child: callup,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [details, const SizedBox(height: 16), callup],
            ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.go('/teams/${_match.teamId}/matches'),
        ),
        title: Text(widget.title),
        actions: [
          // Partido ya guardado y aún sin jugar: se puede rellenar con el
          // acta, y pasa a terminado.
          if (_match.id != null && !_locked)
            IconButton(
              tooltip: l.importActa,
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () async {
                final plan = await showActaImport(
                  context,
                  match: _match.copyWith(opponent: _opponent.text.trim()),
                );
                if (plan != null && mounted) {
                  setState(() => _pendingActa = plan);
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (_locked)
            MaterialBanner(
              content: Text(l.matchLocked),
              actions: const [SizedBox.shrink()],
            ),
          if (_pendingActa != null)
            MaterialBanner(
              content: Text(l.actaPending),
              actions: const [SizedBox.shrink()],
            ),
          Expanded(
            child: AbsorbPointer(absorbing: _locked, child: body),
          ),
        ],
      ),
      bottomNavigationBar: _locked
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  // Dos botones en una fila; en pantallas estrechas, apilados.
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final save = OutlinedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save),
                        label: Text(l.save),
                      );
                      final cancel = TextButton.icon(
                        onPressed: _cancel,
                        icon: const Icon(Icons.close),
                        label: Text(l.cancel),
                      );
                      final start = FilledButton.icon(
                        // Con un acta pendiente el partido pasa a terminado.
                        onPressed: ready && _pendingActa == null
                            ? () => _save(goLive: true)
                            : null,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l.saveAndStart),
                      );
                      if (c.maxWidth < 480) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: double.infinity, child: start),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: save),
                                const SizedBox(width: 8),
                                Expanded(child: cancel),
                              ],
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: cancel),
                          const SizedBox(width: 12),
                          Expanded(child: save),
                          const SizedBox(width: 12),
                          Expanded(child: start),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

/// Datos del partido + configuración.
class _DetailsSection extends StatelessWidget {
  const _DetailsSection({
    required this.match,
    required this.opponent,
    required this.competition,
    required this.onHome,
    required this.onPickDate,
    required this.onConfig,
  });
  final MatchInfo match;
  final TextEditingController opponent;
  final TextEditingController competition;
  final ValueChanged<bool> onHome;
  final VoidCallback onPickDate;
  final ValueChanged<MatchConfig> onConfig;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = match.config;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader('Datos del partido', icon: Icons.event_note),
              const SizedBox(height: 16),
              TextFormField(
                controller: opponent,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.opponent),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.required : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onPickDate,
                icon: const Icon(Icons.event),
                label: Text(
                  DateFormat('EEE d MMM yyyy · HH:mm', 'es').format(match.date),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.home),
                    label: Text(l.home),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.directions_bus),
                    label: Text(l.away),
                  ),
                ],
                selected: {match.isHome},
                onSelectionChanged: (s) => onHome(s.first),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: competition,
                decoration: InputDecoration(labelText: l.competition),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l.matchSettings, icon: Icons.tune),
              const SizedBox(height: 8),
              _Stepper(
                label: l.playersOnField,
                value: c.playersOnField,
                min: 3,
                max: 11,
                onChanged: (v) => onConfig(c.copyWith(playersOnField: v)),
              ),
              _Stepper(
                label: l.numPeriods,
                value: c.numPeriods,
                min: 1,
                max: 4,
                onChanged: (v) => onConfig(c.copyWith(numPeriods: v)),
              ),
              _Stepper(
                label: l.periodMinutes,
                value: c.periodMinutes,
                min: 5,
                max: 60,
                onChanged: (v) => onConfig(c.copyWith(periodMinutes: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.unlimitedSubs),
                value: c.unlimitedSubs,
                onChanged: (v) => onConfig(c.copyWith(unlimitedSubs: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Selector numérico con botones grandes - / +.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          IconButton.filledTonal(
            iconSize: 28,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton.filledTonal(
            iconSize: 28,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// Convocatoria: convocados, titular/suplente y dorsal del partido.
class _CallupSection extends StatelessWidget {
  const _CallupSection({
    required this.entries,
    required this.issues,
    required this.ready,
    required this.config,
    required this.onChanged,
    required this.onEditNumber,
  });
  final List<CallupEntry> entries;
  final List<SetupIssue> issues;
  final bool ready;
  final MatchConfig config;
  final void Function(int index, CallupEntry e) onChanged;
  final void Function(int index) onEditNumber;

  String _issueText(AppLocalizations l, SetupIssue i) => switch (i.type) {
    SetupIssueType.notEnoughCalled => l.issueNotEnoughCalled(
      i.actual,
      i.needed,
    ),
    SetupIssueType.tooManyCalled => l.issueTooManyCalled(i.actual, i.needed),
    SetupIssueType.startersMismatch => l.issueStartersMismatch(
      i.actual,
      i.needed,
    ),
    SetupIssueType.duplicateNumber => l.issueDuplicateNumber(
      i.number!,
      i.players.join(', '),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final calledCount = entries.where((e) => e.called).length;
    final dupNumbers = {
      for (final i in issues)
        if (i.type == SetupIssueType.duplicateNumber) i.number!,
    };

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            l.callup,
            icon: Icons.groups,
            trailing: Text(
              l.calledCount(calledCount, SetupValidator.maxCalled),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: calledCount >= SetupValidator.maxCalled
                    ? scheme.tertiary
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Resumen de validación: errores en rojo, avisos en ámbar, OK en verde.
          if (entries.isNotEmpty)
            Card(
              color: ready ? scheme.primaryContainer : scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ready && issues.isEmpty)
                      Row(
                        children: [
                          const Icon(Icons.check_circle),
                          const SizedBox(width: 8),
                          Expanded(child: Text(l.setupReady)),
                        ],
                      ),
                    for (final i in issues)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(
                              i.blocking
                                  ? Icons.error
                                  : Icons.warning_amber_rounded,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_issueText(l, i))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (entries.isEmpty)
            EmptyState(message: l.noCandidates, icon: Icons.person_add_alt),
          for (var i = 0; i < entries.length; i++)
            _CallupRow(
              entry: entries[i],
              duplicated:
                  entries[i].called && dupNumbers.contains(entries[i].number),
              // Con la convocatoria llena solo se puede quitar gente.
              canCall: calledCount < SetupValidator.maxCalled,
              onChanged: (e) => onChanged(i, _withDefaultRole(entries[i], e)),
              onEditNumber: () => onEditNumber(i),
            ),
        ],
      ),
    );
  }

  /// Al convocar a un jugador, su rol por defecto es titular mientras queden
  /// plazas en el campo; una vez completos los titulares, suplente.
  CallupEntry _withDefaultRole(CallupEntry before, CallupEntry after) {
    if (before.called || !after.called) return after;
    final starters = entries
        .where((e) => e.called && e.role == PlayerRole.starter)
        .length;
    return after.copyWith(
      role: starters < config.playersOnField
          ? PlayerRole.starter
          : PlayerRole.substitute,
    );
  }
}

class _CallupRow extends StatelessWidget {
  const _CallupRow({
    required this.entry,
    required this.duplicated,
    required this.canCall,
    required this.onChanged,
    required this.onEditNumber,
  });
  final CallupEntry entry;
  final bool duplicated;
  final bool canCall;
  final ValueChanged<CallupEntry> onChanged;
  final VoidCallback onEditNumber;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final custom = entry.matchNumber != null;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: entry.called ? theme.accent.withAlpha(16) : null,
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
        border: Border.all(
          color: entry.called
              ? theme.accent.withAlpha(90)
              : scheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Transform.scale(
              scale: 1.3,
              child: Checkbox(
                value: entry.called,
                onChanged: !entry.called && !canCall
                    ? null
                    : (v) => onChanged(entry.copyWith(called: v ?? false)),
              ),
            ),
            // Dorsal: pulsar para cambiarlo solo en este partido.
            ActionChip(
              onPressed: onEditNumber,
              backgroundColor: duplicated ? scheme.errorContainer : null,
              side: custom
                  ? BorderSide(color: scheme.tertiary, width: 2)
                  : null,
              label: Text(
                '${entry.number}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              tooltip: l.matchNumber,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120, maxWidth: 220),
              child: Text(
                entry.player.fullName +
                    (custom ? ' (${entry.player.defaultNumber})' : ''),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: entry.called ? null : scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (entry.called)
              SegmentedButton<PlayerRole>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: PlayerRole.starter,
                    label: Text(l.starter),
                  ),
                  ButtonSegment(
                    value: PlayerRole.substitute,
                    label: Text(l.substitute),
                  ),
                ],
                selected: {entry.role},
                onSelectionChanged: (s) =>
                    onChanged(entry.copyWith(role: s.first)),
              ),
          ],
        ),
      ),
    );
  }
}
