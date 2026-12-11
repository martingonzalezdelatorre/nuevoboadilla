import 'team.dart';

/// Clave de identidad de un jugador: nombre y apellidos sin mayúsculas,
/// tildes ni espacios sobrantes. Dos jugadores con la misma clave son la misma
/// persona a efectos de alta.
String playerNameKey(String firstName, String lastName) {
  var s = '$firstName $lastName'.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  s = s.trim();
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñ';
  const to = 'aaaaaeeeeiiiiooooouuuun';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString();
}

/// Jugador que ya está dado de alta en otro equipo.
class PlayerConflict {
  const PlayerConflict({required this.player, required this.teamName});
  final Player player;
  final String teamName;
}

/// Se intentó dar de alta (o renombrar) a un jugador que ya existe en otro
/// equipo.
class PlayerExistsException implements Exception {
  const PlayerExistsException(this.playerName, this.teamName);
  final String playerName;
  final String teamName;

  @override
  String toString() =>
      '$playerName ya está dado de alta en el equipo $teamName';
}

/// Busca en [others] (jugadores de otros equipos, con el nombre de su equipo)
/// el primero que coincide con [firstName] y [lastName]. Lógica pura,
/// reutilizable por cualquier repositorio.
PlayerConflict? firstPlayerConflict(
  Iterable<PlayerConflict> others,
  String firstName,
  String lastName,
) {
  final key = playerNameKey(firstName, lastName);
  if (key.isEmpty) return null;
  for (final c in others) {
    if (playerNameKey(c.player.firstName, c.player.lastName) == key) return c;
  }
  return null;
}
