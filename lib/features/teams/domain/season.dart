/// Temporada de fútbol base a la que pertenece una fecha: empieza en julio.
/// Por ejemplo, el 12 de octubre de 2025 es la «2025/26».
String seasonLabel(DateTime date) {
  final start = date.month >= 7 ? date.year : date.year - 1;
  return '$start/${((start + 1) % 100).toString().padLeft(2, '0')}';
}
