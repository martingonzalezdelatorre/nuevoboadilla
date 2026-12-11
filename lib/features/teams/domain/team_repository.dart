import 'player_identity.dart';
import 'team.dart';

/// Contrato de acceso a equipos y plantilla.
/// Hoy lo implementa Drift; mañana podría implementarlo la API.
abstract class TeamRepository {
  Stream<List<Team>> watchTeams();
  Future<int> saveTeam(Team team); // inserta o actualiza según id
  Future<void> deleteTeam(int id);

  Stream<List<Player>> watchPlayers(int teamId);

  /// Inserta o actualiza según id. Un jugador es único en todos los equipos:
  /// si el alta (o el cambio de nombre) coincide con alguien de OTRO equipo,
  /// lanza [PlayerExistsException]. [checkUnique] = false lo omite (la
  /// sincronización con el panel, que es quien manda).
  Future<int> savePlayer(Player player, {bool checkUnique = true});

  /// Alta en bloque; todo o nada. Lanza [PlayerExistsException] igual que
  /// [savePlayer]: filtra antes con [findPlayerConflict].
  Future<void> addPlayers(List<Player> players);
  Future<void> deletePlayer(int id);

  /// Jugador de otro equipo distinto de [teamId] con ese nombre y apellidos.
  Future<PlayerConflict?> findPlayerConflict({
    required int teamId,
    required String firstName,
    required String lastName,
  });
}
