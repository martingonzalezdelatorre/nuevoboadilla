import '../../teams/domain/team.dart';

/// Cálculos del resumen de «Mi club», comunes a la app y al panel.

/// Marcador de un partido terminado.
class ClubResult {
  const ClubResult(this.date, this.ourScore, this.rivalScore);
  final DateTime date;
  final int ourScore;
  final int rivalScore;
}

/// Victorias, empates y derrotas acumulados al acabar la semana [week].
class WeekTally {
  const WeekTally(this.week, this.wins, this.draws, this.losses);
  final DateTime week; // lunes
  final int wins;
  final int draws;
  final int losses;
}

/// Evolución por semanas con partidos. Se agrupa por semana porque cada equipo
/// lleva su propia numeración de jornadas.
List<WeekTally> seasonProgress(Iterable<ClubResult> results) {
  final sorted = [...results]..sort((a, b) => a.date.compareTo(b.date));
  final weeks = <WeekTally>[];
  var wins = 0, draws = 0, losses = 0;
  for (final r in sorted) {
    if (r.ourScore > r.rivalScore) {
      wins++;
    } else if (r.ourScore < r.rivalScore) {
      losses++;
    } else {
      draws++;
    }
    final monday = DateTime(
      r.date.year,
      r.date.month,
      r.date.day - (r.date.weekday - 1),
    );
    if (weeks.isNotEmpty && weeks.last.week == monday) weeks.removeLast();
    weeks.add(WeekTally(monday, wins, draws, losses));
  }
  return weeks;
}

/// Equipos por categoría, en el orden del catálogo (de menor a mayor edad).
Map<String, int> teamsByCategory(Iterable<String> categories) {
  final counts = <String, int>{};
  for (final c in categories) {
    final name = c.trim().isEmpty ? 'Sin categoría' : c.trim();
    counts[name] = (counts[name] ?? 0) + 1;
  }
  final order = [for (final c in defaultCategories) c.name];
  int rank(String name) {
    final i = order.indexOf(name);
    return i < 0 ? order.length : i;
  }

  final names = counts.keys.toList()
    ..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.compareTo(b);
    });
  return {for (final n in names) n: counts[n]!};
}

/// Competiciones distintas; «Liga · Jornada 3» y «Liga · Jornada 4» son una.
int competitionCount(Iterable<String?> competitions) {
  final jornada = RegExp(r'[\s·,\-–(]*\bjornada\b.*$');
  return {
    for (final c in competitions)
      (c ?? '').toLowerCase().replaceFirst(jornada, '').trim(),
  }.where((c) => c.isNotEmpty).length;
}
