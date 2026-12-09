import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftTeamRepository teams;
  late DriftMatchRepository matches;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    teams = DriftTeamRepository(db);
    matches = DriftMatchRepository(db);
  });
  tearDown(() => db.close());

  Future<int> playersFor(String category) async {
    final id = await teams.saveTeam(Team(name: 'E', category: category));
    return (await matches.loadSetup(id, null)).match.config.playersOnField;
  }

  test('el partido nuevo propone 7 u 11 según la categoría', () async {
    expect(await playersFor('Benjamín'), 7);
    expect(await playersFor('Cadete'), 11);
    expect(await playersFor(''), 11);
  });

  test('el catálogo descargado del panel manda sobre el de serie', () async {
    await db
        .into(db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            key: categoriesSettingKey,
            value: encodeCategories(const [TeamCategory('Femenino', 7)]),
          ),
        );
    expect(await playersFor('Femenino'), 7);
  });

  test('los partidos importados del calendario también', () async {
    final id = await teams.saveTeam(const Team(name: 'E', category: 'Alevín'));
    await matches.addMatches([
      MatchInfo(teamId: id, opponent: 'Rival', date: DateTime(2026, 12, 12)),
    ]);
    final saved = await matches.watchMatches(id).first;
    expect(saved.single.config.playersOnField, 7);
  });

  test('un catálogo ilegible deja el de serie', () {
    expect(decodeCategories('roto'), defaultCategories);
  });
}
