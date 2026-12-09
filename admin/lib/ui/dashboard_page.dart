import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Panel principal: partidos en juego ahora y alineaciones de los próximos.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider);
    final teams = ref.watch(teamsProvider).value ?? const [];
    final profile = ref.watch(profileProvider).value;
    return PageBody(
      title: profile == null || profile.clubName.isEmpty
          ? 'Dashboard'
          : 'Dashboard · ${profile.clubName}',
      children: [
        whenData(matches, (all) {
          final live = all.where((m) => m.isLive).toList();
          final upcoming =
              all.where((m) => m.status == MatchStatus.scheduled).toList()
                ..sort((a, b) => a.date.compareTo(b.date));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Stat('En juego ahora', '${live.length}', Icons.play_circle),
                  _Stat('Próximos partidos', '${upcoming.length}', Icons.event),
                  _Stat('Equipos', '${teams.length}', Icons.groups),
                ],
              ),
              const SectionTitle('En juego ahora'),
              if (live.isEmpty)
                const EmptyNote('Ningún equipo está jugando en este momento.')
              else
                for (final m in live) MatchCard(match: m, showLineup: true),
              const SectionTitle('Próximos partidos y alineaciones'),
              if (upcoming.isEmpty)
                const EmptyNote('No hay partidos programados.')
              else
                for (final m in upcoming.take(8))
                  MatchCard(match: m, showLineup: true),
            ],
          );
        }),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(label, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
