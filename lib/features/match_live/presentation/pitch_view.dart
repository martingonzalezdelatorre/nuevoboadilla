import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../teams/domain/team.dart' show Player;
import '../domain/formation.dart';
import '../domain/live_match.dart';
import 'live_match_page.dart' show runLive;
import 'providers.dart';

/// Toque sobre un jugador (del campo o del banquillo).
///
/// El primero queda seleccionado y al tocar otro:
/// - uno del campo y otro del banquillo → con el partido en marcha el cambio
///   queda PREPARADO (se aplica con «Realizar cambios», con el minuto de ese
///   momento); antes de empezar, titular ↔ suplente al instante;
/// - dos del campo → intercambian sus posiciones;
/// - dos del banquillo → cambia la selección.
///
/// Tocar sin selección a un jugador de un cambio preparado lo anula.
Future<void> tapLivePlayer(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
  LivePlayer p,
) async {
  final phase = live.clock.phase;
  if (phase == ClockPhase.finished || p.sentOff) return;
  final notifier = ref.read(selectionProvider.notifier);
  final pending = ref.read(pendingSubsProvider.notifier);
  final sel = ref.read(selectionProvider);
  if (sel == null) {
    final staged = ref
        .read(pendingSubsProvider)
        .any((s) => s.out == p.matchPlayerId || s.inn == p.matchPlayerId);
    if (staged) return pending.removeFor(p.matchPlayerId);
    return notifier.select(p.matchPlayerId);
  }
  if (sel == p.matchPlayerId) return notifier.select(null);

  final other = live.playerById(sel);
  if (other == null || other.sentOff) return notifier.select(p.matchPlayerId);
  final pOn = live.onPitch(p);
  final oOn = live.onPitch(other);
  if (!pOn && !oOn) return notifier.select(p.matchPlayerId);

  notifier.select(null);
  final repo = ref.read(liveRepositoryProvider);
  if (pOn && oOn || phase == ClockPhase.notStarted) {
    await runLive(
      context,
      () => repo.swapLineup(matchId, other.matchPlayerId, p.matchPlayerId),
    );
    return;
  }
  final out = oOn ? other : p;
  final inn = oOn ? p : other;
  pending.add(out.matchPlayerId, inn.matchPlayerId);
}

/// Cambios preparados que siguen siendo válidos (el que sale sigue en el
/// campo y el que entra sigue en el banquillo).
List<PendingSub> validPendingSubs(LiveMatch live, List<PendingSub> pending) => [
  for (final s in pending)
    if (live.playerById(s.out) case final o?)
      if (live.playerById(s.inn) case final i?)
        if (live.onPitch(o) && !live.onPitch(i) && !i.sentOff) s,
];

/// Selector de táctica (hoja inferior).
Future<void> showFormationSheet(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final options = Formation.forPlayers(live.info.config.playersOnField);
  final chosen = await showModalBottomSheet<Formation>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.formationTitle, style: Theme.of(c).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in options)
                  ChoiceChip(
                    label: Text(
                      f.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: f == live.formation,
                    onSelected: (_) => Navigator.pop(c, f),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (chosen == null || chosen == live.formation || !context.mounted) return;
  await runLive(
    context,
    () => ref.read(liveRepositoryProvider).setFormation(matchId, chosen.name),
  );
}

/// Etiqueta corta de un jugador: "Pablo G.".
String _shortName(Player p) {
  final last = p.lastName.trim();
  return last.isEmpty ? p.firstName : '${p.firstName} ${last[0]}.';
}

// Colores de las "camisetas": azul pizarra para los de campo y dorado para el
// portero (la paleta de la app).
const _jerseyBlue = [Color(0xFF5578A8), Color(0xFF2F4B70)];
const _jerseyGold = [Color(0xFFE3B36B), Color(0xFFB9823A)];
const _jerseyOff = [Color(0xFF9A9A9A), Color(0xFF6E6E6E)];

LinearGradient _jersey(List<Color> c) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: c,
);

// ---------------------------------------------------------------------------
// CAMPO
// ---------------------------------------------------------------------------

