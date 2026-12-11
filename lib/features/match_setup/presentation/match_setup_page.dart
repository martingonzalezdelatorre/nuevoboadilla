import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_player_card.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/pitch_view.dart';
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

/// Acciones de la hoja de un jugador.
enum _PlayerAction { toBench, toField, changeNumber, remove }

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

  /// Suplente elegido cuando el campo está lleno: el siguiente toque en un
  /// titular los intercambia.
  int? _benchPick;

  bool get _locked => _match.status != MatchStatus.scheduled;

  int get _starters =>
      _entries.where((e) => e.called && e.role == PlayerRole.starter).length;

  int get _calledCount => _entries.where((e) => e.called).length;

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
    final result = await showModalBottomSheet<int?>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NumberSheet(entry: e),
    );
    if (result == null) return;
    if (result == -1 || result == e.player.defaultNumber) {
      _updateEntry(index, e.copyWith(clearMatchNumber: true));
    } else {
      _updateEntry(index, e.copyWith(matchNumber: result));
    }
  }

  // ---- Alineación: banquillo <-> campo -------------------------------

  /// Convoca a un jugador: titular si quedan plazas en el campo y, si no,
  /// suplente.
  void _callUp(int index) {
    if (_calledCount >= SetupValidator.maxCalled) return;
    BqHaptics.action();
    _updateEntry(
      index,
      _entries[index].copyWith(
        called: true,
        role: _starters < _match.config.playersOnField
            ? PlayerRole.starter
            : PlayerRole.substitute,
      ),
    );
  }

  /// Toque en un suplente: al campo si hay hueco; si no, queda elegido para
  /// intercambiarlo con un titular.
  void _benchTap(int index) {
    if (_starters < _match.config.playersOnField) {
      BqHaptics.action();
      setState(() => _benchPick = null);
      _updateEntry(index, _entries[index].copyWith(role: PlayerRole.starter));
    } else {
      BqHaptics.tap();
      setState(() => _benchPick = _benchPick == index ? null : index);
    }
  }

  /// Toque en un titular del campo: con un suplente elegido, los
  /// intercambia; si no, abre sus acciones.
  void _fieldTap(int index) {
    final pick = _benchPick;
    if (pick != null) {
      BqHaptics.action();
      setState(() {
        _entries = [..._entries];
        _entries[index] = _entries[index].copyWith(role: PlayerRole.substitute);
        _entries[pick] = _entries[pick].copyWith(role: PlayerRole.starter);
        _benchPick = null;
      });
      return;
    }
    _showPlayerSheet(index);
  }

  Future<void> _showPlayerSheet(int index) async {
    final e = _entries[index];
    final action = await showModalBottomSheet<_PlayerAction>(
      context: context,
      builder: (_) => _PlayerSheet(entry: e),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _PlayerAction.toBench:
        BqHaptics.action();
        _updateEntry(index, e.copyWith(role: PlayerRole.substitute));
      case _PlayerAction.toField:
        _benchTap(index);
      case _PlayerAction.changeNumber:
        await _editNumber(index);
      case _PlayerAction.remove:
        BqHaptics.tap();
        setState(() => _benchPick = null);
        _updateEntry(index, e.copyWith(called: false));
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
      _benchPick = null;
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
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
    final pitch = _PitchPanel(
      entries: _entries,
      issues: issues,
      ready: ready,
      config: _match.config,
      benchPick: _benchPick,
      onFieldTap: _fieldTap,
      onCancelPick: () => setState(() => _benchPick = null),
    );
    final rosters = _RosterLists(
      entries: _entries,
      benchPick: _benchPick,
      canCall: _calledCount < SetupValidator.maxCalled,
      calledCount: _calledCount,
      onBenchTap: _benchTap,
      onBenchMenu: _showPlayerSheet,
      onCallUp: _callUp,
    );

    const gap = SizedBox(height: BqSpace.lg);
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 480;
    final Widget body;
    if (!isWide(context)) {
      body = ListView(
        padding: const EdgeInsets.all(BqSpace.lg),
        children: [details, gap, pitch, gap, rosters],
      );
    } else {
      // Tablet y escritorio: el campo a un lado y las listas al otro.
      Widget column(Widget child, {EdgeInsets? padding}) =>
          SingleChildScrollView(
            padding: padding ?? const EdgeInsets.all(BqSpace.lg),
            child: child,
          );
      final three = width >= 1000;
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpace.content),
          child: three
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: column(details)),
                    Expanded(
                      flex: 4,
                      child: column(
                        pitch,
                        padding: const EdgeInsets.symmetric(
                          vertical: BqSpace.lg,
                        ),
                      ),
                    ),
                    Expanded(flex: 3, child: column(rosters)),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: column(pitch)),
                    Expanded(
                      flex: 5,
                      child: column(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [details, gap, rosters],
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          0,
                          BqSpace.lg,
                          BqSpace.lg,
                          BqSpace.lg,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    }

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
          if (!_locked && narrow)
            IconButton(
              tooltip: l.cancel,
              icon: const Icon(Icons.undo),
              onPressed: _cancel,
            ),
        ],
      ),
      body: Column(
        children: [
          if (_locked) _Notice(text: l.matchLocked, icon: Icons.lock_outline),
          if (_pendingActa != null)
            _Notice(text: l.actaPending, icon: Icons.fact_check_outlined),
          Expanded(
            child: AbsorbPointer(
              absorbing: _locked,
              child: Form(key: _formKey, child: body),
            ),
          ),
        ],
      ),
      // Acciones principales abajo, al alcance del pulgar.
      bottomNavigationBar: _locked
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(top: BorderSide(color: t.outline)),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpace.content,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(BqSpace.md),
                      child: Row(
                        children: [
                          if (!narrow) ...[
                            TextButton(
                              onPressed: _cancel,
                              child: Text(l.cancel),
                            ),
                            const SizedBox(width: BqSpace.md),
                          ],
                          if (narrow)
                            IconButton.outlined(
                              tooltip: l.save,
                              icon: const Icon(Icons.save_outlined),
                              iconSize: 28,
                              style: IconButton.styleFrom(
                                minimumSize: const Size.square(BqTouch.primary),
                                side: BorderSide(color: t.outline),
                              ),
                              onPressed: () {
                                BqHaptics.action();
                                _save();
                              },
                            )
                          else
                            Expanded(
                              flex: 2,
                              child: BqButton(
                                label: l.save,
                                icon: Icons.save_outlined,
                                kind: BqButtonKind.outline,
                                large: true,
                                expand: true,
                                onPressed: _save,
                              ),
                            ),
                          const SizedBox(width: BqSpace.md),
                          Expanded(
                            flex: 3,
                            child: BqButton(
                              label: l.saveAndStart,
                              icon: Icons.play_arrow,
                              kind: BqButtonKind.accent,
                              large: true,
                              expand: true,
                              // Con un acta pendiente el partido pasa a
                              // terminado.
                              onPressed: ready && _pendingActa == null
                                  ? () => _save(goLive: true)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Aviso a todo el ancho bajo la barra superior.
class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      width: double.infinity,
      color: t.brandSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: BqSpace.lg,
        vertical: BqSpace.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: t.onBrandSoft),
          const SizedBox(width: BqSpace.md),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: t.onBrandSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bloque con borde fino sobre la superficie, como las tarjetas del sistema.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      padding: const EdgeInsets.all(BqSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: t.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: BqSpace.md),
          child,
        ],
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
    final t = context.bq;
    final c = match.config;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          title: l.setupDataTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: opponent,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.opponent),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.required : null,
              ),
              const SizedBox(height: BqSpace.md),
              _DateField(
                date: match.date,
                label: l.dateTime,
                onTap: onPickDate,
              ),
              const SizedBox(height: BqSpace.md),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.home_outlined),
                    label: Text(l.home),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.directions_bus_outlined),
                    label: Text(l.away),
                  ),
                ],
                selected: {match.isHome},
                onSelectionChanged: (s) {
                  BqHaptics.tap();
                  onHome(s.first);
                },
              ),
              const SizedBox(height: BqSpace.md),
              TextFormField(
                controller: competition,
                decoration: InputDecoration(labelText: l.competition),
              ),
            ],
          ),
        ),
        const SizedBox(height: BqSpace.lg),
        // Reglas del partido: plegadas, con un resumen a la vista.
        Material(
          color: t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BqRadius.mdAll,
            side: BorderSide(color: t.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: BqSpace.lg),
              childrenPadding: const EdgeInsets.fromLTRB(
                BqSpace.lg,
                0,
                BqSpace.lg,
                BqSpace.md,
              ),
              minTileHeight: BqTouch.primary,
              leading: Icon(Icons.tune, color: t.textMuted),
              title: Text(
                l.matchSettings,
                style: TextStyle(
                  color: t.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                l.matchSettingsSummary(
                  c.playersOnField,
                  c.numPeriods,
                  c.periodMinutes,
                ),
                style: TextStyle(color: t.textMuted),
              ),
              children: [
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
    final t = context.bq;
    void change(int v) {
      BqHaptics.tap();
      onChanged(v);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BqSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 16, color: t.text)),
          ),
          IconButton.filledTonal(
            iconSize: 24,
            onPressed: value > min ? () => change(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: t.number.copyWith(fontSize: 22),
            ),
          ),
          IconButton.filledTonal(
            iconSize: 24,
            onPressed: value < max ? () => change(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// El campo con los titulares, el estado de la preparación y, si hay un
/// suplente elegido, la indicación de a quién sustituye.
class _PitchPanel extends StatelessWidget {
  const _PitchPanel({
    required this.entries,
    required this.issues,
    required this.ready,
    required this.config,
    required this.benchPick,
    required this.onFieldTap,
    required this.onCancelPick,
  });
  final List<CallupEntry> entries;
  final List<SetupIssue> issues;
  final bool ready;
  final MatchConfig config;
  final int? benchPick;
  final void Function(int index) onFieldTap;
  final VoidCallback onCancelPick;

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
    final t = context.bq;
    final starters = [
      for (var i = 0; i < entries.length; i++)
        if (entries[i].called && entries[i].role == PlayerRole.starter) i,
    ];
    final dup = {
      for (final i in issues)
        if (i.type == SetupIssueType.duplicateNumber) i.number!,
    };
    final fieldOk = starters.length == config.playersOnField;
    final pick = benchPick;
    return _Panel(
      title: l.lineupTitle,
      trailing: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: BqSpace.md,
          vertical: BqSpace.xs + 2,
        ),
        decoration: BoxDecoration(
          color: fieldOk ? t.brandSoft : t.surfaceRaised,
          borderRadius: BorderRadius.circular(BqRadius.sm),
          border: Border.all(color: fieldOk ? t.brand : t.outline),
        ),
        child: Text(
          l.startersCount(starters.length, config.playersOnField),
          style: t.number.copyWith(
            fontSize: 13,
            color: fieldOk ? t.onBrandSoft : t.text,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: PitchView(
                aspectRatio: 0.8,
                players: [
                  for (final i in starters)
                    PitchPlayer(
                      number: entries[i].number,
                      name: entries[i].player.firstName,
                      position: entries[i].player.position,
                      highlight: dup.contains(entries[i].number),
                      // Con un suplente elegido, los titulares son el
                      // destino: se marcan para invitar a tocarlos.
                      selected: pick != null,
                      onTap: () => onFieldTap(i),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BqSpace.md),
          AnimatedSwitcher(
            duration: BqMotion.fast,
            child: pick != null
                ? _Hint(
                    key: const ValueKey('pick'),
                    icon: Icons.swap_vert,
                    text: l.lineupSwapPrompt(entries[pick].player.firstName),
                    accent: true,
                    onClose: onCancelPick,
                  )
                : starters.isEmpty
                ? _Hint(
                    key: const ValueKey('empty'),
                    icon: Icons.touch_app_outlined,
                    text: l.lineupEmpty,
                  )
                : _Status(
                    key: const ValueKey('status'),
                    issues: issues,
                    ready: ready,
                    text: (i) => _issueText(l, i),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Indicación bajo el campo (qué hacer a continuación).
class _Hint extends StatelessWidget {
  const _Hint({
    super.key,
    required this.icon,
    required this.text,
    this.accent = false,
    this.onClose,
  });
  final IconData icon;
  final String text;
  final bool accent;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final fg = accent ? t.onAccent : t.text;
    return Container(
      constraints: const BoxConstraints(minHeight: BqTouch.min),
      padding: const EdgeInsets.only(left: BqSpace.md),
      decoration: BoxDecoration(
        color: accent ? t.accent : t.surfaceRaised,
        borderRadius: BqRadius.smAll,
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: fg),
          const SizedBox(width: BqSpace.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: BqSpace.sm),
              child: Text(
                text,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              icon: Icon(Icons.close, color: fg),
              onPressed: onClose,
            )
          else
            const SizedBox(width: BqSpace.md),
        ],
      ),
    );
  }
}

/// Estado de la validación: errores en rojo, avisos en ámbar, listo en verde.
/// Cada línea lleva su icono, así no depende solo del color.
class _Status extends StatelessWidget {
  const _Status({
    super.key,
    required this.issues,
    required this.ready,
    required this.text,
  });
  final List<SetupIssue> issues;
  final bool ready;
  final String Function(SetupIssue) text;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    Widget line(IconData icon, Color color, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: BqSpace.sm),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: t.text,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
    final bool ok = ready && issues.isEmpty;
    return Container(
      padding: const EdgeInsets.all(BqSpace.md),
      decoration: BoxDecoration(
        color: ok ? t.brandSoft : t.surfaceRaised,
        borderRadius: BqRadius.smAll,
        border: Border.all(color: ok ? t.brand : t.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ok) line(Icons.check_circle, t.brand, l.setupReady),
          for (final i in issues)
            i.blocking
                ? line(Icons.error, t.danger, text(i))
                : line(Icons.warning_amber_rounded, t.injured, text(i)),
        ],
      ),
    );
  }
}

/// Banquillo y jugadores sin convocar. Tocar un suplente lo pone en el
/// campo; tocar uno sin convocar lo convoca.
class _RosterLists extends StatelessWidget {
  const _RosterLists({
    required this.entries,
    required this.benchPick,
    required this.canCall,
    required this.calledCount,
    required this.onBenchTap,
    required this.onBenchMenu,
    required this.onCallUp,
  });
  final List<CallupEntry> entries;
  final int? benchPick;
  final bool canCall;
  final int calledCount;
  final void Function(int index) onBenchTap;
  final void Function(int index) onBenchMenu;
  final void Function(int index) onCallUp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final bench = [
      for (var i = 0; i < entries.length; i++)
        if (entries[i].called && entries[i].role == PlayerRole.substitute) i,
    ]..sort((a, b) => entries[a].number.compareTo(entries[b].number));
    final out = [
      for (var i = 0; i < entries.length; i++)
        if (!entries[i].called) i,
    ];
    final dupCount = <int, int>{};
    for (final e in entries.where((e) => e.called)) {
      dupCount[e.number] = (dupCount[e.number] ?? 0) + 1;
    }
    final countStyle = t.number.copyWith(
      fontSize: 13,
      color: canCall ? t.text : t.danger,
    );

    Widget gapBetween(List<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: BqSpace.sm),
          rows[i],
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          title: l.benchTitle,
          trailing: Text(
            l.calledCount(calledCount, SetupValidator.maxCalled),
            style: countStyle,
          ),
          child: bench.isEmpty
              ? Text(l.lineupHint, style: TextStyle(color: t.textMuted))
              : gapBetween([
                  for (final i in bench)
                    _PlayerRow(
                      entry: entries[i],
                      selected: benchPick == i,
                      duplicated: (dupCount[entries[i].number] ?? 0) > 1,
                      onTap: () => onBenchTap(i),
                      trailing: IconButton(
                        tooltip: l.changeNumber,
                        icon: Icon(Icons.more_horiz, color: t.textMuted),
                        onPressed: () => onBenchMenu(i),
                      ),
                    ),
                ]),
        ),
        if (out.isNotEmpty) ...[
          const SizedBox(height: BqSpace.lg),
          _Panel(
            title: l.notCalledTitle,
            child: gapBetween([
              for (final i in out)
                _PlayerRow(
                  entry: entries[i],
                  muted: true,
                  onTap: canCall ? () => onCallUp(i) : null,
                  trailing: Padding(
                    padding: const EdgeInsets.all(BqSpace.md),
                    child: Icon(
                      Icons.add_circle_outline,
                      semanticLabel: l.callUpPlayer,
                      color: canCall ? t.brand : t.outline,
                    ),
                  ),
                ),
            ]),
          ),
        ],
      ],
    );
  }
}

/// Fila de un jugador del banquillo o sin convocar: dorsal, nombre y
/// posición. Toda la fila es táctil (64 dp).
class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.entry,
    required this.trailing,
    this.onTap,
    this.selected = false,
    this.duplicated = false,
    this.muted = false,
  });
  final CallupEntry entry;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool selected;
  final bool duplicated;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final custom = entry.matchNumber != null;
    return AnimatedContainer(
      duration: BqMotion.fast,
      curve: BqMotion.curve,
      decoration: BoxDecoration(
        color: selected ? t.brandSoft : t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(
          color: selected ? t.brand : t.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BqRadius.mdAll,
          onTap: onTap == null
              ? null
              : () {
                  BqHaptics.tap();
                  onTap!();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.primary),
            child: Padding(
              padding: const EdgeInsets.only(
                left: BqSpace.md,
                top: BqSpace.sm,
                bottom: BqSpace.sm,
              ),
              child: Row(
                children: [
                  Opacity(
                    opacity: muted ? 0.6 : 1,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        BqJersey(number: entry.number),
                        if (duplicated)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: t.injured,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.player.fullName +
                              (custom
                                  ? ' (${entry.player.defaultNumber})'
                                  : ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: muted ? t.textMuted : t.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if ((entry.player.position ?? '').isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            entry.player.position!.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.label,
                          ),
                        ],
                      ],
                    ),
                  ),
                  trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hoja corta con lo que se puede hacer con un jugador convocado.
class _PlayerSheet extends StatelessWidget {
  const _PlayerSheet({required this.entry});
  final CallupEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final starter = entry.role == PlayerRole.starter;
    Widget action(
      IconData icon,
      String label,
      _PlayerAction a, {
      Color? color,
    }) => ListTile(
      minTileHeight: BqTouch.comfy,
      leading: Icon(icon, color: color ?? t.text),
      title: Text(
        label,
        style: TextStyle(
          color: color ?? t.text,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      onTap: () => Navigator.pop(context, a),
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BqSpace.lg,
              0,
              BqSpace.lg,
              BqSpace.sm,
            ),
            child: Row(
              children: [
                BqJersey(number: entry.number, onField: starter),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Text(
                    entry.player.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (starter)
            action(
              Icons.event_seat_outlined,
              l.sendToBench,
              _PlayerAction.toBench,
            )
          else
            action(Icons.arrow_upward, l.sendToField, _PlayerAction.toField),
          action(
            Icons.pin_outlined,
            l.changeNumber,
            _PlayerAction.changeNumber,
          ),
          action(
            Icons.person_remove_outlined,
            l.removeFromCallup,
            _PlayerAction.remove,
            color: t.danger,
          ),
          const SizedBox(height: BqSpace.sm),
        ],
      ),
    );
  }
}

/// Hoja para cambiar el dorsal solo en este partido. Devuelve el dorsal,
/// `-1` para volver al habitual o nada si se descarta.
class _NumberSheet extends StatefulWidget {
  const _NumberSheet({required this.entry});
  final CallupEntry entry;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late final _ctrl = TextEditingController(text: '${widget.entry.number}');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_ctrl.text);
    if (n != null && n >= 0 && n <= 99) Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          BqSpace.lg,
          0,
          BqSpace.lg,
          MediaQuery.viewInsetsOf(context).bottom + BqSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BqJersey(number: widget.entry.number),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Text(
                    '${l.matchNumber} · ${widget.entry.player.fullName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: BqSpace.lg),
            TextField(
              controller: _ctrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: t.score.copyWith(fontSize: 36),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.matchNumber),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: BqSpace.lg),
            Row(
              children: [
                Expanded(
                  child: BqButton(
                    // -1 = dorsal habitual.
                    label: l.resetNumber,
                    kind: BqButtonKind.outline,
                    expand: true,
                    onPressed: () => Navigator.pop(context, -1),
                  ),
                ),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: BqButton(
                    label: l.save,
                    kind: BqButtonKind.primary,
                    expand: true,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Fecha y hora del partido como un campo de formulario de 56 dp.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.label,
    required this.onTap,
  });
  final DateTime date;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BqRadius.mdAll,
        side: BorderSide(color: t.outline),
      ),
      child: InkWell(
        borderRadius: BqRadius.mdAll,
        onTap: () {
          BqHaptics.tap();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BqTouch.comfy),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BqSpace.lg),
            child: Row(
              children: [
                Icon(Icons.event, color: t.textMuted),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label.toUpperCase(), style: t.label),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          DateFormat(
                            'EEE d MMM yyyy · HH:mm',
                            'es',
                          ).format(date),
                          style: TextStyle(
                            color: t.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
