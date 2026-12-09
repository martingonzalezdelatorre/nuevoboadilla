/// Línea del campo a la que pertenece una posición de [playerPositions].
enum PositionGroup {
  goalkeeper('Porteros'),
  defender('Defensas'),
  midfielder('Centrocampistas'),
  forward('Delanteros'),

  /// Jugador sin posición asignada.
  none('Sin posición');

  const PositionGroup(this.label);
  final String label;

  static PositionGroup of(String? position) {
    final p = (position ?? '').toLowerCase();
    if (p.isEmpty) return PositionGroup.none;
    if (p.contains('portero')) return PositionGroup.goalkeeper;
    // «Segundo delantero» y «Extremo» son ataque; «Mediapunta» es medio.
    if (p.contains('delantero') || p.contains('extremo')) {
      return PositionGroup.forward;
    }
    // Antes que los defensas: «Mediocentro defensivo» es del centro del campo.
    if (p.contains('centrocamp') ||
        p.contains('medio') ||
        p.contains('media') ||
        p.contains('interior')) {
      return PositionGroup.midfielder;
    }
    if (p.contains('defens') ||
        p.contains('lateral') ||
        p.contains('líbero') ||
        p.contains('carrilero')) {
      return PositionGroup.defender;
    }
    return PositionGroup.none;
  }

  /// Orden de izquierda (0) a derecha (2) dentro de su línea.
  static int sideOf(String? position) {
    final p = (position ?? '').toLowerCase();
    if (p.contains('izquierd')) return 0;
    if (p.contains('derech')) return 2;
    return 1;
  }
}
