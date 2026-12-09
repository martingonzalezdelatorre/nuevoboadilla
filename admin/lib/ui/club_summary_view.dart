import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:banquillo/features/club/presentation/club_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Resumen del club para su administrador, encima de la gestión.
class ClubSummary extends ConsumerWidget {
  const ClubSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final clubId = profile?.clubId;
    if (profile == null || clubId == null) return const SizedBox.shrink();
    final teams = ref.watch(teamsProvider);
    final matches = ref.watch(matchesProvider);
    final users = ref.watch(usersProvider(clubId));
    // El primero que falle (o siga cargando) decide lo que se ve.
    return whenData(teams, (teamList) {
      return whenData(matches, (matchList) {
        return whenData(users, (userList) {
          return ClubOverview(
            name: profile.clubName,
            // El servidor no guarda el escudo: se muestra uno genérico.
            crest: const Icon(Icons.shield_outlined, size: 64),
            stats: [
              ClubStat(Icons.groups, 'Equipos', teamList.length),
              ClubStat(
                Icons.sports,
                'Entrenadores',
                userList.where((u) => u.role == 'trainer').length,
              ),
              ClubStat(Icons.calendar_month, 'Partidos', matchList.length),
              ClubStat(
                Icons.emoji_events,
                'Competiciones',
                competitionCount(matchList.map((m) => m.competition)),
              ),
            ],
            categories: teamsByCategory(teamList.map((t) => t.category)),
            progress: seasonProgress([
              for (final m in matchList)
                if (m.status == MatchStatus.finished)
                  ClubResult(m.date, m.ourScore, m.rivalScore),
            ]),
          );
        });
      });
    });
  }
}
