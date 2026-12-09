import 'package:flutter/material.dart';

import '../../../app/widgets/page_frame.dart';

/// Pantalla de informes, igual en la app y en el panel.
class ReportsLayout extends StatelessWidget {
  const ReportsLayout({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Informes',
    subtitle: 'Consulta y exporta los datos de tu temporada',
    maxWidth: 900,
    children: children,
  );
}

/// Un apartado de informes: título y filas o botones dentro de una tarjeta.
class ReportSection extends StatelessWidget {
  const ReportSection({
    super.key,
    required this.title,
    required this.children,
    this.empty = '',
  });

  final String title;
  final List<Widget> children;

  /// Texto cuando no hay nada que listar.
  final String empty;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            child: SectionHeader(title),
          ),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(empty),
            )
          else
            ...children,
          const SizedBox(height: 6),
        ],
      ),
    ),
  );
}
