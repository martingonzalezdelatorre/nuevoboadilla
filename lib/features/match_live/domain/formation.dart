import 'live_match.dart';

/// Táctica: jugadores por línea de la defensa al ataque ("4-4-2" = 4
/// defensas, 4 medios y 2 delanteros), más el portero.
class Formation {
  const Formation(this.lines);
  final List<int> lines;

  /// Jugadores de campo + portero.
  int get players => 1 + lines.fold(0, (a, b) => a + b);

  /// "4-4-2".
  String get name => lines.join('-');

  /// Línea de cada posición: 0 = portero, 1 = primera línea (defensa)...
  /// Las posiciones van ordenadas de portería a ataque y de izquierda a
  /// derecha dentro de cada línea.
  List<int> get slotLines => [
    0,
    for (var l = 0; l < lines.length; l++)
      for (var i = 0; i < lines[l]; i++) l + 1,
  ];

  /// Número de líneas contando la del portero.
  int get rowCount => lines.length + 1;

  /// Posición (x, y) de cada jugador en el campo, ambas de 0 a 1 y como
  /// centro de su "casilla": cada línea reparte el ancho a partes iguales y
  /// cada fila ocupa una franja, así que nadie se pisa. `y` va de la
  /// portería propia (cerca de 0) al ataque (cerca de 1) y `x` de izquierda
  /// a derecha.
  List<(double, double)> get coordinates {
    final out = <(double, double)>[(0.5, 0.5 / rowCount)];
    for (var l = 0; l < lines.length; l++) {
      final n = lines[l];
      for (var i = 0; i < n; i++) {
        out.add(((i + 0.5) / n, (l + 1.5) / rowCount));
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) => other is Formation && other.name == name;

  @override
  int get hashCode => name.hashCode;

  /// "4-4-2" → Formation. Null si no es válida o no suma [players].
  static Formation? parse(String? s, {int? players}) {
    if (s == null || s.trim().isEmpty) return null;
    final parts = s.split('-').map((e) => int.tryParse(e.trim())).toList();
    if (parts.isEmpty || parts.any((e) => e == null || e < 1)) return null;
    final f = Formation(parts.cast<int>());
    if (players != null && f.players != players) return null;
    return f;
  }

  static const _catalog = <int, List<String>>{
    11: [
      '4-4-2',
      '4-3-3',
      '4-2-3-1',
      '4-5-1',
      '4-1-4-1',
      '3-5-2',
      '3-4-3',
      '5-3-2',
      '5-4-1',
    ],
    9: ['3-3-2', '3-2-3', '2-4-2', '4-3-1'],
    8: ['3-3-1', '3-2-2', '2-3-2', '2-4-1', '4-2-1'],
    7: ['2-3-1', '3-2-1', '2-2-2', '3-1-2', '1-3-2'],
    6: ['2-2-1', '2-1-2', '1-3-1', '3-1-1'],
    5: ['2-2', '1-2-1', '2-1-1', '1-1-2'],
  };

  /// Tácticas disponibles para [players] jugadores en el campo.
  static List<Formation> forPlayers(int players) {
    final names = _catalog[players];
    if (names != null) return [for (final n in names) Formation.parse(n)!];
    return [defaultFor(players)];
  }

  /// Táctica por defecto para [players] jugadores en el campo.
  static Formation defaultFor(int players) {
    final names = _catalog[players];
    if (names != null) return Formation.parse(names.first)!;
    // Reparto equilibrado en tres líneas (o menos con muy pocos jugadores).
    final outfield = (players - 1).clamp(1, 20);
    if (outfield < 3) return Formation([outfield]);
    final base = outfield ~/ 3;
    final extra = outfield % 3;
    return Formation([
      base + (extra > 0 ? 1 : 0),
      base + (extra > 1 ? 1 : 0),
      base,
    ]);
  }

  /// Táctica elegida o, si no hay (o no encaja), la de por defecto.
  static Formation resolve(String? name, int players) =>
      parse(name, players: players) ?? defaultFor(players);
}

/// Preferencia de línea según la posición habitual del jugador:
/// 0 = portero, 1 = defensa, 2 = medio, 3 = delantero, null = sin dato.
int? preferredLine(String? position) {
  if (position == null) return null;
  final p = position.toLowerCase();
  if (p.contains('portero')) return 0;
  if (p.contains('delantero') || p.contains('extremo')) return 3;
  if (p.contains('mediapunta') ||
      p.contains('centrocampista') ||
      p.contains('medio') ||
      p.contains('interior') ||
      p.contains('carrilero')) {
    return 2;
  }
  if (p.contains('defensa') || p.contains('lateral') || p.contains('líbero')) {
    return 1;
  }
  return null;
}

/// Reparte [players] en las posiciones de [formation]. Devuelve una lista con
/// una entrada por posición (null = hueco, p. ej. tras una expulsión).
///
/// Respeta las posiciones ya fijadas ([LivePlayer.slot]); al resto los coloca
/// en la línea que corresponde a su posición habitual y, si no hay sitio o no
/// se sabe, en los huecos que queden por orden de dorsal.
List<LivePlayer?> arrangeLineup(Formation formation, List<LivePlayer> field) {
  final n = formation.players;
  final out = List<LivePlayer?>.filled(n, null);
  final pending = <LivePlayer>[];
  for (final p in field) {
    final s = p.slot;
    if (s != null && s >= 0 && s < n && out[s] == null) {
      out[s] = p;
    } else {
      pending.add(p);
    }
  }
  pending.sort((a, b) => a.number.compareTo(b.number));
  final lines = formation.slotLines;

  // Primero, cada uno a un hueco libre de su línea: defensa = primera línea
  // de la táctica, ataque = la última, medio = la central.
  int lineFor(int pref) => pref == 0
      ? 0
      : switch (pref) {
          1 => 1,
          3 => formation.rowCount - 1,
          _ => (formation.rowCount / 2).ceil().clamp(1, formation.rowCount - 1),
        };
  final left = <LivePlayer>[];
  for (final p in pending) {
    final pref = preferredLine(p.player.position);
    var placed = false;
    if (pref != null) {
      final line = lineFor(pref);
      for (var i = 0; i < n; i++) {
        if (out[i] == null && lines[i] == line) {
          out[i] = p;
          placed = true;
          break;
        }
      }
    }
    if (!placed) left.add(p);
  }
  // El resto, a los huecos libres que queden (portero solo si no hay otra
  // cosa: el hueco 0 se reserva a un portero mientras se pueda).
  for (final p in left) {
    var i = out.indexWhere((e) => e == null);
    if (i == -1) break;
    // Evita poner de portero a quien no lo es si queda otro hueco.
    if (i == 0 && preferredLine(p.player.position) != 0) {
      final other = out.indexWhere((e) => e == null, 1);
      if (other != -1) i = other;
    }
    out[i] = p;
  }
  return out;
}
