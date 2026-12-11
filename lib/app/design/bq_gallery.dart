import 'package:flutter/material.dart';

import 'bq_button.dart';
import 'bq_event.dart';
import 'bq_player_card.dart';
import 'bq_scoreboard.dart';
import 'bq_tokens.dart';

/// Galería de los componentes base del nuevo diseño (solo para revisión).
class BqGallery extends StatelessWidget {
  const BqGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final scoreboard = BqScoreboard(
      home: 'CD Boadilla',
      away: 'Rayo Majadahonda B',
      homeGoals: 2,
      awayGoals: 1,
      clock: '34:12',
      periodLabel: '1.ª parte',
      running: true,
    );
    final buttons = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BqButton(
          label: 'Gol',
          icon: Icons.sports_soccer,
          kind: BqButtonKind.accent,
          large: true,
          expand: true,
          onPressed: () {},
        ),
        const SizedBox(height: BqSpace.md),
        Row(
          children: [
            Expanded(
              child: BqButton(
                label: 'Cambio',
                icon: Icons.swap_vert,
                kind: BqButtonKind.primary,
                expand: true,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: BqSpace.md),
            Expanded(
              child: BqButton(
                label: 'Tarjeta',
                icon: Icons.crop_portrait,
                kind: BqButtonKind.tonal,
                expand: true,
                onPressed: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: BqSpace.md),
        Row(
          children: [
            Expanded(
              child: BqButton(
                label: 'Deshacer',
                kind: BqButtonKind.outline,
                expand: true,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: BqSpace.md),
            Expanded(
              child: BqButton(
                label: 'Finalizar',
                kind: BqButtonKind.danger,
                expand: true,
                onPressed: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: BqSpace.md),
        const BqButton(label: 'Desactivado', onPressed: null, expand: true),
      ],
    );
    final players = Column(
      children: [
        BqPlayerCard(
          number: 9,
          name: 'Hugo Martín',
          position: 'DELANTERO',
          minutes: 34,
          targetMinutes: 45,
          minutesLabel: "34'",
          badges: const [BqEvent.goal, BqEvent.yellowCard],
          onField: true,
          selected: true,
          onTap: () {},
        ),
        const SizedBox(height: BqSpace.sm),
        BqPlayerCard(
          number: 4,
          name: 'Álvaro Fernández de la Vega',
          position: 'DEFENSA',
          minutes: 18,
          targetMinutes: 45,
          minutesLabel: "18'",
          badges: const [BqEvent.injury],
          onField: true,
          onTap: () {},
        ),
        const SizedBox(height: BqSpace.sm),
        BqPlayerCard(
          number: 14,
          name: 'Leo Sánchez',
          position: 'CENTROCAMPISTA',
          minutes: 0,
          targetMinutes: 45,
          minutesLabel: "0'",
          badges: const [BqEvent.redCard, BqEvent.substitution],
          onTap: () {},
        ),
      ],
    );
    Widget section(String title, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: BqSpace.sm),
          child: Text(title.toUpperCase(), style: t.label),
        ),
        child,
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(BqSpace.lg),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          section('Marcador', scoreboard),
                          const SizedBox(height: BqSpace.xl),
                          section('Botones', buttons),
                        ],
                      ),
                    ),
                    const SizedBox(width: BqSpace.xl),
                    Expanded(child: section('Jugadores', players)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    section('Marcador', scoreboard),
                    const SizedBox(height: BqSpace.xl),
                    section('Jugadores', players),
                    const SizedBox(height: BqSpace.xl),
                    section('Botones', buttons),
                  ],
                ),
        ),
      ),
    );
  }
}
