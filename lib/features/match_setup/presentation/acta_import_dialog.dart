import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../core/import/import_source_bar.dart';
import '../../../core/import/import_sources.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/providers.dart';
import '../../match_live/domain/live_match.dart' show EventType;
import '../../match_live/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../domain/acta_import.dart';
import '../domain/match_setup.dart';

/// Abre el diálogo para cargar el acta de la federación de un partido
/// (enlace, captura o foto, o texto copiado) y guardar en él los minutos,
/// goles y tarjetas de tu equipo.
///
/// No guarda nada: devuelve lo que se importaría (o `null` si se cancela) para
/// que la pantalla lo muestre y el usuario decida con Guardar o Cancelar.
Future<ActaImportPlan?> showActaImport(
  BuildContext context, {
  required MatchInfo match,
}) {
  return showDialog<ActaImportPlan>(
    context: context,
    builder: (_) => _ActaImportDialog(match: match),
  );
}

class _ActaImportDialog extends ConsumerStatefulWidget {
  const _ActaImportDialog({required this.match});
  final MatchInfo match;

  @override
  ConsumerState<_ActaImportDialog> createState() => _ActaImportDialogState();
}

class _ActaImportDialogState extends ConsumerState<_ActaImportDialog> {
  Acta? _acta;
  bool _ourIsHome = true;
  bool _unreadable = false;

  /// El partido ya tiene convocatoria o eventos que el acta sustituirá.
  bool _hasData = false;

  @override
  void initState() {
    super.initState();
    _checkExisting();
  }

  Future<void> _checkExisting() async {
    final live = await ref.read(liveRepositoryProvider).load(widget.match.id!);
    if (mounted && (live.players.isNotEmpty || live.events.isNotEmpty)) {
      setState(() => _hasData = true);
    }
  }

  /// Lee lo cargado. Si es solo un enlace (p. ej. pegado), baja antes la página.
  Future<void> _load(String raw) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var text = raw.trim();
    if (RegExp(r'^https?://\S+$').hasMatch(text)) {
      try {
        text = await ImportSources.url(text);
      } on ImportException {
        messenger.showSnackBar(SnackBar(content: Text(l.importErrNetwork)));
        return;
      }
    }
    if (!mounted) return;
    final acta = readActa(text);
    setState(() {
      _acta = acta;
      _unreadable = acta == null;
      if (acta != null) {
        _ourIsHome = detectOurSideIsHome(
          acta,
          opponent: widget.match.opponent,
          matchIsHome: widget.match.isHome,
          club: ref.read(clubNameProvider).value,
        );
      }
    });
  }

  /// Avisos de jugadores nuevos del acta que ya están en otro equipo.
  List<String> _elsewhere = const [];

  /// Un jugador no puede estar en dos equipos: si algún jugador nuevo del
  /// acta ya existe en otro equipo no se importa nada hasta corregirlo.
  Future<void> _confirm(ActaImportPlan plan) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(teamRepositoryProvider);
    final found = <String>[];
    for (final p in plan.players.where((p) => p.isNew)) {
      final c = await repo.findPlayerConflict(
        teamId: widget.match.teamId,
        firstName: p.player.firstName,
        lastName: p.player.lastName,
      );
      if (c != null) {
        found.add(l.playerExistsInTeam(p.player.fullName, c.teamName));
      }
    }
    if (!mounted) return;
    if (found.isNotEmpty) {
      setState(() => _elsewhere = found);
      return;
    }
    Navigator.pop(context, plan);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final acta = _acta;

    ActaImportPlan? plan;
    if (acta != null) {
      final team = ref
          .watch(teamsProvider)
          .value
          ?.where((t) => t.id == widget.match.teamId)
          .firstOrNull;
      final roster =
          ref.watch(playersProvider(widget.match.teamId)).value ?? const [];
      final ours = _ourIsHome ? acta.home : acta.away;
      plan = buildActaPlan(
        acta: acta,
        ourIsHome: _ourIsHome,
        teamId: widget.match.teamId,
        roster: roster,
        base: widget.match.config,
        rules: ActaRules.forActa(
          competition: acta.competition,
          teamCategory: team?.category,
          hasSubs: ours.subs.isNotEmpty,
          fallback: widget.match.config,
        ),
      );
    }

    final Widget body = acta == null || plan == null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.actaHint),
              const SizedBox(height: 12),
              ImportSourceBar(
                allowLink: true,
                cellSeparator: '\n',
                linkTitle: l.actaLinkTitle,
                onText: _load,
              ),
              if (_unreadable)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    l.actaUnreadable,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          )
        : _Preview(
            acta: acta,
            plan: plan,
            match: widget.match,
            ourIsHome: _ourIsHome,
            hasData: _hasData,
            onSwap: () => setState(() => _ourIsHome = !_ourIsHome),
            onOther: () => setState(() {
              _acta = null;
              _unreadable = false;
            }),
          );

    return AlertDialog(
      title: Text(l.importActa),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              body,
              if (_elsewhere.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l.actaPlayersOtherTeams,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                for (final m in _elsewhere)
                  Text(
                    m,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: plan == null ? null : () => _confirm(plan!),
          child: Text(l.importActa),
        ),
      ],
    );
  }
}

