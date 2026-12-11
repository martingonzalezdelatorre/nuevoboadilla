// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Banquillo';

  @override
  String get teams => 'Equipos';

  @override
  String get newTeam => 'Nuevo equipo';

  @override
  String get editTeam => 'Editar equipo';

  @override
  String get teamName => 'Nombre del equipo';

  @override
  String get teamCategory => 'Categoría';

  @override
  String get noTeams => 'Aún no hay equipos. Crea el primero.';

  @override
  String get roster => 'Plantilla';

  @override
  String get noPlayers => 'Este equipo no tiene jugadores todavía.';

  @override
  String get newPlayer => 'Nuevo jugador';

  @override
  String get editPlayer => 'Editar jugador';

  @override
  String get importPlayers => 'Importar lista';

  @override
  String get importHint =>
      'Un jugador por línea: APELLIDOS, NOMBRE. Puedes poner el dorsal delante; si no, se asigna el primero libre. Carga la lista con los botones o escríbela aquí.';

  @override
  String importSkipped(Object name) {
    return '$name: ya está, no se importa';
  }

  @override
  String importCount(Object count) {
    return 'Importar $count';
  }

  @override
  String get firstName => 'Nombre';

  @override
  String get lastName => 'Apellidos';

  @override
  String get number => 'Dorsal';

  @override
  String get position => 'Posición (opcional)';

  @override
  String get noPosition => 'Sin posición';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get photo => 'Foto';

  @override
  String get choosePhoto => 'Elegir foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Borrar';

  @override
  String get required => 'Campo obligatorio';

  @override
  String get invalidNumber => 'Introduce un número entre 0 y 99';

  @override
  String duplicateNumber(Object number, Object player) {
    return 'El dorsal $number ya lo usa $player';
  }

  @override
  String confirmDeletePlayer(Object name) {
    return '¿Borrar a $name? Se perderá su histórico.';
  }

  @override
  String confirmDeleteTeam(Object name) {
    return '¿Borrar el equipo $name con toda su plantilla?';
  }

  @override
  String playersCount(Object count) {
    return '$count jugadores';
  }

  @override
  String get matches => 'Partidos';

  @override
  String get newMatch => 'Nuevo partido';

  @override
  String get prepareMatch => 'Preparar partido';

  @override
  String get noMatches => 'Aún no hay partidos de este equipo.';

  @override
  String get opponent => 'Rival';

  @override
  String get dateTime => 'Fecha y hora';

  @override
  String get home => 'Local';

  @override
  String get away => 'Visitante';

  @override
  String get competition => 'Competición o jornada';

  @override
  String get matchSettings => 'Configuración';

  @override
  String get playersOnField => 'Jugadores en el campo';

  @override
  String get numPeriods => 'Número de partes';

  @override
  String get periodMinutes => 'Minutos por parte';

  @override
  String get unlimitedSubs => 'Cambios ilimitados con reentrada';

  @override
  String get callup => 'Convocatoria';

  @override
  String calledCount(Object count, Object max) {
    return '$count/$max convocados';
  }

  @override
  String callupFull(Object max) {
    return 'Convocatoria completa: máximo $max jugadores.';
  }

  @override
  String issueTooManyCalled(Object actual, Object needed) {
    return 'Hay $actual convocados y el máximo es $needed.';
  }

  @override
  String get starter => 'TITULAR';

  @override
  String get substitute => 'SUPLENTE';

  @override
  String get matchNumber => 'Dorsal del partido';

  @override
  String issueNotEnoughCalled(Object actual, Object needed) {
    return 'Hay $actual convocados y se necesitan al menos $needed.';
  }

  @override
  String issueStartersMismatch(Object actual, Object needed) {
    return 'Hay $actual titulares y se juega con $needed.';
  }

  @override
  String issueDuplicateNumber(Object number, Object players) {
    return 'Dorsal $number repetido: $players.';
  }

  @override
  String get setupReady => 'Partido listo para empezar';

  @override
  String get matchLocked =>
      'Este partido ya ha empezado: la preparación no se puede editar.';

  @override
  String get statusScheduled => 'Programado';

  @override
  String get statusInProgress => 'En juego';

  @override
  String get statusFinished => 'Terminado';

  @override
  String confirmDeleteMatch(Object opponent) {
    return '¿Borrar el partido contra $opponent?';
  }

  @override
  String get noCandidates =>
      'El equipo no tiene jugadores activos. Añádelos en la plantilla.';

  @override
  String get resetNumber => 'Usar dorsal habitual';

  @override
  String get liveStartMatch => 'Empezar partido';

  @override
  String get livePause => 'Pausar';

  @override
  String get liveResume => 'Reanudar';

  @override
  String get liveEndPeriod => 'Terminar parte';

  @override
  String liveStartPeriod(Object n) {
    return 'Empezar $nª parte';
  }

  @override
  String get liveEndMatch => 'Terminar partido';

  @override
  String get confirmEndPeriod => '¿Terminar la parte? No se puede deshacer.';

  @override
  String get confirmEndMatchLive =>
      '¿Terminar el partido? No se puede deshacer.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get zoneField => 'EN EL CAMPO';

  @override
  String get zoneBench => 'BANQUILLO';

  @override
  String get history => 'Historial';

  @override
  String get undoSub => 'Deshacer cambio';

  @override
  String get noEvents => 'Todavía no hay eventos.';

  @override
  String eventSub(Object out, Object inn) {
    return 'Sale $out · Entra $inn';
  }

  @override
  String get editMinute => 'Editar minuto';

  @override
  String get minute => 'Minuto';

  @override
  String periodLabel(Object n) {
    return '$nª parte';
  }

  @override
  String get matchFinishedLabel => 'Partido terminado';

  @override
  String minutesShort(Object m) {
    return '$m min';
  }

  @override
  String get pickIn => 'Elige quién entra';

  @override
  String get pickOut => 'Elige quién sale';

  @override
  String selectedPlayer(Object name) {
    return 'Seleccionado: $name';
  }

  @override
  String get statePaused => 'EN PAUSA';

  @override
  String get stateBreak => 'DESCANSO';

  @override
  String get saveAndStart => 'Guardar y empezar';

  @override
  String get sentOffLabel => 'Expulsado';

  @override
  String get notStartedHint => 'El partido aún no ha empezado.';

  @override
  String get errSetupNotReady =>
      'La preparación no está lista: revisa titulares y convocados.';

  @override
  String get errInvalidPhase => 'Esa acción no está disponible ahora.';

  @override
  String get errNotInProgress => 'El partido no está en juego.';

  @override
  String get errPlayerNotOnField => 'Ese jugador no está en el campo.';

  @override
  String get errPlayerNotAvailable =>
      'Ese jugador no puede entrar (expulsado o no convocado).';

  @override
  String get errReentry =>
      'En este partido un jugador que sale no puede volver a entrar.';

  @override
  String get errNothingToUndo => 'No hay cambios que deshacer.';

  @override
  String get errUndoNotPossible => 'Este cambio ya no se puede deshacer.';

  @override
  String get errInvalidMinute => 'Ese minuto no es válido para este cambio.';

  @override
  String get goalBtn => 'Gol';

  @override
  String get opponentGoalBtn => 'Gol rival';

  @override
  String get ownGoalBtn => 'Propia puerta';

  @override
  String get cardBtn => 'Tarjeta';

  @override
  String get pickScorer => '¿Quién ha marcado?';

  @override
  String get pickAssist => 'Asistencia (opcional)';

  @override
  String get noAssist => 'Sin asistencia';

  @override
  String get pickOwnGoal => '¿Quién ha marcado en propia puerta?';

  @override
  String get pickCardType => 'Tipo de tarjeta';

  @override
  String get yellowCard => 'Amarilla';

  @override
  String get redCard => 'Roja';

  @override
  String get pickCardPlayer => '¿A quién?';

  @override
  String get secondYellowRed => 'Segunda amarilla: expulsado';

  @override
  String eventGoal(Object scorer) {
    return 'Gol: $scorer';
  }

  @override
  String eventGoalAssist(Object scorer, Object assist) {
    return 'Gol: $scorer (asist. $assist)';
  }

  @override
  String get eventOpponentGoal => 'Gol del rival';

  @override
  String eventOwnGoal(Object player) {
    return 'Propia puerta: $player';
  }

  @override
  String eventYellow(Object player) {
    return 'Amarilla: $player';
  }

  @override
  String eventRed(Object player) {
    return 'Roja: $player';
  }

  @override
  String eventInjury(Object player) {
    return 'Lesión: $player';
  }

  @override
  String get injuryBtn => 'Lesión';

  @override
  String get pickInjuryPlayer => '¿Quién se ha lesionado?';

  @override
  String get confirmDeleteEvent => '¿Borrar este evento?';

  @override
  String get summary => 'Resumen';

  @override
  String get viewSummary => 'Ver resumen';

  @override
  String get result => 'Resultado';

  @override
  String get scorers => 'Goleadores';

  @override
  String get cardsTitle => 'Tarjetas';

  @override
  String get timelineTitle => 'Línea de tiempo';

  @override
  String get minutesTable => 'Minutos por jugador';

  @override
  String get noScorers => 'Sin goles a favor.';

  @override
  String get noCards => 'Sin tarjetas.';

  @override
  String get ownGoalShort => 'p.p.';

  @override
  String stintEnter(Object m) {
    return 'Entra $m';
  }

  @override
  String stintExit(Object m) {
    return 'Sale $m';
  }

  @override
  String get stintOngoing => 'en juego';

  @override
  String editMinutesOf(Object name) {
    return 'Minutos de $name';
  }

  @override
  String get stintEnterField => 'Entra (min)';

  @override
  String get stintExitField => 'Sale (min)';

  @override
  String get addStint => 'Añadir tramo';

  @override
  String get removeStint => 'Quitar tramo';

  @override
  String get tapToEditMinutes =>
      'Toca un jugador de la tabla para corregir sus minutos.';

  @override
  String get errInvalidStints =>
      'Minutos no válidos: la salida debe ser posterior a la entrada, dentro de la misma parte y sin solapar otro tramo.';

  @override
  String totalMin(Object m) {
    return '$m min';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportImage => 'Imagen';

  @override
  String get exportCsv => 'CSV de minutos';

  @override
  String savedTo(Object path) {
    return 'Guardado en $path';
  }

  @override
  String get savedGeneric => 'Archivo guardado o compartido.';

  @override
  String exportError(Object error) {
    return 'No se pudo exportar: $error';
  }

  @override
  String get statsExport => 'Exportar estadísticas';

  @override
  String get exportCsvShort => 'CSV';

  @override
  String get exportJson => 'JSON';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get seasonStats => 'Estadísticas de la temporada';

  @override
  String get colPlayer => 'Jugador';

  @override
  String get colCalled => 'PC';

  @override
  String get colStarts => 'PT';

  @override
  String get colMinutes => 'Min';

  @override
  String get colAvg => 'Media';

  @override
  String get colGoals => 'G';

  @override
  String get colAssists => 'A';

  @override
  String get colYellow => 'Am';

  @override
  String get colRed => 'R';

  @override
  String get statsLegend =>
      'PC: partidos convocado · PT: titularidades · Min: minutos totales · Media: minutos por partido convocado · G: goles · A: asistencias · Am: amarillas · R: rojas';

  @override
  String get noFinishedMatches => 'Aún no hay partidos terminados.';

  @override
  String finishedMatchesCount(Object count) {
    return '$count partidos terminados';
  }

  @override
  String get csvNumber => 'Dorsal';

  @override
  String get csvPlayer => 'Jugador';

  @override
  String get csvRole => 'Rol';

  @override
  String get csvStints => 'Tramos';

  @override
  String get csvMinutes => 'Minutos';

  @override
  String get csvGoals => 'Goles';

  @override
  String get csvAssists => 'Asistencias';

  @override
  String get csvYellows => 'Amarillas';

  @override
  String get csvRed => 'Roja';

  @override
  String get yes => 'Sí';

  @override
  String get eventSubShort => 'Cambio';

  @override
  String get matchSingle => 'Partido';

  @override
  String get settings => 'Ajustes';

  @override
  String get navHome => 'Inicio';

  @override
  String get clubNamePrompt => 'Introduzca Nombre del Club';

  @override
  String get clubNameHint => 'Nombre oficial del club';

  @override
  String get clubNameHelp =>
      'Lo usaremos para identificar a tu club y filtrar partidos y equipos. Podrás cambiarlo en Ajustes.';

  @override
  String get clubNameContinue => 'Continuar';

  @override
  String get club => 'Club';

  @override
  String get clubNameMin => 'Escribe al menos 2 caracteres';

  @override
  String get clubCrest => 'Escudo';

  @override
  String get clubCrestPick => 'Elegir escudo';

  @override
  String get clubCrestChange => 'Cambiar escudo';

  @override
  String get clubCrestRemove => 'Quitar escudo';

  @override
  String get clubCrestError => 'No se pudo cargar la imagen';

  @override
  String get homeSubtitle => 'Tu equipo, en la banda';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get noMatchesYet => 'Todavía no hay partidos.';

  @override
  String get noPendingMatch => 'No hay ningún partido pendiente.';

  @override
  String get chooseTeam => 'Elegir equipo';

  @override
  String get playerSheet => 'Ficha del jugador';

  @override
  String get statCalled => 'Convocatorias';

  @override
  String get statStarts => 'Titularidades';

  @override
  String get statMinutes => 'Minutos';

  @override
  String get statAverage => 'Media min.';

  @override
  String get statReds => 'Rojas';

  @override
  String get matchByMatch => 'Partido a partido';

  @override
  String get noPlayerMatches =>
      'Aún no ha sido convocado en ningún partido terminado.';

  @override
  String get playedAsStarter => 'Titular';

  @override
  String get playedAsSub => 'Suplente';

  @override
  String playerExistsInTeam(Object name, Object team) {
    return '$name ya está dado de alta en el equipo $team';
  }

  @override
  String importOtherTeam(Object name, Object team) {
    return '$name: ya está en el equipo $team, no se importa';
  }

  @override
  String importOmittedOtherTeams(Object count) {
    return 'Se omitieron $count jugadores que ya están en otros equipos.';
  }

  @override
  String get actaPlayersOtherTeams =>
      'No se puede importar el acta: hay jugadores que ya están dados de alta en otro equipo. Corrige el acta o da de baja antes a esos jugadores en el otro equipo.';

  @override
  String get teamsNoPermission =>
      'Tu perfil de entrenador no permite crear ni editar equipos. Pídeselo al coordinador del club.';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get clearBirthDate => 'Quitar fecha';

  @override
  String get playerCode => 'Código de jugador';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldTeam => 'Equipo';

  @override
  String get fieldAge => 'Edad';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String ageYears(Object years) {
    return '$years años';
  }

  @override
  String get compCompetition => 'Competición';

  @override
  String get compGroup => 'Nombre de grupo';

  @override
  String get compTeam => 'Nombre de equipo';

  @override
  String get compPoints => 'Puntos de equipo';

  @override
  String get sheetSeason => 'Temporada';

  @override
  String get sheetMatches => 'Partidos';

  @override
  String get sheetGoals => 'Goles';

  @override
  String get sheetCards => 'Tarjetas';

  @override
  String get sheetCalled => 'Convocados';

  @override
  String get sheetStarter => 'Titular';

  @override
  String get sheetSub => 'Suplente';

  @override
  String get sheetPlayed => 'Jugados';

  @override
  String get sheetTotalGoals => 'Total goles';

  @override
  String get sheetGoalsAvg => 'Media goles por partido';

  @override
  String get sheetYellow => 'Amarillas';

  @override
  String get sheetRed => 'Rojas';

  @override
  String get sheetDoubleYellow => 'Doble amarilla';

  @override
  String get sheetAssists => 'Asistencias';

  @override
  String get sheetMinutesTotal => 'Minutos totales';

  @override
  String get sheetMinutesAvg => 'Media de minutos';

  @override
  String get sheetPhoto => 'Foto del jugador';

  @override
  String get importCalendar => 'Importar calendario';

  @override
  String get calendarHint =>
      'Carga el calendario completo (enlace, archivo, foto o texto copiado). Se importan todos los partidos de tu equipo, jugados (con su resultado) y pendientes.';

  @override
  String get calendarUnreadable => 'No se reconoce ningún partido en el texto.';

  @override
  String get whichTeam => 'Tu equipo en el calendario';

  @override
  String provisionalTime(Object time) {
    return 'Hora provisional: $time';
  }

  @override
  String calendarSkipped(Object loaded) {
    return 'Se omiten $loaded ya cargados.';
  }

  @override
  String roundName(Object round) {
    return 'Jornada $round';
  }

  @override
  String get importFrom => 'Cargar desde';

  @override
  String get sourcePaste => 'Pegar';

  @override
  String get sourceFile => 'Archivo';

  @override
  String get sourceCamera => 'Foto';

  @override
  String get sourceGallery => 'Captura';

  @override
  String get sourceLink => 'Enlace';

  @override
  String get linkTitle => 'Enlace del calendario';

  @override
  String get linkLabel => 'Dirección de la página';

  @override
  String get linkLoad => 'Cargar';

  @override
  String get importReading => 'Leyendo…';

  @override
  String get importErrEmptyClipboard => 'No hay texto copiado.';

  @override
  String get importErrUnsupported =>
      'No se sabe leer ese archivo. Usa texto, CSV, Excel o una imagen (si es un PDF, haz una captura).';

  @override
  String get importErrNoOcr =>
      'Leer fotos solo funciona en el móvil o la tablet.';

  @override
  String get importErrNothing => 'No se ha encontrado texto.';

  @override
  String get importErrNetwork => 'No se ha podido abrir la página.';

  @override
  String get sharedTitle => 'Importar lo compartido';

  @override
  String get sharedKindRoster => 'Lista de jugadores';

  @override
  String get sharedKindCalendar => 'Calendario';

  @override
  String get sharedWhichTeam => '¿En qué equipo?';

  @override
  String get sharedNoTeams => 'Crea primero un equipo para poder importar.';

  @override
  String get sharedContinue => 'Continuar';

  @override
  String get pickTeamTitle => '¿Cuál es tu equipo?';

  @override
  String get pickTeamHelp =>
      'Solo se importarán los partidos de ese equipo; el resto del calendario se ignora.';

  @override
  String pickTeamClub(Object club) {
    return 'Equipos de $club';
  }

  @override
  String get showAllTeams => 'Ver todos los equipos';

  @override
  String get changeTeam => 'Cambiar equipo';

  @override
  String get otherCalendar => 'Otro calendario';

  @override
  String calendarOfTeam(Object team) {
    return 'Calendario de $team';
  }

  @override
  String get noPendingMatches => 'No hay partidos nuevos que importar.';

  @override
  String get importActa => 'Importar acta';

  @override
  String get actaHint =>
      'Carga el acta del partido: enlace de la federación, captura o foto, o texto copiado de la página. Se incorporan los minutos, goles y tarjetas de tu equipo.';

  @override
  String get actaLinkTitle => 'Enlace del acta';

  @override
  String get actaUnreadable => 'No se reconoce un acta en lo cargado.';

  @override
  String actaOurTeam(Object team) {
    return 'Tu equipo: $team';
  }

  @override
  String get actaNotThisTeam => 'No es este equipo';

  @override
  String get actaOther => 'Otra acta';

  @override
  String actaMatchTitle(
    Object home,
    Object homeGoals,
    Object awayGoals,
    Object away,
  ) {
    return '$home $homeGoals - $awayGoals $away';
  }

  @override
  String actaRulesRegistered(Object periods, Object minutes) {
    return 'Minutos según los cambios del acta · $periods × $minutes min';
  }

  @override
  String actaRulesUnlisted(Object sub, Object periods, Object minutes) {
    return 'El acta no anota los cambios: titulares todo el partido y suplentes $sub min · $periods × $minutes min';
  }

  @override
  String actaNewPlayers(Object count, Object names) {
    return 'Se darán de alta $count jugadores que no están en la plantilla: $names';
  }

  @override
  String actaUnmatched(Object count) {
    return '$count datos del acta citan a jugadores que no se han podido identificar y se omiten.';
  }

  @override
  String get actaCardsApprox =>
      'Con una foto o texto no se distingue la amarilla de la roja: todas las tarjetas se toman como amarillas.';

  @override
  String get actaPending =>
      'Acta cargada, pendiente de guardar. Pulsa Guardar para aplicarla o Cancelar para descartarla.';

  @override
  String get actaReplace =>
      'Este partido ya tiene convocatoria o minutos: se sustituirán por los del acta.';

  @override
  String actaOtherDate(Object date) {
    return 'La fecha del acta ($date) no coincide con la del partido. Comprueba que es el acta correcta.';
  }

  @override
  String get liveTabField => 'Campo';

  @override
  String get liveTabTimeline => 'Cronología';

  @override
  String get liveMore => 'Más';

  @override
  String get liveUndo => 'Deshacer';

  @override
  String get liveNoPlayers => 'No hay jugadores disponibles.';

  @override
  String get liveBenchEmpty => 'Banquillo vacío';

  @override
  String get liveStatGoalsFor => 'Goles a favor';

  @override
  String get liveStatGoalsAgainst => 'Goles en contra';

  @override
  String get liveStatYellow => 'Amarillas';

  @override
  String get liveStatRed => 'Rojas';

  @override
  String get liveStatSubs => 'Cambios';

  @override
  String get liveStatInjuries => 'Lesiones';

  @override
  String get liveStatsPlayerCol => 'JUGADOR';

  @override
  String get liveStatsMinCol => 'MIN';

  @override
  String get liveStatsGoalsCol => 'G';

  @override
  String get liveStatsAssistsCol => 'A';

  @override
  String get liveStatsCardsCol => 'TA';

  @override
  String get liveStatsInjuriesCol => 'LES';

  @override
  String get liveStatsLegend =>
      'MIN minutos jugados · G goles · A asistencias · TA tarjetas (R = expulsado) · LES lesiones';

  @override
  String rosterMinutesMark(Object m) {
    return '$m\'';
  }

  @override
  String rosterFairShare(Object m) {
    return 'Reparto justo: $m min por jugador';
  }

  @override
  String get rosterNoMinutesYet => 'Aún no hay minutos jugados esta temporada.';

  @override
  String get rosterMarkInactive => 'Marcar como inactivo';

  @override
  String get rosterMarkActive => 'Marcar como activo';

  @override
  String rosterPlayerActions(Object name) {
    return 'Acciones de $name';
  }

  @override
  String get rosterEmptyHint =>
      'Añade a tus jugadores uno a uno o importa la lista de golpe.';

  @override
  String get rosterMinutesLegend =>
      'La barra compara los minutos del jugador con el reparto justo del equipo.';

  @override
  String get teamsEmptyHint =>
      'Un equipo reúne a sus jugadores, partidos y estadísticas.';

  @override
  String get teamsSubtitle => 'Gestiona los equipos de tu club';

  @override
  String get teamsSearchHint => 'Buscar equipo o categoría';

  @override
  String get teamsFilterAll => 'Todos';

  @override
  String get teamsNoMatch => 'Ningún equipo coincide con los filtros.';

  @override
  String get teamsNoCategory => 'Sin categoría';

  @override
  String teamsFootball(int n) {
    return 'Fútbol $n';
  }

  @override
  String teamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count equipos',
      one: '1 equipo',
      zero: 'Sin equipos',
    );
    return '$_temp0';
  }

  @override
  String teamsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
      zero: 'Sin categorías',
    );
    return '$_temp0';
  }

  @override
  String teamsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugando ahora',
      one: '1 jugando ahora',
    );
    return '$_temp0';
  }

  @override
  String teamsRecordLabel(int w, int d, int l) {
    return 'Ganados $w, empatados $d, perdidos $l';
  }

  @override
  String teamPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadores',
      one: '1 jugador',
      zero: 'Sin jugadores',
    );
    return '$_temp0';
  }

  @override
  String teamActions(Object name) {
    return 'Acciones de $name';
  }

  @override
  String get teamFormSubtitle => 'Nombre y categoría del equipo';

  @override
  String get teamFormDataTitle => 'Datos del equipo';

  @override
  String get teamFormHintName =>
      'Cómo lo llamas en el club: Infantil A, Juvenil B…';

  @override
  String get teamFormHintCategory =>
      'Marca el tipo de fútbol (7 u 11) del equipo.';

  @override
  String get back => 'Volver';

  @override
  String get retry => 'Reintentar';

  @override
  String get teamsLoadError => 'No se pudieron cargar los equipos.';

  @override
  String get summaryFinalResult => 'Resultado final';

  @override
  String get setupDataTitle => 'Datos del partido';

  @override
  String get lineupTitle => 'Alineación';

  @override
  String startersCount(Object count, Object max) {
    return '$count/$max titulares';
  }

  @override
  String get benchTitle => 'Banquillo';

  @override
  String get notCalledTitle => 'Sin convocar';

  @override
  String get lineupHint => 'Toca un suplente para ponerlo en el campo.';

  @override
  String lineupSwapPrompt(Object name) {
    return 'Elige en el campo a quién sustituye $name.';
  }

  @override
  String get lineupEmpty =>
      'Aún no hay titulares. Toca un suplente para ponerlo en el campo.';

  @override
  String get sendToBench => 'Pasar al banquillo';

  @override
  String get sendToField => 'Poner en el campo';

  @override
  String get changeNumber => 'Cambiar dorsal';

  @override
  String get removeFromCallup => 'Quitar de la convocatoria';

  @override
  String get callUpPlayer => 'Convocar';

  @override
  String matchSettingsSummary(Object players, Object periods, Object minutes) {
    return '$players jugadores · $periods × $minutes min';
  }
}
