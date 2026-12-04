import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/sync/cloud.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es'); // fechas en español
  await initCloud(); // Supabase, solo si hay --dart-define de configuración
  runApp(const ProviderScope(child: BanquilloApp()));
}
