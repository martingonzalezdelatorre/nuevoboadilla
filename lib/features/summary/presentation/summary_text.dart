import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../match_live/domain/live_match.dart';
import '../domain/match_summary.dart';

/// Textos del resumen compartidos por la pantalla, el PDF y el CSV.

/// "Entra 0' – Sale 22' | Entra 40' – Sale 58'"
String stintsText(AppLocalizations l, PlayerMinutes row) {
  return row.stints
      .map(
        (s) =>
            '${l.stintEnter(s.enter)} – ${s.exit == null ? l.stintOngoing : l.stintExit(s.exit!)}',
      )
      .join(' | ');
}

/// Descripción de un evento de la línea de tiempo.
String timelineText(AppLocalizations l, TimelineLine e) {
  final p = e.player ?? '?';
  return switch (e.type) {
    EventType.substitution => l.eventSub(p, e.other ?? '?'),
    EventType.goal =>
      e.other == null ? l.eventGoal(p) : l.eventGoalAssist(p, e.other!),
    EventType.opponentGoal => l.eventOpponentGoal,
    EventType.ownGoal => l.eventOwnGoal(p),
    EventType.yellow => l.eventYellow(p),
    EventType.red => l.eventRed(p),
    EventType.injury => l.eventInjury(p),
  };
}

String scorerText(AppLocalizations l, ScorerLine s) =>
    '${s.number} ${s.name}${s.ownGoal ? ' (${l.ownGoalShort})' : ''} '
    '${s.minutes.join(', ')}';

String summaryDate(DateTime d) =>
    DateFormat("EEEE d 'de' MMMM 'de' yyyy · HH:mm", 'es').format(d);

/// Nombre de archivo seguro: resumen_rival_20261130
String summaryFileName(MatchSummary s) {
  final slug = s.opponent
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final d = DateFormat('yyyyMMdd').format(s.date);
  return 'resumen_${slug.isEmpty ? 'partido' : slug}_$d';
}
