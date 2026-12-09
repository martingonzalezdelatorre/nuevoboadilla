import 'dart:convert';
import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import '../domain/club_repository.dart';

/// Implementación Drift: nombre y escudo se guardan en la tabla de ajustes
/// (el escudo, reducido y en base64, para no necesitar otra tabla).
class DriftClubRepository implements ClubRepository {
  DriftClubRepository(this._db);
  final AppDatabase _db;

  static const _key = 'club_name';
  static const _crestKey = 'club_crest';

  @override
  Stream<String?> watchClubName() {
    final q = _db.select(_db.appSettings)..where((s) => s.key.equals(_key));
    return q.watchSingleOrNull().map((r) {
      final v = r?.value.trim();
      return (v == null || v.isEmpty) ? null : v;
    });
  }

  @override
  Future<void> setClubName(String name) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: _key, value: cleanClubName(name)),
      );

  @override
  Stream<Uint8List?> watchClubCrest() {
    final q = _db.select(_db.appSettings)
      ..where((s) => s.key.equals(_crestKey));
    return q.watchSingleOrNull().map((r) {
      final v = r?.value;
      if (v == null || v.isEmpty) return null;
      try {
        return base64Decode(v);
      } on FormatException {
        return null; // valor corrupto: como si no hubiera escudo
      }
    });
  }

  @override
  Future<void> setClubCrest(Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) {
      await (_db.delete(
        _db.appSettings,
      )..where((s) => s.key.equals(_crestKey))).go();
      return;
    }
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _crestKey,
            value: base64Encode(bytes),
          ),
        );
  }
}
