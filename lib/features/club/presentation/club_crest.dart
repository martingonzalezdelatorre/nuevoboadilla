import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Escudo del club en un recuadro de [size]; sin imagen muestra un escudo
/// genérico. La imagen se ajusta entera (sin recortar) porque los escudos no
/// suelen ser cuadrados ni redondos.
class ClubCrest extends StatelessWidget {
  const ClubCrest({
    super.key,
    required this.bytes,
    this.size = 48,
    this.color,
  });

  final Uint8List? bytes;
  final double size;

  /// Color del escudo genérico (cuando no hay imagen).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final b = bytes;
    return SizedBox(
      width: size,
      height: size,
      child: b == null
          ? Icon(Icons.shield_outlined, size: size * 0.8, color: color)
          : Image.memory(
              b,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              // Un fichero que no sea imagen no debe romper la pantalla.
              errorBuilder: (_, _, _) =>
                  Icon(Icons.shield_outlined, size: size * 0.8, color: color),
            ),
    );
  }
}