/// Campo con los jugadores colocados según la táctica, con una barra encima
/// (táctica y ayuda del cambio en curso).
class LivePitch extends ConsumerWidget {
  const LivePitch({
    super.key,
    required this.live,
    required this.now,
    required this.matchId,
  });
  final LiveMatch live;
  final DateTime now;
  final int matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final formation = live.formation;
    final lineup = live.lineup;
    final coords = formation.coordinates;
    final selectedId = ref.watch(selectionProvider);
    final selected = live.playerById(selectedId);
    final selectedOnPitch = selected != null && live.onPitch(selected);
    final nowSecond = live.clock.secondAt(now);
    final started = live.clock.phase != ClockPhase.notStarted;
    final finished = live.clock.phase == ClockPhase.finished;
    final pending = validPendingSubs(live, ref.watch(pendingSubsProvider));
    final stagedOut = {for (final s in pending) s.out};

    // Con cambios preparados (y nadie elegido) la barra se convierte en
    // «Cancelar» + «Realizar cambios»: ocupa el mismo sitio, así el campo no
    // se redimensiona.
    final applyMode = pending.isNotEmpty && selected == null;
    final applyRow = Row(
      key: const ValueKey('apply'),
      children: [
        IconButton(
          tooltip: l.cancel,
          onPressed: () => ref.read(pendingSubsProvider.notifier).clear(),
          icon: const Icon(Icons.close),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: FilledButton.icon(
            icon: const Icon(Icons.swap_horiz),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l.applySubs(pending.length)),
            ),
            onPressed: () async {
              final pairs = [for (final s in pending) (s.out, s.inn)];
              // Todos con el minuto de este instante.
              final ok = await runLive(
                context,
                () => ref
                    .read(liveRepositoryProvider)
                    .substituteMany(matchId, pairs, DateTime.now()),
              );
              if (ok) ref.read(pendingSubsProvider.notifier).clear();
            },
          ),
        ),
      ],
    );

    final toolbar = Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
      child: SizedBox(
        height: 44,
        child: applyMode
            ? applyRow
            : Row(
                children: [
                  ActionChip(
                    avatar: Icon(
                      Icons.grid_view_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    label: Text(
                      '${l.formationTitle} ${formation.name}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    side: BorderSide(color: scheme.outlineVariant),
                    backgroundColor: scheme.surface,
                    onPressed: finished
                        ? null
                        : () => showFormationSheet(context, ref, live, matchId),
                  ),
                  const SizedBox(width: 8),
                  // Qué hacer ahora: recuerda a quién se ha elegido y pide al otro.
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: selected == null
                          ? const SizedBox.shrink(key: ValueKey('none'))
                          : Align(
                              key: ValueKey(selected.matchPlayerId),
                              alignment: Alignment.centerRight,
                              child: Material(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => ref
                                      .read(selectionProvider.notifier)
                                      .select(null),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      7,
                                      8,
                                      7,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '${selected.number} ${_shortName(selected.player)}'
                                            ' · ${selectedOnPitch ? l.swapHintField : l.swapHintBench}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: scheme.onPrimary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.close,
                                          size: 16,
                                          color: scheme.onPrimary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );

    Widget pitchBox(bool horizontal) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final perLine = formation.lines.fold<int>(1, math.max);
            final rows = formation.rowCount;

            // Tamaño de cada jugador: que no se pisen en su línea ni entre
            // líneas.
            final wCap = horizontal ? w / rows : w / perLine;
            final hCap = horizontal ? h / perLine : h / rows;
            final itemW = math.min(92.0, wCap);
            // Con muy poca altura se quitan los nombres (el cambio sigue
            // viéndose en la barra de arriba) y las fichas se reducen.
            final showName = hCap - 21 >= 26;
            final d = showName
                ? math.max(
                    28.0,
                    math.min(56.0, math.min(itemW * 0.74, hCap - 24)),
                  )
                : math.max(
                    22.0,
                    math.min(40.0, math.min(itemW * 0.74, hCap - 4)),
                  );
            final itemH = showName ? d + 24 : d + 4;

            Offset centerOf(int i) {
              final (x, y) = coords[i];
              return horizontal
                  ? Offset(y * w, x * h)
                  : Offset(x * w, (1 - y) * h);
            }

            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _PitchPainter(horizontal)),
                ),
                for (var i = 0; i < lineup.length; i++)
                  // AnimatedPositioned: los intercambios y los cambios de
                  // táctica se ven como un deslizamiento suave.
                  AnimatedPositioned(
                    key: ValueKey(lineup[i]?.matchPlayerId ?? 'empty$i'),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    left: centerOf(i).dx - itemW / 2,
                    top: centerOf(i).dy - itemH / 2,
                    child: SizedBox(
                      width: itemW,
                      height: itemH,
                      child: lineup[i] == null
                          ? Center(
                              child: Container(
                                width: d,
                                height: d,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white38,
                                    width: 2,
                                  ),
                                ),
                              ),
                            )
                          : _PitchPlayer(
                              player: lineup[i]!,
                              keeper: i == 0,
                              showName: showName,
                              diameter: d,
                              minutes: started
                                  ? MinutesCalculator.minutes(
                                      lineup[i]!.playedSeconds(nowSecond),
                                    )
                                  : null,
                              selected: selectedId == lineup[i]!.matchPlayerId,
                              // Con alguien del banquillo elegido, los del
                              // campo son los posibles relevos.
                              target: selected != null && !selectedOnPitch,
                              stagedOut: stagedOut.contains(
                                lineup[i]!.matchPlayerId,
                              ),
                              onTap: () => tapLivePlayer(
                                context,
                                ref,
                                live,
                                matchId,
                                lineup[i]!,
                              ),
                            ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );

    // El campo conserva siempre unas proporciones de campo de fútbol: si el
    // hueco es más ancho o más alto de lo razonable, se centra en vez de
    // estirarse.
    final pitch = LayoutBuilder(
      builder: (context, box) {
        final horizontal =
            MediaQuery.orientationOf(context) == Orientation.landscape &&
            box.maxWidth > box.maxHeight * 1.1;
        // Ancho / alto permitidos (el campo vertical es más alto que ancho).
        final (minAspect, maxAspect) = horizontal ? (1.2, 1.7) : (0.65, 1.25);
        var w = box.maxWidth;
        var h = box.maxHeight;
        if (w / h > maxAspect) w = h * maxAspect;
        if (w / h < minAspect) h = w / minAspect;
        return Center(
          child: SizedBox(width: w, height: h, child: pitchBox(horizontal)),
        );
      },
    );

    return Column(
      children: [
        toolbar,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: pitch,
          ),
        ),
      ],
    );
  }
}

