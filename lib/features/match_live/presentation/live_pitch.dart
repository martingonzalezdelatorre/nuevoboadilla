import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_tokens.dart';
import '../../teams/domain/position_group.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import 'live_match_page.dart' show runLive;
import 'providers.dart';

String _name(LivePlayer p) => '${p.number} ${p.player.fullName}';

/// Cambio con dos toques: el primero queda seleccionado; al tocar uno de la
/// otra zona se hace el cambio con el minuto actual (vale en cualquier
/// orden). Avisa con una notificación que permite deshacerlo.
Future<void> selectOrSwap(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
  LivePlayer p,
) async {
  final phase = live.clock.phase;
  if (phase == ClockPhase.notStarted || phase == ClockPhase.finished) return;
  if (p.sentOff) return; // un expulsado no interviene en cambios
  final sel = ref.read(selectionProvider);
  final notifier = ref.read(selectionProvider.notifier);
  if (sel == null) return notifier.select(p.matchPlayerId);
  if (sel == p.matchPlayerId) return notifier.select(null);

  final other = live.playerById(sel);
  if (other == null || other.isOnField(live.clock) == p.isOnField(live.clock)) {
    // Misma zona: cambia la selección.
    return notifier.select(p.matchPlayerId);
  }
  final out = other.isOnField(live.clock) ? other : p;
  final inn = other.isOnField(live.clock) ? p : other;
  notifier.select(null);

  final l = AppLocalizations.of(context);
  final repo = ref.read(liveRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  await runLive(context, () async {
    await repo.substitute(
      matchId,
      out.matchPlayerId,
      inn.matchPlayerId,
      DateTime.now(),
    );
    ok = true;
  });
  if (!ok) return;
  BqHaptics.important();
  if (!context.mounted) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(l.eventSub(_name(out), _name(inn))),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: l.liveUndo,
          onPressed: () => repo
              .undoLastSubstitution(matchId, DateTime.now())
              .catchError((_) {}),
        ),
      ),
    );
}

