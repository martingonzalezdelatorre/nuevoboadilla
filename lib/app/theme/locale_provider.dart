import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Idiomas de la app, con su nombre en su propia lengua.
const appLanguages = <(Locale, String)>[
  (Locale('es'), 'Español'),
  (Locale('en'), 'English'),
  (Locale('gl'), 'Galego'),
  (Locale('ca'), 'Català'),
  (Locale('eu'), 'Euskara'),
];

/// Idioma de la app. Por defecto español; se cambia en Ajustes.
/// Solo se guarda mientras la app está abierta.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('es');

  void set(Locale locale) => state = locale;
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
