import 'package:banquillo_core/banquillo_core.dart';

enum CardType { yellow, red }

/// Resultado de mostrar una tarjeta.
enum CardOutcome {
  yellow,

  /// Era la segunda amarilla: se convirtió en roja automáticamente.
  secondYellowRed,
  red,
}

/// Contrato del partido en curso. Todas las operaciones reciben el instante
/// [now] (así los tests no dependen del reloj real) y lanzan [LiveException]
/// si la acción no es válida.
abstract class LiveMatchRepository {
  /// Estado completo del partido; se vuelve a emitir al cambiar cualquier dato.
  Stream<LiveMatch> watch(int matchId);

  /// Lectura puntual del estado completo (resumen, estadísticas).
  Future<LiveMatch> load(int matchId);

  /// Empieza el partido (1.ª parte): valida la preparación y abre los tramos
  /// de los titulares en el segundo 0.
  Future<void> startMatch(int matchId, DateTime now);

  Future<void> pause(int matchId, DateTime now);
  Future<void> resume(int matchId, DateTime now);

  /// Termina la parte actual y cierra los tramos abiertos.
  Future<void> endPeriod(int matchId, DateTime now);

  /// Empieza la siguiente parte y reabre los tramos de quienes seguían en el campo.
  Future<void> startNextPeriod(int matchId, DateTime now);

  /// Termina el partido (si hay una parte en curso, la termina antes).
  Future<void> finishMatch(int matchId, DateTime now);

  /// Cambia la táctica ("4-4-2"); cada jugador conserva su orden en ella.
  Future<void> setFormation(int matchId, String formation);

  /// Cambia la duración del descanso (minutos).
  Future<void> setBreakMinutes(int matchId, int minutes);

  /// Intercambia a dos jugadores: si ambos están en el campo, sus posiciones;
  /// si uno está en el banquillo, y solo antes de empezar, titular ↔ suplente.
  Future<void> swapLineup(int matchId, int aMatchPlayerId, int bMatchPlayerId);

  /// Varios cambios a la vez, todos con el mismo minuto: cada pareja es
  /// (sale, entra). Es atómico: si uno no es válido, no se aplica ninguno.
  Future<void> substituteMany(
    int matchId,
    List<(int out, int inn)> pairs,
    DateTime now,
  );

  /// Cambio: sale [outMatchPlayerId], entra [inMatchPlayerId], con el minuto actual.
  Future<void> substitute(
    int matchId,
    int outMatchPlayerId,
    int inMatchPlayerId,
    DateTime now,
  );

  /// Deshace el último cambio (si todavía es posible).
  Future<void> undoLastSubstitution(int matchId, DateTime now);

  /// Cambia a mano el segundo (minuto*60) de un cambio ya hecho.
  Future<void> editSubstitutionSecond(
    int matchId,
    int eventId,
    int newSecond,
    DateTime now,
  );

  // ---- Goles ----

  /// Gol nuestro: el goleador (y el asistente, opcional) deben estar en el campo.
  Future<void> addGoal(int matchId, int scorerId, int? assistId, DateTime now);

  Future<void> addOpponentGoal(int matchId, DateTime now);

  /// Gol en propia puerta de uno de los nuestros (suma al rival).
  Future<void> addOwnGoal(int matchId, int playerId, DateTime now);

  // ---- Tarjetas ----

  /// Amarilla o roja. La 2.ª amarilla genera además una roja automática.
  /// La roja saca al jugador del campo, cierra su tramo y le impide volver.
  Future<CardOutcome> addCard(
    int matchId,
    int playerId,
    CardType type,
    DateTime now,
  );

  // ---- Edición ----

  /// Cambia el segundo de un gol, gol rival, propia puerta o amarilla.
  Future<void> editEventSecond(
    int matchId,
    int eventId,
    int newSecond,
    DateTime now,
  );

  /// Borra un gol o una amarilla (las rojas y los cambios no se borran aquí).
  Future<void> deleteEvent(int matchId, int eventId, DateTime now);

  /// Sustituye los tramos en el campo de un jugador (sus minutos) en un
  /// partido que no está en juego. Los tramos con [StintEdit.id] se
  /// modifican, los que no vienen en la lista se borran y los de id null se
  /// crean. No toca los cambios de la línea de tiempo.
  Future<void> setPlayerStints(
    int matchId,
    int matchPlayerId,
    List<StintEdit> stints,
  );
}

/// Tramo de un jugador a guardar: [id] null = tramo nuevo; [enter] y [exit]
/// son segundos de partido y [period] la parte (0, 1…) a la que pertenece.
typedef StintEdit = ({int? id, int period, int enter, int exit});
