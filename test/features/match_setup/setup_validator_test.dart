import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';

CallupEntry e(int id, int number,
        {bool called = true,
        PlayerRole role = PlayerRole.substitute,
        int? matchNumber}) =>
    CallupEntry(
      player:
          Player(id: id, teamId: 1, firstName: 'J$id', defaultNumber: number),
      called: called,
      role: role,
      matchNumber: matchNumber,
    );

void main() {
  const cfg7 = MatchConfig(playersOnField: 7);

  List<CallupEntry> squad({int starters = 7, int total = 10}) => [
        for (var i = 1; i <= total; i++)
          e(i, i,
              role: i <= starters ? PlayerRole.starter : PlayerRole.substitute),
      ];

  test('convocatoria correcta: sin problemas y lista', () {
    final issues = SetupValidator.validate(cfg7, squad());
    expect(issues, isEmpty);
    expect(SetupValidator.isReady(issues), isTrue);
  });

  test('18 convocados es válido, 19 bloquea', () {
    expect(SetupValidator.validate(cfg7, squad(total: 18)), isEmpty);
    final issues = SetupValidator.validate(cfg7, squad(total: 19));
    expect(issues.single.type, SetupIssueType.tooManyCalled);
    expect(SetupValidator.isReady(issues), isFalse);
  });

  test('titulares distintos al número en el campo bloquea', () {
    final issues = SetupValidator.validate(cfg7, squad(starters: 6));
    expect(issues.single.type, SetupIssueType.startersMismatch);
    expect(issues.single.actual, 6);
    expect(SetupValidator.isReady(issues), isFalse);
  });

  test('pocos convocados bloquea', () {
    final issues = SetupValidator.validate(cfg7, squad(total: 5, starters: 5));
    expect(
        issues.map((i) => i.type),
        containsAll([
          SetupIssueType.notEnoughCalled,
          SetupIssueType.startersMismatch,
        ]));
  });

  test('los no convocados no cuentan', () {
    final s = squad()..add(e(99, 99, called: false, role: PlayerRole.starter));
    expect(SetupValidator.validate(cfg7, s), isEmpty);
  });

  test('dorsal repetido avisa pero no bloquea', () {
    final s = squad();
    s[9] = e(10, 10, matchNumber: 3); // choca con el dorsal 3
    final issues = SetupValidator.validate(cfg7, s);
    expect(issues.single.type, SetupIssueType.duplicateNumber);
    expect(issues.single.number, 3);
    expect(SetupValidator.isReady(issues), isTrue);
  });

  test('el dorsal del partido sustituye al habitual', () {
    final s = squad();
    s[9] = e(10, 3, matchNumber: 10); // habitual 3 repetido, pero usa el 10
    expect(SetupValidator.validate(cfg7, s), isEmpty);
  });
}