class _PitchPlayer extends StatelessWidget {
  const _PitchPlayer({
    required this.player,
    required this.keeper,
    required this.showName,
    required this.diameter,
    required this.minutes,
    required this.selected,
    required this.target,
    required this.stagedOut,
    required this.onTap,
  });
  final LivePlayer player;
  final bool keeper;

  /// Sale en el cambio preparado.
  final bool stagedOut;
  final bool showName;
  final double diameter;
  final int? minutes;
  final bool selected;

  /// Es un posible relevo del jugador elegido.
  final bool target;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = keeper ? _jerseyGold : _jerseyBlue;
    final numberColor = keeper ? const Color(0xFF3B2610) : Colors.white;
    const glow = Color(0xFFFFE08A);
    final ring = selected
        ? glow
        : (stagedOut
              ? _stagedOutColor
              : (target ? Colors.white : Colors.white.withValues(alpha: 0.85)));

    // Aparece con un pequeño "pop" cuando entra un jugador nuevo.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      builder: (context, pop, child) =>
          Transform.scale(scale: pop, child: child),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.14 : 1,
          duration: const Duration(milliseconds: 160),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: diameter,
                      height: diameter,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _jersey(colors),
                        border: Border.all(
                          color: ring,
                          width: selected ? 3.5 : (target ? 3 : 2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: selected
                                ? glow.withValues(alpha: 0.8)
                                : (target
                                      ? Colors.white.withValues(alpha: 0.55)
                                      : Colors.black.withValues(alpha: 0.35)),
                            blurRadius: selected || target ? 12 : 5,
                            offset: selected || target
                                ? Offset.zero
                                : const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Text(
                            '${player.number}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                              color: numberColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (player.yellowCount > 0)
                      const Positioned(
                        top: -3,
                        right: -3,
                        child: _CardIcon(Colors.amber),
                      ),
                    if (stagedOut)
                      const Positioned(
                        top: -5,
                        left: -5,
                        child: _SwapBadge(
                          color: _stagedOutColor,
                          icon: Icons.arrow_downward,
                        ),
                      )
                    else if (target)
                      Positioned(
                        top: -5,
                        left: -5,
                        child: _SwapBadge(color: scheme.tertiary),
                      ),
                    if (minutes != null)
                      Positioned(
                        bottom: -4,
                        right: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 3),
                            ],
                          ),
                          child: Text(
                            "$minutes'",
                            style: const TextStyle(
                              color: Color(0xFF2F4B70),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (showName) ...[
                  const SizedBox(height: 3),
                  // Nombre en una pastilla translúcida: se lee sobre el césped.
                  Container(
                    constraints: BoxConstraints(maxWidth: diameter + 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? glow
                          : Colors.black.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _shortName(player.player),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFF3B2610)
                            : Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _stagedInColor = Color(0xFF2E9E5B);
const _stagedOutColor = Color(0xFFD9534F);

class _SwapBadge extends StatelessWidget {
  const _SwapBadge({required this.color, this.icon = Icons.swap_vert});
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Icon(icon, size: 12, color: Colors.white),
  );
}

class _CardIcon extends StatelessWidget {
  const _CardIcon(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 14,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
      border: Border.all(color: Colors.black26, width: 0.5),
    ),
  );
}

/// Dibuja el césped y las líneas con la paleta de la app. Siempre se dibuja
/// "en vertical" (nuestra portería abajo) y, si el campo es apaisado, se gira
/// 90° (portería a la izquierda).
class _PitchPainter extends CustomPainter {
  _PitchPainter(this.horizontal);
  final bool horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    final lw = horizontal ? size.height : size.width;
    final lh = horizontal ? size.width : size.height;
    canvas.save();
    if (horizontal) {
      canvas.translate(size.width, 0);
      canvas.rotate(math.pi / 2);
    }

    // Césped: degradado suave y franjas de siega muy discretas.
    final full = Rect.fromLTWH(0, 0, lw, lh);
    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6BA588), Color(0xFF4F8A6E)],
        ).createShader(full),
    );
    const stripes = 12;
    final band = Paint()..color = Colors.white.withValues(alpha: 0.05);
    for (var i = 0; i < stripes; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(0, lh / stripes * i, lw, lh / stripes),
        band,
      );
    }

    // Líneas.
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = line.color;
    const m = 12.0;
    final box = Rect.fromLTRB(m, m, lw - m, lh - m);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(6)),
      line,
    );
    canvas.drawLine(Offset(m, lh / 2), Offset(lw - m, lh / 2), line);
    final r = math.min(lw, lh) * 0.14;
    canvas.drawCircle(Offset(lw / 2, lh / 2), r, line);
    canvas.drawCircle(Offset(lw / 2, lh / 2), 3, dot);

    // Áreas grande y pequeña, punto de penalti y arco en ambas porterías.
    final bigW = box.width * 0.62;
    final bigH = box.height * 0.15;
    final smallW = box.width * 0.30;
    final smallH = box.height * 0.055;
    final spotD = box.height * 0.105;
    for (final top in [true, false]) {
      final y0 = top ? box.top : box.bottom;
      final dir = top ? 1.0 : -1.0;
      canvas.drawRect(
        Rect.fromPoints(
          Offset((lw - bigW) / 2, y0),
          Offset((lw + bigW) / 2, y0 + dir * bigH),
        ),
        line,
      );
      canvas.drawRect(
        Rect.fromPoints(
          Offset((lw - smallW) / 2, y0),
          Offset((lw + smallW) / 2, y0 + dir * smallH),
        ),
        line,
      );
      canvas.drawCircle(Offset(lw / 2, y0 + dir * spotD), 2.5, dot);
    }

    // Viñeta: oscurece un poco los bordes para dar profundidad.
    canvas.drawRect(
      full,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.16)],
          stops: const [0.6, 1],
        ).createShader(full),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PitchPainter old) => old.horizontal != horizontal;
}