/// Lo que se va a guardar: equipo, reglas de minutos, avisos y, por jugador,
/// minutos, goles y tarjetas.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.acta,
    required this.plan,
    required this.match,
    required this.ourIsHome,
    required this.hasData,
    required this.onSwap,
    required this.onOther,
  });

  final Acta acta;
  final ActaImportPlan plan;
  final MatchInfo match;
  final bool ourIsHome;
  final bool hasData;
  final VoidCallback onSwap;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final warning = TextStyle(color: theme.colorScheme.error);
    final ours = ourIsHome ? acta.home : acta.away;
    final rules = plan.rules;
    final date = acta.date;
    final sameDay = date == null || DateUtils.isSameDay(date, match.date);

    final players = [...plan.players]
      ..sort((a, b) {
        // Titulares primero, luego suplentes, cada grupo por dorsal.
        final byRole = a.role.index.compareTo(b.role.index);
        return byRole != 0 ? byRole : a.number.compareTo(b.number);
      });
    final newNames = [
      for (final p in plan.players)
        if (p.isNew) p.player.fullName,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.actaMatchTitle(
            acta.home.team,
            '${acta.home.score}',
            '${acta.away.score}',
            acta.away.team,
          ),
          style: theme.textTheme.titleMedium,
        ),
        if (acta.competition != null || date != null)
          Text(
            [
              if ((acta.competition ?? '').isNotEmpty) acta.competition!,
              if (acta.round != null) l.roundName(acta.round!),
              if (date != null) DateFormat('d MMM yyyy', 'es').format(date),
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(l.actaOurTeam(ours.team)),
            TextButton(onPressed: onSwap, child: Text(l.actaNotThisTeam)),
            TextButton(onPressed: onOther, child: Text(l.actaOther)),
          ],
        ),
        Text(
          rules.registeredSubs
              ? l.actaRulesRegistered(
                  '${rules.numPeriods}',
                  '${rules.periodMinutes}',
                )
              : l.actaRulesUnlisted(
                  '${ActaRules.unlistedSubstituteMinutes}',
                  '${rules.numPeriods}',
                  '${rules.periodMinutes}',
                ),
          style: theme.textTheme.bodySmall,
        ),
        if (hasData)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.actaReplace, style: warning),
          ),
        if (!sameDay)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.actaOtherDate(DateFormat('d MMM yyyy', 'es').format(date)),
              style: warning,
            ),
          ),
        if (acta.cardsApproximate)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.actaCardsApprox, style: theme.textTheme.bodySmall),
          ),
        if (plan.unmatchedEvents > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.actaUnmatched('${plan.unmatchedEvents}'),
              style: warning,
            ),
          ),
        if (newNames.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.actaNewPlayers('${newNames.length}', newNames.join(', ')),
              style: theme.textTheme.bodySmall,
            ),
          ),
        const Divider(height: 24),
        for (final p in players)
          _PlayerLine(
            player: p,
            goals: plan.count(plan.players.indexOf(p), EventType.goal),
            yellows: plan.count(plan.players.indexOf(p), EventType.yellow),
            reds: plan.count(plan.players.indexOf(p), EventType.red),
          ),
      ],
    );
  }
}

/// Lo que traerá un acta ya cargada y pendiente de guardar: resultado y, por
/// jugador, minutos, goles y tarjetas.
class ActaPlanPreview extends StatelessWidget {
  const ActaPlanPreview({super.key, required this.plan});
  final ActaImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final players = [...plan.players]
      ..sort((a, b) {
        final byRole = a.role.index.compareTo(b.role.index);
        return byRole != 0 ? byRole : a.number.compareTo(b.number);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${plan.ourScore} - ${plan.rivalScore}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const Divider(height: 24),
        for (final p in players)
          _PlayerLine(
            player: p,
            goals: plan.count(plan.players.indexOf(p), EventType.goal),
            yellows: plan.count(plan.players.indexOf(p), EventType.yellow),
            reds: plan.count(plan.players.indexOf(p), EventType.red),
          ),
      ],
    );
  }
}

class _PlayerLine extends StatelessWidget {
  const _PlayerLine({
    required this.player,
    required this.goals,
    required this.yellows,
    required this.reds,
  });
  final PlannedPlayer player;
  final int goals;
  final int yellows;
  final int reds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.bq;
    Widget card(Color color, int count) => Padding(
      padding: const EdgeInsets.only(left: BqSpace.sm - 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (count > 1) Text(' $count', style: theme.textTheme.bodySmall),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${player.number}',
              style: t.number.copyWith(fontSize: 15),
            ),
          ),
          Expanded(
            child: Text(
              player.player.fullName,
              overflow: TextOverflow.ellipsis,
              style: player.role == PlayerRole.starter
                  ? const TextStyle(fontWeight: FontWeight.w600)
                  : null,
            ),
          ),
          if (player.isNew)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(Icons.person_add_alt, size: 15),
            ),
          if (goals > 0) ...[
            const SizedBox(width: 6),
            const Icon(Icons.sports_soccer, size: 15),
            if (goals > 1) Text('$goals', style: theme.textTheme.bodySmall),
          ],
          if (yellows > 0) card(t.yellowCard, yellows),
          if (reds > 0) card(t.redCard, reds),
          SizedBox(
            width: 52,
            child: Text(
              "${player.minutes}'",
              textAlign: TextAlign.end,
              style: t.number.copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
