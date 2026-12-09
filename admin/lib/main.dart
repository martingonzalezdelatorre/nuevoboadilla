import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/admin_repository.dart';
import 'data/providers.dart';

/// Dirección de la API, que se pasa al compilar/ejecutar:
/// `flutter run -d chrome --dart-define=API_URL=https://...`
const _apiUrl = String.fromEnvironment('API_URL');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  if (_apiUrl.isEmpty) {
    runApp(const MissingConfigApp());
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(
          ApiAdminRepository(_apiUrl, prefs),
        ),
      ],
      child: const AdminApp(),
    ),
  );
}
