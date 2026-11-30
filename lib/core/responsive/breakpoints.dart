import 'package:flutter/widgets.dart';

/// Ancho a partir del cual se muestran campo y banquillo a la vez.
const double kWideBreakpoint = 700;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;