// ---------------------------------------------------------------------------
// BANQUILLO
// ---------------------------------------------------------------------------

/// Banquillo: los suplentes, fuera del campo.
class LiveBench extends ConsumerWidget {
  const LiveBench({
    super.key,
    required this.live,
    required this.now,
    required this.matchId,
    this.direction = Axis.horizontal,
  });
  final LiveMatch live;
  final DateTime now;
  final int matchId;

  /// Horizontal: tira que se desliza (móvil en vertical). Vertical: columna
  /// o rejilla con scroll (tabletas y móvil en horizontal).
  final Axis direction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final players = live.benchPlayers;
    final selectedId = ref.watch(selectionProvider);
    final selected = live.playerById(selectedId);
    final nowSecond = live.clock.secondAt(now);
    final started = live.clock.phase != ClockPhase.notStarted;
    final stagedIn = {
      for (final s in validPendingSubs(live, ref.watch(pendingSubsProvider)))
        s.inn,
    };

    Widget tile(LivePlayer p) => _BenchTile(
      staged: stagedIn.contains(p.matchPlayerId),
      player: p,
      minutes: started
          ? MinutesCalculator.minutes(p.playedSeconds(nowSecond))
          : null,
      selected: selectedId == p.matchPlayerId,
      // Con alguien del campo elegido, los suplentes disponibles son los
      // posibles relevos.
      target: selected != null && live.onPitch(selected) && !p.sentOff,
      onTap: () => tapLivePlayer(context, ref, live, matchId, p),
    );