/// Campo con los jugadores en posición y, debajo, el banquillo. Tocar a uno
/// del campo y a uno del banquillo (o al revés) hace el cambio.
class LiveField extends ConsumerWidget {
  const LiveField({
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
    final t = context.bq;
    final selected = ref.watch(selectionProvider);
    final nowSecond = live.clock.secondAt(now);
    String minutes(LivePlayer p) =>
        "${MinutesCalculator.minutes(p.playedSeconds(nowSecond))}'";

    final canSwap =
        live.clock.phase != ClockPhase.notStarted &&
        live.clock.phase != ClockPhase.finished;
    final sel = selected == null ? null : live.playerById(selected);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BqSpace.md,
        BqSpace.sm,
        BqSpace.md,
        BqSpace.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BqRadius.lgAll,
              child: _Pitch(
                players: [
                  for (final p in live.onField)
                    _PitchPlayer(
                      number: p.number,
                      name: p.player.firstName,
                      position: p.player.position,
                      highlight: p.yellowCount > 0,
                      selected: selected == p.matchPlayerId,
                      caption: minutes(p),
                      onTap: canSwap
                          ? () => selectOrSwap(context, ref, live, matchId, p)
                          : null,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BqSpace.xs),
          AnimatedSwitcher(
            duration: BqMotion.fast,
            child: sel == null
                ? SizedBox(
                    key: const ValueKey('label'),
                    width: double.infinity,
                    height: _hintHeight,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${l.zoneBench} (${live.bench.length})',
                        style: t.label,
                      ),
                    ),
                  )
                : _SelectionHint(
                    key: const ValueKey('hint'),
                    text:
                        '${_name(sel)} · '
                        '${sel.isOnField(live.clock) ? l.pickIn : l.pickOut}',
                    cancelLabel: l.cancel,
                    onCancel: () =>
                        ref.read(selectionProvider.notifier).select(null),
                  ),
          ),
          const SizedBox(height: BqSpace.xs),
          SizedBox(
            height: _benchTileHeight,
            child: live.bench.isEmpty
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l.liveBenchEmpty,
                      style: TextStyle(color: t.textMuted, fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: live.bench.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: BqSpace.sm),
                    itemBuilder: (context, i) {
                      final p = live.bench[i];
                      return _BenchTile(
                        player: p,
                        selected: selected == p.matchPlayerId,
                        onTap: () =>
                            selectOrSwap(context, ref, live, matchId, p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

const double _benchTileHeight = BqTouch.comfy;
const double _hintHeight = 28;
const double _benchTileWidth = 80;

/// Sustituye a la etiqueta del banquillo mientras hay un jugador elegido:
/// quién es y qué falta por elegir. Tocar la fila cancela la selección.
class _SelectionHint extends StatelessWidget {
  const _SelectionHint({
    super.key,
    required this.text,
    required this.cancelLabel,
    required this.onCancel,
  });

  final String text;
  final String cancelLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Semantics(
      button: true,
      label: '$text. $cancelLabel',
      excludeSemantics: true,
      child: Material(
        color: t.brandSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BqRadius.smAll,
          side: BorderSide(color: t.brand, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            BqHaptics.tap();
            onCancel();
          },
          child: SizedBox(
            height: _hintHeight,
            child: Row(
              children: [
                const SizedBox(width: BqSpace.sm),
                Icon(Icons.swap_vert, size: 18, color: t.onBrandSoft),
                const SizedBox(width: BqSpace.sm),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.onBrandSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(Icons.close, size: 18, color: t.onBrandSoft),
                const SizedBox(width: BqSpace.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BenchTile extends StatelessWidget {
  const _BenchTile({
    required this.player,
    required this.selected,
    required this.onTap,
  });

  final LivePlayer player;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final off = player.sentOff;
    return AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: BqMotion.fast,
      curve: BqMotion.curve,
      child: AnimatedContainer(
        duration: BqMotion.fast,
        curve: BqMotion.curve,
        width: _benchTileWidth,
        decoration: BoxDecoration(
          color: selected
              ? t.brandSoft
              : off
              ? t.surfaceRaised
              : t.surface,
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
            onTap: off
                ? null
                : () {
                    BqHaptics.tap();
                    onTap();
                  },
            child: Opacity(
              opacity: off ? 0.55 : 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BqSpace.xs,
                  vertical: 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _BenchNumber(player.number),
                        if (off)
                          const Positioned(
                            right: -8,
                            top: -6,
                            child: BqEventBadge(BqEvent.redCard, size: 16),
                          )
                        else if (player.yellowCount > 0)
                          const Positioned(
                            right: -8,
                            top: -6,
                            child: BqEventBadge(BqEvent.yellowCard, size: 16),
                          ),
                      ],
                    ),
                    const SizedBox(height: BqSpace.xs),
                    Text(
                      player.player.firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: t.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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

/// Jugador del campo con lo necesario para dibujar su chapa.
class _PitchPlayer {
  const _PitchPlayer({
    required this.number,
    required this.name,
    this.position,
    this.highlight = false,
    this.selected = false,
    this.caption,
    this.onTap,
  });

  final int number;
  final String name;
  final String? position;

  /// Tiene tarjeta amarilla.
  final bool highlight;
  final bool selected;

  /// Minutos jugados.
  final String? caption;
  final VoidCallback? onTap;
}

/// Altura de cada línea (0 arriba, 1 abajo): portero abajo, delanteros arriba.
const _rows = {
  PositionGroup.goalkeeper: 0.89,
  PositionGroup.defender: 0.68,
  PositionGroup.midfielder: 0.45,
  PositionGroup.none: 0.45,
  PositionGroup.forward: 0.18,
};

/// Reparte a los jugadores por línea y, dentro de ella, de izquierda a
/// derecha; devuelve cada uno con su posición (x, y) entre 0 y 1.
List<(_PitchPlayer, Offset)> _layout(List<_PitchPlayer> players) {
  final out = <(_PitchPlayer, Offset)>[];
  for (final group in [
    PositionGroup.goalkeeper,
    PositionGroup.defender,
    PositionGroup.midfielder,
    PositionGroup.forward,
  ]) {
    // «Sin posición» comparte línea con los centrocampistas.
    final row =
        players.where((p) {
          final g = PositionGroup.of(p.position);
          return g == group ||
              (group == PositionGroup.midfielder && g == PositionGroup.none);
        }).toList()..sort((a, b) {
          final s = PositionGroup.sideOf(
            a.position,
          ).compareTo(PositionGroup.sideOf(b.position));
          return s != 0 ? s : a.number.compareTo(b.number);
        });
    for (var i = 0; i < row.length; i++) {
      out.add((row[i], Offset((i + 1) / (row.length + 1), _rows[group]!)));
    }
  }
  return out;
}

/// Campo dibujado con los tokens y jugadores como chapas con dorsal.
class _Pitch extends StatelessWidget {
  const _Pitch({required this.players});

  final List<_PitchPlayer> players;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final placed = _layout(players);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        // Jugadores más seguidos por línea: define el ancho de cada chapa.
        final perRow = <double, int>{};
        for (final (_, at) in placed) {
          perRow.update(at.dy, (v) => v + 1, ifAbsent: () => 1);
        }
        final most = perRow.values.fold<int>(1, (a, b) => a > b ? a : b);
        final cell = (w / (most + 0.4)).clamp(48.0, 76.0);
        final roomy = h >= 340;
        final chapa = roomy
            ? 46.0
            : h >= 250
            ? 36.0
            : 32.0;
        final block = chapa + BqSpace.xs + (roomy ? 30 : 15);

        // Reparte las líneas a lo alto entre el primer y el último centro.
        final ys = perRow.keys.toList()..sort();
        final minY = ys.isEmpty ? 0.0 : ys.first;
        final maxY = ys.isEmpty ? 1.0 : ys.last;
        const pad = BqSpace.xs;
        double centerFor(double dy) {
          final from = pad + block / 2;
          final to = h - pad - block / 2;
          if (maxY == minY) return (from + to) / 2;
          return from + (dy - minY) / (maxY - minY) * (to - from);
        }

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PitchPainter(color: t.pitch, line: t.pitchLine),
              ),
            ),
            for (final (p, at) in placed)
              AnimatedPositioned(
                key: ValueKey('${p.number}-${p.name}'),
                duration: BqMotion.base,
                curve: BqMotion.curve,
                left: at.dx * w - cell / 2,
                top: centerFor(at.dy) - block / 2,
                child: SizedBox(
                  width: cell,
                  height: block,
                  child: _Chapa(player: p, size: chapa, showMinutes: roomy),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Chapa extends StatelessWidget {
  const _Chapa({
    required this.player,
    required this.size,
    required this.showMinutes,
  });

  final _PitchPlayer player;
  final double size;
  final bool showMinutes;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final sel = player.selected;
    return Semantics(
      label: '${player.number} ${player.name}',
      button: player.onTap != null,
      child: InkResponse(
        onTap: player.onTap == null
            ? null
            : () {
                BqHaptics.tap();
                player.onTap!();
              },
        radius: size,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: sel ? 1.14 : 1,
              duration: BqMotion.fast,
              curve: BqMotion.curve,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: BqMotion.fast,
                    curve: BqMotion.curve,
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.onInk,
                      border: Border.all(
                        color: sel ? t.inkAccent : t.ink,
                        width: sel ? 4 : 2,
                      ),
                      boxShadow: sel
                          ? [BoxShadow(color: t.inkAccent, blurRadius: 10)]
                          : null,
                    ),
                    child: Text(
                      '${player.number}',
                      style: t.number.copyWith(
                        color: t.ink,
                        fontSize: size * 0.44,
                      ),
                    ),
                  ),
                  if (player.highlight)
                    const Positioned(
                      right: -6,
                      top: -4,
                      child: BqEventBadge(BqEvent.yellowCard, size: 16),
                    ),
                ],
              ),
            ),
            const SizedBox(height: BqSpace.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: BqSpace.xs),
              decoration: BoxDecoration(
                color: t.ink.withAlpha(190),
                borderRadius: BorderRadius.circular(BqSpace.xs),
              ),
              child: Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: t.onInk,
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (showMinutes && player.caption != null)
              Text(
                player.caption!,
                maxLines: 1,
                style: TextStyle(
                  color: t.onInk,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(blurRadius: 3, color: t.ink)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  _PitchPainter({required this.color, required this.line});

  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    // Franjas de césped muy suaves.
    const stripes = 8;
    for (var i = 0; i < stripes; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(0, h / stripes * i, w, h / stripes),
        Paint()..color = const Color(0x0DFFFFFF),
      );
    }
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final m = w * 0.04;
    canvas.drawRect(Rect.fromLTRB(m, m, w - m, h - m), stroke);
    canvas.drawLine(Offset(m, h / 2), Offset(w - m, h / 2), stroke);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.13, stroke);
    final areaW = w * 0.5, areaH = h * 0.14;
    canvas.drawRect(Rect.fromLTWH((w - areaW) / 2, m, areaW, areaH), stroke);
    canvas.drawRect(
      Rect.fromLTWH((w - areaW) / 2, h - m - areaH, areaW, areaH),
      stroke,
    );
    final smallW = w * 0.24, smallH = h * 0.06;
    canvas.drawRect(Rect.fromLTWH((w - smallW) / 2, m, smallW, smallH), stroke);
    canvas.drawRect(
      Rect.fromLTWH((w - smallW) / 2, h - m - smallH, smallW, smallH),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_PitchPainter old) =>
      old.color != color || old.line != line;
}

/// Dorsal del banquillo: contorno bajo y ancho, para que quepan dos cifras
/// en las fichas de 56 dp.
class _BenchNumber extends StatelessWidget {
  const _BenchNumber(this.number);
  final int number;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      width: 36,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BqRadius.sm),
        border: Border.all(color: t.outline, width: 1.5),
      ),
      child: Text('$number', style: t.number.copyWith(fontSize: 15)),
    );
  }
}
