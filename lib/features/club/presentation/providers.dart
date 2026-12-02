import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../teams/presentation/providers.dart';
import '../data/drift_club_repository.dart';
import '../domain/club_repository.dart';

final clubRepositoryProvider = Provider<ClubRepository>(
  (ref) => DriftClubRepository(ref.watch(databaseProvider)),
);

/// Nombre oficial del club (`null` si aún no se ha introducido). Base para
/// los filtros por club.
final clubNameProvider = StreamProvider<String?>(
  (ref) => ref.watch(clubRepositoryProvider).watchClubName(),
);

/// Escudo del club (`null` si no tiene).
final clubCrestProvider = StreamProvider<Uint8List?>(
  (ref) => ref.watch(clubRepositoryProvider).watchClubCrest(),
);

/// Elige la imagen del escudo en la galería, reducida a ~256 px. Es un
/// proveedor para poder sustituirlo en los tests (no hay galería).
final crestPickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
    );
    return x?.readAsBytes();
  },
);