    final title = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: [
          Icon(Icons.event_seat_rounded, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l.pitchBench,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${players.length}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );

    final body = direction == Axis.horizontal
        ? SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [for (final p in players) tile(p)],
            ),
          )
        : Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 2,
                runSpacing: 2,
                children: [for (final p in players) tile(p)],
              ),
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: direction == Axis.horizontal
            ? MainAxisSize.min
            : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, body],
      ),
    );
  }
}

class _BenchTile extends StatelessWidget {
  const _BenchTile({
    required this.player,
    required this.minutes,
    required this.selected,
    required this.target,
    required this.staged,
    required this.onTap,
  });
  final LivePlayer player;
  final int? minutes;
  final bool selected;
  final bool target;

  /// Entra en el cambio preparado.
  final bool staged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final off = player.sentOff;
    final border = selected
        ? scheme.primary
        : (staged
              ? _stagedInColor
              : (target ? scheme.tertiary : scheme.outlineVariant));

    return Padding(
      padding: const EdgeInsets.all(3),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 78,
        height: 88,
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer
              : (staged
                    ? _stagedInColor.withValues(alpha: 0.12)
                    : (off ? scheme.surfaceContainerLowest : scheme.surface)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: border,
            width: selected ? 2.5 : (staged ? 2.5 : (target ? 1.8 : 1)),
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.35)
                  : Colors.black.withValues(alpha: 0.06),
              blurRadius: selected ? 10 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Stack(
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: _jersey(off ? _jerseyOff : _jerseyBlue),
                            ),
                            child: Text(
                              '${player.number}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _shortName(player.player),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            off
                                ? l.sentOffLabel
                                : (minutes == null
                                      ? ''
                                      : l.minutesShort(minutes!)),
                            style: TextStyle(
                              fontSize: 11,
                              color: off
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (staged)
                  const Positioned(
                    top: 3,
                    left: 3,
                    child: _SwapBadge(
                      color: _stagedInColor,
                      icon: Icons.arrow_upward,
                    ),
                  )
                else if (target)
                  Positioned(
                    top: 3,
                    left: 3,
                    child: _SwapBadge(color: scheme.tertiary),
                  ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Row(
                    children: [
                      if (player.yellowCount > 0) const _CardIcon(Colors.amber),
                      if (player.sentOff) const _CardIcon(Colors.red),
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
