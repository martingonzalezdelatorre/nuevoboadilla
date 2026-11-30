import 'dart:typed_data';

/// Equipo (entidad de dominio, independiente de Drift).
class Team {
  const Team({this.id, required this.name, this.category = ''});
  final int? id;
  final String name;
  final String category;
}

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
  });

  final int? id;
  final int teamId;
  final String firstName;
  final String lastName;
  final int defaultNumber;
  final String? position;
  final Uint8List? photo;
  final bool active;

  String get fullName => '$firstName $lastName'.trim();

  Player copyWith({
    String? firstName,
    String? lastName,
    int? defaultNumber,
    String? position,
    Uint8List? photo,
    bool? active,
    bool clearPosition = false,
    bool clearPhoto = false,
  }) =>
      Player(
        id: id,
        teamId: teamId,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        defaultNumber: defaultNumber ?? this.defaultNumber,
        position: clearPosition ? null : (position ?? this.position),
        photo: clearPhoto ? null : (photo ?? this.photo),
        active: active ?? this.active,
      );
}
