import 'package:flutter/widgets.dart';

/// Ancho a partir del cual se muestran campo y banquillo a la vez.
const double kWideBreakpoint = 700;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Menú lateral en tablet y escritorio. Un móvil en horizontal es ancho pero
/// bajo: conserva el menú inferior.
bool useSideMenu(Size size) =>
    size.width >= kWideBreakpoint && size.height >= 550;

/// A partir de este ancho el menú lateral muestra los textos al lado.
const double kExtendedMenuWidth = 1100;
