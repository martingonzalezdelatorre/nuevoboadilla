// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Galician (`gl`).
class AppLocalizationsGl extends AppLocalizations {
  AppLocalizationsGl([String locale = 'gl']) : super(locale);

  @override
  String get appTitle => 'Banquillo';

  @override
  String get teams => 'Equipos';

  @override
  String get newTeam => 'Novo equipo';

  @override
  String get editTeam => 'Editar equipo';

  @override
  String get teamName => 'Nome do equipo';

  @override
  String get teamCategory => 'Categoría';

  @override
  String get noTeams => 'Aínda non hai equipos. Crea o primeiro.';

  @override
  String get roster => 'Plantel';

  @override
  String get noPlayers => 'Este equipo aínda non ten xogadores.';

  @override
  String get newPlayer => 'Novo xogador';

  @override
  String get editPlayer => 'Editar xogador';

  @override
  String get importPlayers => 'Importar lista';

  @override
  String get importHint =>
      'Un xogador por liña: APELIDOS, NOME. Podes poñer o dorsal diante; se non, asígnase o primeiro libre. Carga a lista cos botóns ou escríbea aquí.';

  @override
  String importSkipped(Object name) {
    return '$name: xa está, non se importa';
  }

  @override
  String importCount(Object count) {
    return 'Importar $count';
  }

  @override
  String get firstName => 'Nome';

  @override
  String get lastName => 'Apelidos';

  @override
  String get number => 'Dorsal';

  @override
  String get position => 'Posición (opcional)';

  @override
  String get noPosition => 'Sen posición';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get photo => 'Foto';

  @override
  String get choosePhoto => 'Escoller foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get save => 'Gardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Borrar';

  @override
  String get required => 'Campo obrigatorio';

  @override
  String get invalidNumber => 'Introduce un número entre 0 e 99';

  @override
  String duplicateNumber(Object number, Object player) {
    return 'O dorsal $number xa o usa $player';
  }

  @override
  String confirmDeletePlayer(Object name) {
    return 'Borrar a $name? Perderase o seu historial.';
  }

  @override
  String confirmDeleteTeam(Object name) {
    return 'Borrar o equipo $name con todo o seu plantel?';
  }

  @override
  String playersCount(Object count) {
    return '$count xogadores';
  }

  @override
  String get matches => 'Partidos';

  @override
  String get newMatch => 'Novo partido';

  @override
  String get prepareMatch => 'Preparar partido';

  @override
  String get noMatches => 'Aínda non hai partidos deste equipo.';

  @override
  String get opponent => 'Rival';

  @override
  String get dateTime => 'Data e hora';

  @override
  String get home => 'Local';

  @override
  String get away => 'Visitante';

  @override
  String get competition => 'Competición ou xornada';

  @override
  String get matchSettings => 'Configuración';

