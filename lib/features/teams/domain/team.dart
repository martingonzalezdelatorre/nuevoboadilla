import 'dart:convert';
import 'dart:typed_data';

/// Equipo (entidad de dominio, independiente de Drift).
class Team {
  const Team({this.id, required this.name, this.category = ''});
  final int? id;
  final String name;
  final String category;
}

/// Categoría y su tipo de fútbol: 7 u 11.
class TeamCategory {
  const TeamCategory(this.name, this.football);
  final String name;
  final int football;
}

/// Categorías del fútbol base en España, de menor a mayor edad. Sirven hasta
/// que se descarga el catálogo del panel.
const defaultCategories = [
  TeamCategory('Chupetín', 7),
  TeamCategory('Prebenjamín', 7),
  TeamCategory('Benjamín', 7),
  TeamCategory('Alevín', 7),
  TeamCategory('Infantil', 11),
  TeamCategory('Cadete', 11),
  TeamCategory('Juvenil', 11),
];

/// Clave de ajustes donde se guarda el catálogo descargado del panel.
const categoriesSettingKey = 'categories';

String encodeCategories(List<TeamCategory> categories) => jsonEncode([
  for (final c in categories) {'name': c.name, 'football': c.football},
]);

/// El catálogo guardado; el de serie si no hay o no se puede leer.
List<TeamCategory> decodeCategories(String? saved) {
  if (saved == null) return defaultCategories;
  try {
    final list = [
      for (final j in jsonDecode(saved) as List<dynamic>)
        TeamCategory(j['name'] as String, j['football'] as int),
    ];
    return list.isEmpty ? defaultCategories : list;
  } catch (_) {
    return defaultCategories;
  }
}

/// 7 u 11 para la categoría [name]; `null` si no está en el catálogo.
int? footballFor(String name, List<TeamCategory> categories) =>
    categories.where((c) => c.name == name).firstOrNull?.football;

/// Posiciones de fútbol que se pueden asignar, de la portería al ataque.
const playerPositions = [
  'Portero',
  'Defensa',
  'Lateral derecho',
  'Lateral izquierdo',
  'Defensa central',
  'Líbero',
  'Carrilero derecho',
  'Carrilero izquierdo',
  'Centrocampista',
  'Mediocentro defensivo',
  'Mediocentro',
  'Interior derecho',
  'Interior izquierdo',
  'Mediapunta',
  'Delantero',
  'Extremo derecho',
  'Extremo izquierdo',
  'Segundo delantero',
  'Delantero centro',
];

/// Jugador de la plantilla.
class Player {
  const Player({
    this.id,
    required this.teamId,
    required this.firstName,
    this.lastName = '',
    required this.defaultNumber,
    this.position,
    this.photo,
    this.active = true,
    this.birthDate,
    this.playerCode,
  });

  final int? id;
  final int teamId;
  final String firstName;
  final String lastName;
  final int defaultNumber;
  final String? position;
  final Uint8List? photo;
  final bool active;

  /// Fecha de nacimiento (opcional, solo local). De ella sale la edad.
  final DateTime? birthDate;

  /// Código de jugador de la federación (opcional, solo local).
  final String? playerCode;

  String get fullName => '$firstName $lastName'.trim();

  /// Edad cumplida en [today]; `null` si no se conoce la fecha de nacimiento.
  int? ageOn(DateTime today) {
    final b = birthDate;
    if (b == null) return null;
    var age = today.year - b.year;
    if (today.month < b.month ||
        (today.month == b.month && today.day < b.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }

  Player copyWith({
    String? firstName,
    String? lastName,
    int? defaultNumber,
    String? position,
    Uint8List? photo,
    bool? active,
    DateTime? birthDate,
    String? playerCode,
    bool clearPosition = false,
    bool clearPhoto = false,
    bool clearBirthDate = false,
    bool clearPlayerCode = false,
  }) => Player(
    id: id,
    teamId: teamId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    defaultNumber: defaultNumber ?? this.defaultNumber,
    position: clearPosition ? null : (position ?? this.position),
    photo: clearPhoto ? null : (photo ?? this.photo),
    active: active ?? this.active,
    birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    playerCode: clearPlayerCode ? null : (playerCode ?? this.playerCode),
  );
}
