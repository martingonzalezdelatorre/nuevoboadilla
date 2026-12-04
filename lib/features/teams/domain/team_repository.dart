import 'package:banquillo_core/banquillo_core.dart';

/// Contrato de acceso a equipos y plantilla.
/// Hoy lo implementa Drift; mañana podría implementarlo Supabase.
abstract class TeamRepository {
  Stream<List<Team>> watchTeams();
  Future<int> saveTeam(Team team); // inserta o actualiza según id
  Future<void> deleteTeam(int id);

  Stream<List<Player>> watchPlayers(int teamId);
  Future<int> savePlayer(Player player); // inserta o actualiza según id
  Future<void> addPlayers(List<Player> players); // alta en bloque
  Future<void> deletePlayer(int id);
}