  @override
  String get playersOnField => 'Xogadores no campo';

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
    return 'Convocatoria completa: máximo $max xogadores.';
  }

  @override
  String issueTooManyCalled(Object actual, Object needed) {
    return 'Hai $actual convocados e o máximo é $needed.';
  }

  @override
  String get starter => 'TITULAR';

  @override
  String get substitute => 'SUPLENTE';

  @override
  String get matchNumber => 'Dorsal do partido';

  @override
  String issueNotEnoughCalled(Object actual, Object needed) {
    return 'Hai $actual convocados e necesítanse polo menos $needed.';
  }

  @override
  String issueStartersMismatch(Object actual, Object needed) {
    return 'Hai $actual titulares e xógase con $needed.';
  }

  @override
  String issueDuplicateNumber(Object number, Object players) {
    return 'Dorsal $number repetido: $players.';
  }

  @override
  String get setupReady => 'Partido listo para comezar';

  @override
  String get matchLocked =>
      'Este partido xa comezou: a preparación non se pode editar.';

  @override
  String get statusScheduled => 'Programado';

  @override
  String get statusInProgress => 'En xogo';

  @override
  String get statusFinished => 'Rematado';

  @override
  String confirmDeleteMatch(Object opponent) {
    return 'Borrar o partido contra $opponent?';
  }

  @override
  String get noCandidates =>
      'O equipo non ten xogadores activos. Engádeos no plantel.';

  @override
  String get resetNumber => 'Usar dorsal habitual';

  @override
  String get liveStartMatch => 'Comezar partido';

  @override
  String get livePause => 'Pausar';

  @override
  String get liveResume => 'Reanudar';

  @override
  String get liveEndPeriod => 'Rematar parte';

  @override
  String liveStartPeriod(Object n) {
    return 'Comezar $nª parte';
  }

  @override
  String get liveEndMatch => 'Rematar partido';

  @override
  String get confirmEndPeriod => 'Rematar a parte? Non se pode desfacer.';

  @override
  String get confirmEndMatchLive => 'Rematar o partido? Non se pode desfacer.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get zoneField => 'NO CAMPO';

  @override
  String get zoneBench => 'BANQUILLO';

  @override
  String get history => 'Historial';

  @override
  String get undoSub => 'Desfacer cambio';

  @override
  String get noEvents => 'Aínda non hai eventos.';

  @override
  String eventSub(Object out, Object inn) {
    return 'Sae $out · Entra $inn';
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
  String get matchFinishedLabel => 'Partido rematado';

  @override
  String minutesShort(Object m) {
    return '$m min';
  }

  @override
  String get pickIn => 'Escolle quen entra';

  @override
  String get pickOut => 'Escolle quen sae';

  @override
  String selectedPlayer(Object name) {
    return 'Seleccionado: $name';
  }

  @override
  String get statePaused => 'EN PAUSA';

  @override
  String get stateBreak => 'DESCANSO';

  @override
  String get saveAndStart => 'Gardar e comezar';

  @override
  String get sentOffLabel => 'Expulsado';

  @override
  String get notStartedHint => 'O partido aínda non comezou.';

  @override
  String get errSetupNotReady =>
      'A preparación non está lista: revisa titulares e convocados.';

  @override
  String get errInvalidPhase => 'Esa acción non está dispoñible agora.';

  @override
  String get errNotInProgress => 'O partido non está en xogo.';

  @override
  String get errPlayerNotOnField => 'Ese xogador non está no campo.';

  @override
  String get errPlayerNotAvailable =>
      'Ese xogador non pode entrar (expulsado ou non convocado).';

  @override
  String get errReentry =>
      'Neste partido un xogador que sae non pode volver entrar.';

  @override
  String get errNothingToUndo => 'Non hai cambios que desfacer.';

  @override
  String get errUndoNotPossible => 'Este cambio xa non se pode desfacer.';

  @override
  String get errInvalidMinute => 'Ese minuto non é válido para este cambio.';

  @override
  String get goalBtn => 'Gol';

  @override
  String get opponentGoalBtn => 'Gol rival';

  @override
  String get ownGoalBtn => 'Autogol';

  @override
  String get cardBtn => 'Tarxeta';

  @override
  String get pickScorer => 'Quen marcou?';

  @override
  String get pickAssist => 'Asistencia (opcional)';

  @override
  String get noAssist => 'Sen asistencia';

  @override
  String get pickOwnGoal => 'Quen marcou en propia porta?';

  @override
  String get pickCardType => 'Tipo de tarxeta';

  @override
  String get yellowCard => 'Amarela';

  @override
  String get redCard => 'Vermella';

  @override
  String get pickCardPlayer => 'A quen?';

  @override
  String get secondYellowRed => 'Segunda amarela: expulsado';

  @override
  String eventGoal(Object scorer) {
    return 'Gol: $scorer';
  }

  @override
  String eventGoalAssist(Object scorer, Object assist) {
    return 'Gol: $scorer (asist. $assist)';
  }

  @override
  String get eventOpponentGoal => 'Gol do rival';

  @override
  String eventOwnGoal(Object player) {
    return 'Autogol: $player';
  }

  @override
  String eventYellow(Object player) {
    return 'Amarela: $player';
  }

  @override
  String eventRed(Object player) {
    return 'Vermella: $player';
  }

  @override
  String eventInjury(Object player) {
    return 'Lesión: $player';
  }

  @override
  String get injuryBtn => 'Lesión';

  @override
  String get pickInjuryPlayer => 'Quen se lesionou?';

  @override
  String get confirmDeleteEvent => 'Borrar este evento?';

  @override
  String get summary => 'Resumo';

  @override
  String get viewSummary => 'Ver resumo';

  @override
  String get result => 'Resultado';

  @override
  String get scorers => 'Goleadores';

  @override
  String get cardsTitle => 'Tarxetas';

  @override
  String get timelineTitle => 'Liña do tempo';

  @override
  String get minutesTable => 'Minutos por xogador';

  @override
  String get noScorers => 'Sen goles a favor.';

  @override
  String get noCards => 'Sen tarxetas.';

  @override
  String get ownGoalShort => 'a.g.';

  @override
  String stintEnter(Object m) {
    return 'Entra $m';
  }

  @override
  String stintExit(Object m) {
    return 'Sae $m';
  }

  @override
  String get stintOngoing => 'en xogo';

  @override
  String editMinutesOf(Object name) {
    return 'Minutos de $name';
  }

  @override
  String get stintEnterField => 'Entra (min)';

  @override
  String get stintExitField => 'Sae (min)';

  @override
  String get addStint => 'Engadir tramo';

  @override
  String get removeStint => 'Quitar tramo';

  @override
  String get tapToEditMinutes =>
      'Toca un xogador da táboa para corrixir os seus minutos.';

  @override
  String get errInvalidStints =>
      'Minutos non válidos: a saída debe ser posterior á entrada, dentro da mesma parte e sen solapar outro tramo.';

  @override
  String totalMin(Object m) {
    return '$m min';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportImage => 'Imaxe';

  @override
  String get exportCsv => 'CSV de minutos';

  @override
  String savedTo(Object path) {
    return 'Gardado en $path';
  }

  @override
  String get savedGeneric => 'Ficheiro gardado ou compartido.';

  @override
  String exportError(Object error) {
    return 'Non se puido exportar: $error';
  }

  @override
  String get statsExport => 'Exportar estatísticas';

  @override
  String get exportCsvShort => 'CSV';

  @override
  String get exportJson => 'JSON';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get seasonStats => 'Estatísticas da tempada';

  @override
  String get colPlayer => 'Xogador';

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
  String get colRed => 'V';

  @override
  String get statsLegend =>
      'PC: partidos convocado · PT: titularidades · Min: minutos totais · Media: minutos por partido convocado · G: goles · A: asistencias · Am: amarelas · V: vermellas';

  @override
  String get noFinishedMatches => 'Aínda non hai partidos rematados.';

  @override
  String finishedMatchesCount(Object count) {
    return '$count partidos rematados';
  }

  @override
  String get csvNumber => 'Dorsal';

  @override
  String get csvPlayer => 'Xogador';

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
  String get csvYellows => 'Amarelas';

  @override
  String get csvRed => 'Vermella';

  @override
  String get yes => 'Si';

  @override
  String get eventSubShort => 'Cambio';

  @override
  String get matchSingle => 'Partido';

  @override
  String get settings => 'Axustes';

  @override
  String get navHome => 'Inicio';

  @override
  String get clubNamePrompt => 'Introduza o nome do club';

  @override
  String get clubNameHint => 'Nome oficial do club';

  @override
  String get clubNameHelp =>
      'Usarémolo para identificar o teu club e filtrar partidos e equipos. Poderás cambialo en Axustes.';

  @override
  String get clubNameContinue => 'Continuar';

  @override
  String get club => 'Club';

  @override
  String get clubNameMin => 'Escribe polo menos 2 caracteres';

  @override
  String get clubCrest => 'Escudo';

  @override
  String get clubCrestPick => 'Escoller escudo';

  @override
  String get clubCrestChange => 'Cambiar escudo';

  @override
  String get clubCrestRemove => 'Quitar escudo';

  @override
  String get clubCrestError => 'Non se puido cargar a imaxe';

  @override
  String get homeSubtitle => 'O teu equipo, na banda';

  @override
  String get appearance => 'Aparencia';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get noMatchesYet => 'Aínda non hai partidos.';

  @override
  String get noPendingMatch => 'Non hai ningún partido pendente.';

  @override
  String get chooseTeam => 'Escoller equipo';

  @override
  String get playerSheet => 'Ficha do xogador';

  @override
  String get statCalled => 'Convocatorias';

  @override
  String get statStarts => 'Titularidades';

  @override
  String get statMinutes => 'Minutos';

  @override
  String get statAverage => 'Media min.';

  @override
  String get statReds => 'Vermellas';

  @override
  String get matchByMatch => 'Partido a partido';

  @override
  String get noPlayerMatches =>
      'Aínda non foi convocado en ningún partido rematado.';

  @override
  String get playedAsStarter => 'Titular';

  @override
  String get playedAsSub => 'Suplente';

  @override
  String playerExistsInTeam(Object name, Object team) {
    return '$name xa está dado de alta no equipo $team';
  }

  @override
  String importOtherTeam(Object name, Object team) {
    return '$name: xa está no equipo $team, non se importa';
  }

  @override
  String importOmittedOtherTeams(Object count) {
    return 'Omitíronse $count xogadores que xa están noutros equipos.';
  }

  @override
  String get actaPlayersOtherTeams =>
      'Non se pode importar a acta: hai xogadores que xa están dados de alta noutro equipo. Corrixe a acta ou dá de baixa antes eses xogadores no outro equipo.';

  @override
  String get teamsNoPermission =>
      'O teu perfil de adestrador non permite crear nin editar equipos. Pídello ao coordinador do club.';

  @override
  String get birthDate => 'Data de nacemento';

  @override
  String get clearBirthDate => 'Quitar data';

  @override
  String get playerCode => 'Código de xogador';

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldTeam => 'Equipo';

  @override
  String get fieldAge => 'Idade';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String ageYears(Object years) {
    return '$years anos';
  }

  @override
  String get compCompetition => 'Competición';

  @override
  String get compGroup => 'Nome do grupo';

  @override
  String get compTeam => 'Nome do equipo';

  @override
  String get compPoints => 'Puntos do equipo';

  @override
  String get sheetSeason => 'Tempada';

  @override
  String get sheetMatches => 'Partidos';

  @override
  String get sheetGoals => 'Goles';

  @override
  String get sheetCards => 'Tarxetas';

  @override
  String get sheetCalled => 'Convocados';

  @override
  String get sheetStarter => 'Titular';

  @override
  String get sheetSub => 'Suplente';

  @override
  String get sheetPlayed => 'Xogados';

  @override
  String get sheetTotalGoals => 'Total de goles';

  @override
  String get sheetGoalsAvg => 'Media de goles por partido';

  @override
  String get sheetYellow => 'Amarelas';

  @override
  String get sheetRed => 'Vermellas';

  @override
  String get sheetDoubleYellow => 'Dobre amarela';

  @override
  String get sheetAssists => 'Asistencias';

  @override
  String get sheetMinutesTotal => 'Minutos totais';

  @override
  String get sheetMinutesAvg => 'Media de minutos';

  @override
  String get sheetPhoto => 'Foto do xogador';

  @override
  String get importCalendar => 'Importar calendario';

  @override
  String get calendarHint =>
      'Carga o calendario completo (ligazón, ficheiro, foto ou texto copiado). Impórtanse todos os partidos do teu equipo, xogados (co seu resultado) e pendentes.';

  @override
  String get calendarUnreadable => 'Non se recoñece ningún partido no texto.';

  @override
  String get whichTeam => 'O teu equipo no calendario';

  @override
  String provisionalTime(Object time) {
    return 'Hora provisional: $time';
  }

  @override
  String calendarSkipped(Object loaded) {
    return 'Omítense $loaded xa cargados.';
  }

  @override
  String roundName(Object round) {
    return 'Xornada $round';
  }

  @override
  String get importFrom => 'Cargar desde';

  @override
  String get sourcePaste => 'Pegar';

  @override
  String get sourceFile => 'Ficheiro';

  @override
  String get sourceCamera => 'Foto';

  @override
  String get sourceGallery => 'Captura';

  @override
  String get sourceLink => 'Ligazón';

  @override
  String get linkTitle => 'Ligazón do calendario';

  @override
  String get linkLabel => 'Enderezo da páxina';

  @override
  String get linkLoad => 'Cargar';

  @override
  String get importReading => 'Lendo…';

  @override
  String get importErrEmptyClipboard => 'Non hai texto copiado.';

  @override
  String get importErrUnsupported =>
      'Non se sabe ler ese ficheiro. Usa texto, CSV, Excel ou unha imaxe (se é un PDF, fai unha captura).';

  @override
  String get importErrNoOcr => 'Ler fotos só funciona no móbil ou na tablet.';

  @override
  String get importErrNothing => 'Non se atopou texto.';

  @override
  String get importErrNetwork => 'Non se puido abrir a páxina.';

  @override
  String get sharedTitle => 'Importar o compartido';

  @override
  String get sharedKindRoster => 'Lista de xogadores';

  @override
  String get sharedKindCalendar => 'Calendario';

  @override
  String get sharedWhichTeam => 'En que equipo?';

  @override
  String get sharedNoTeams => 'Crea primeiro un equipo para poder importar.';

  @override
  String get sharedContinue => 'Continuar';

  @override
  String get pickTeamTitle => 'Cal é o teu equipo?';

  @override
  String get pickTeamHelp =>
      'Só se importarán os partidos dese equipo; o resto do calendario ignórase.';

  @override
  String pickTeamClub(Object club) {
    return 'Equipos de $club';
  }

  @override
  String get showAllTeams => 'Ver todos os equipos';

  @override
  String get changeTeam => 'Cambiar equipo';

  @override
  String get otherCalendar => 'Outro calendario';

  @override
  String calendarOfTeam(Object team) {
    return 'Calendario de $team';
  }

  @override
  String get noPendingMatches => 'Non hai partidos novos que importar.';

  @override
  String get importActa => 'Importar acta';

  @override
  String get actaHint =>
      'Carga a acta do partido: ligazón da federación, captura ou foto, ou texto copiado da páxina. Incorpóranse os minutos, goles e tarxetas do teu equipo.';

  @override
  String get actaLinkTitle => 'Ligazón da acta';

  @override
  String get actaUnreadable => 'Non se recoñece unha acta no cargado.';

  @override
  String actaOurTeam(Object team) {
    return 'O teu equipo: $team';
  }

  @override
  String get actaNotThisTeam => 'Non é este equipo';

  @override
  String get actaOther => 'Outra acta';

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
    return 'Minutos segundo os cambios da acta · $periods × $minutes min';
  }

  @override
  String actaRulesUnlisted(Object sub, Object periods, Object minutes) {
    return 'A acta non anota os cambios: titulares todo o partido e suplentes $sub min · $periods × $minutes min';
  }

  @override
  String actaNewPlayers(Object count, Object names) {
    return 'Daranse de alta $count xogadores que non están no plantel: $names';
  }

  @override
  String actaUnmatched(Object count) {
    return '$count datos da acta citan a xogadores que non se puideron identificar e omítense.';
  }

  @override
  String get actaCardsApprox =>
      'Cunha foto ou texto non se distingue a amarela da vermella: todas as tarxetas tómanse como amarelas.';

  @override
  String get actaPending =>
      'Acta cargada, pendente de gardar. Preme Gardar para aplicala ou Cancelar para descartala.';

  @override
  String get actaReplace =>
      'Este partido xa ten convocatoria ou minutos: substituiranse polos da acta.';

  @override
  String actaOtherDate(Object date) {
    return 'A data da acta ($date) non coincide coa do partido. Comproba que é a acta correcta.';
  }

  @override
  String get liveTabField => 'Campo';

  @override
  String get liveTabTimeline => 'Cronoloxía';

  @override
  String get liveMore => 'Máis';

  @override
  String get liveUndo => 'Desfacer';

  @override
  String get liveNoPlayers => 'Non hai xogadores dispoñibles.';

  @override
  String get liveBenchEmpty => 'Banquillo baleiro';

  @override
  String get liveStatGoalsFor => 'Goles a favor';

  @override
  String get liveStatGoalsAgainst => 'Goles en contra';

  @override
  String get liveStatYellow => 'Amarelas';

  @override
  String get liveStatRed => 'Vermellas';

  @override
  String get liveStatSubs => 'Cambios';

  @override
  String get liveStatInjuries => 'Lesións';

  @override
  String get liveStatsPlayerCol => 'XOGADOR';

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
      'MIN minutos xogados · G goles · A asistencias · TA tarxetas (V = expulsado) · LES lesións';

  @override
  String rosterMinutesMark(Object m) {
    return '$m\'';
  }

  @override
  String rosterFairShare(Object m) {
    return 'Reparto xusto: $m min por xogador';
  }

  @override
  String get rosterNoMinutesYet =>
      'Aínda non hai minutos xogados esta tempada.';

  @override
  String get rosterMarkInactive => 'Marcar como inactivo';

  @override
  String get rosterMarkActive => 'Marcar como activo';

  @override
  String rosterPlayerActions(Object name) {
    return 'Accións de $name';
  }

  @override
  String get rosterEmptyHint =>
      'Engade os teus xogadores un a un ou importa a lista de vez.';

  @override
  String get rosterMinutesLegend =>
      'A barra compara os minutos do xogador co reparto xusto do equipo.';

  @override
  String get teamsEmptyHint =>
      'Un equipo reúne os seus xogadores, partidos e estatísticas.';

  @override
  String get teamsSubtitle => 'Xestiona os equipos do teu club';

  @override
  String get teamsSearchHint => 'Buscar equipo ou categoría';

  @override
  String get teamsFilterAll => 'Todos';

  @override
  String get teamsNoMatch => 'Ningún equipo coincide cos filtros.';

  @override
  String get teamsNoCategory => 'Sen categoría';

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
      zero: 'Sen equipos',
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
      zero: 'Sen categorías',
    );
    return '$_temp0';
  }

  @override
  String teamsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count xogando agora',
      one: '1 xogando agora',
    );
    return '$_temp0';
  }

  @override
  String teamsRecordLabel(int w, int d, int l) {
    return 'Gañados $w, empatados $d, perdidos $l';
  }

  @override
  String teamPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count xogadores',
      one: '1 xogador',
      zero: 'Sen xogadores',
    );
    return '$_temp0';
  }

  @override
  String teamActions(Object name) {
    return 'Accións de $name';
  }

  @override
  String get teamFormSubtitle => 'Nome e categoría do equipo';

  @override
  String get teamFormDataTitle => 'Datos do equipo';

  @override
  String get teamFormHintName =>
      'Como lle chamas no club: Infantil A, Xuvenil B…';

  @override
  String get teamFormHintCategory =>
      'Marca o tipo de fútbol (7 ou 11) do equipo.';

  @override
  String get back => 'Volver';

  @override
  String get retry => 'Reintentar';

  @override
  String get teamsLoadError => 'Non se puideron cargar os equipos.';

  @override
  String get summaryFinalResult => 'Resultado final';

  @override
  String get setupDataTitle => 'Datos do partido';

  @override
  String get lineupTitle => 'Aliñación';

  @override
  String startersCount(Object count, Object max) {
    return '$count/$max titulares';
  }

  @override
  String get benchTitle => 'Banquillo';

  @override
  String get notCalledTitle => 'Sen convocar';

  @override
  String get lineupHint => 'Toca un suplente para poñelo no campo.';

  @override
  String lineupSwapPrompt(Object name) {
    return 'Escolle no campo a quen substitúe $name.';
  }

  @override
  String get lineupEmpty =>
      'Aínda non hai titulares. Toca un suplente para poñelo no campo.';

  @override
  String get sendToBench => 'Pasar ao banquillo';

  @override
  String get sendToField => 'Poñer no campo';

  @override
  String get changeNumber => 'Cambiar dorsal';

  @override
  String get removeFromCallup => 'Quitar da convocatoria';

  @override
  String get callUpPlayer => 'Convocar';

  @override
  String matchSettingsSummary(Object players, Object periods, Object minutes) {
    return '$players xogadores · $periods × $minutes min';
  }
}
