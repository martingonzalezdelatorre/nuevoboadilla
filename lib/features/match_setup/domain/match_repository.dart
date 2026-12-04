import 'acta_import.dart';
import 'package:banquillo_core/banquillo_core.dart';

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

  /// Guarda en un partido lo leído de su acta: sustituye la convocatoria, los
  /// tramos y los eventos que hubiera, da de alta a los jugadores que no estén
  /// en la plantilla y deja el partido terminado, con el resultado del acta.
  Future<void> applyActa(int matchId, ActaImportPlan plan);

  Future<void> deleteMatch(int id);
}
