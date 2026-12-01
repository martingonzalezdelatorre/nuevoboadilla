import 'match_setup.dart';

/// Contrato de acceso a partidos y convocatorias.
abstract class MatchRepository {
  Stream<List<MatchInfo>> watchMatches(int teamId);

  /// Carga un partido existente (o uno nuevo con valores por defecto si
  /// [matchId] es null) junto con la convocatoria de la plantilla.
  Future<MatchSetupData> loadSetup(int teamId, int? matchId);

  /// Guarda partido y convocatoria de una vez. Devuelve el id del partido.
  /// Solo permitido mientras el partido esté en estado `scheduled`.
  Future<int> saveSetup(MatchInfo match, List<CallupEntry> entries);

  /// Alta en bloque de partidos programados, sin convocatoria.
  Future<void> addMatches(List<MatchInfo> matches);

  Future<void> deleteMatch(int id);
}
