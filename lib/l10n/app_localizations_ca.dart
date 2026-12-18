// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'Banquillo';

  @override
  String get teams => 'Equips';

  @override
  String get newTeam => 'Nou equip';

  @override
  String get editTeam => 'Edita l\'equip';

  @override
  String get teamName => 'Nom de l\'equip';

  @override
  String get teamCategory => 'Categoria';

  @override
  String get noTeams => 'Encara no hi ha equips. Crea el primer.';

  @override
  String get roster => 'Plantilla';

  @override
  String get noPlayers => 'Aquest equip encara no té jugadors.';

  @override
  String get newPlayer => 'Nou jugador';

  @override
  String get editPlayer => 'Edita el jugador';

  @override
  String get importPlayers => 'Importa la llista';

  @override
  String get importHint =>
      'Un jugador per línia: COGNOMS, NOM. Pots posar el dorsal al davant; si no, s\'assigna el primer lliure. Carrega la llista amb els botons o escriu-la aquí.';

  @override
  String importSkipped(Object name) {
    return '$name: ja hi és, no s\'importa';
  }

  @override
  String importCount(Object count) {
    return 'Importa $count';
  }

  @override
  String get firstName => 'Nom';

  @override
  String get lastName => 'Cognoms';

  @override
  String get number => 'Dorsal';

  @override
  String get position => 'Posició (opcional)';

  @override
  String get noPosition => 'Sense posició';

  @override
  String get active => 'Actiu';

  @override
  String get inactive => 'Inactiu';

  @override
  String get photo => 'Foto';

  @override
  String get choosePhoto => 'Tria una foto';

  @override
  String get removePhoto => 'Treu la foto';

  @override
  String get save => 'Desa';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get delete => 'Esborra';

  @override
  String get required => 'Camp obligatori';

  @override
  String get invalidNumber => 'Introdueix un número entre 0 i 99';

  @override
  String duplicateNumber(Object number, Object player) {
    return 'El dorsal $number ja l\'utilitza $player';
  }

  @override
  String confirmDeletePlayer(Object name) {
    return 'Vols esborrar $name? Es perdrà el seu historial.';
  }

  @override
  String confirmDeleteTeam(Object name) {
    return 'Vols esborrar l\'equip $name amb tota la seva plantilla?';
  }

  @override
  String playersCount(Object count) {
    return '$count jugadors';
  }

  @override
  String get matches => 'Partits';

  @override
  String get newMatch => 'Nou partit';

  @override
  String get prepareMatch => 'Prepara el partit';

  @override
  String get noMatches => 'Encara no hi ha partits d\'aquest equip.';

  @override
  String get opponent => 'Rival';

  @override
  String get dateTime => 'Data i hora';

  @override
  String get home => 'Local';

  @override
  String get away => 'Visitant';

  @override
  String get competition => 'Competició o jornada';

  @override
  String get matchSettings => 'Configuració';

  @override
  String get playersOnField => 'Jugadors al camp';

  @override
  String get numPeriods => 'Nombre de parts';

  @override
  String get periodMinutes => 'Minuts per part';

  @override
  String get unlimitedSubs => 'Canvis il·limitats amb reentrada';

  @override
  String get callup => 'Convocatòria';

  @override
  String calledCount(Object count, Object max) {
    return '$count/$max convocats';
  }

  @override
  String callupFull(Object max) {
    return 'Convocatòria completa: màxim $max jugadors.';
  }

  @override
  String issueTooManyCalled(Object actual, Object needed) {
    return 'Hi ha $actual convocats i el màxim és $needed.';
  }

  @override
  String get starter => 'TITULAR';

  @override
  String get substitute => 'SUPLENT';

  @override
  String get matchNumber => 'Dorsal del partit';

  @override
  String issueNotEnoughCalled(Object actual, Object needed) {
    return 'Hi ha $actual convocats i en calen almenys $needed.';
  }

  @override
  String issueStartersMismatch(Object actual, Object needed) {
    return 'Hi ha $actual titulars i es juga amb $needed.';
  }

  @override
  String issueDuplicateNumber(Object number, Object players) {
    return 'Dorsal $number repetit: $players.';
  }

  @override
  String get setupReady => 'Partit a punt per començar';

  @override
  String get matchLocked =>
      'Aquest partit ja ha començat: la preparació no es pot editar.';

  @override
  String get statusScheduled => 'Programat';

  @override
  String get statusInProgress => 'En joc';

  @override
  String get statusFinished => 'Acabat';

  @override
  String confirmDeleteMatch(Object opponent) {
    return 'Vols esborrar el partit contra $opponent?';
  }

  @override
  String get noCandidates =>
      'L\'equip no té jugadors actius. Afegeix-los a la plantilla.';

  @override
  String get resetNumber => 'Usa el dorsal habitual';

  @override
  String get liveStartMatch => 'Comença el partit';

  @override
  String get livePause => 'Pausa';

  @override
  String get liveResume => 'Represa';

  @override
  String get liveEndPeriod => 'Acaba la part';

  @override
  String liveStartPeriod(Object n) {
    return 'Comença la ${n}a part';
  }

  @override
  String get liveEndMatch => 'Acaba el partit';

  @override
  String get confirmEndPeriod => 'Vols acabar la part? No es pot desfer.';

  @override
  String get confirmEndMatchLive => 'Vols acabar el partit? No es pot desfer.';

  @override
  String get confirm => 'Confirma';

  @override
  String get zoneField => 'AL CAMP';

  @override
  String get zoneBench => 'BANQUETA';

  @override
  String get history => 'Historial';

  @override
  String get undoSub => 'Desfés el canvi';

  @override
  String get noEvents => 'Encara no hi ha esdeveniments.';

  @override
  String eventSub(Object out, Object inn) {
    return 'Surt $out · Entra $inn';
  }

  @override
  String get editMinute => 'Edita el minut';

  @override
  String get minute => 'Minut';

  @override
  String periodLabel(Object n) {
    return '${n}a part';
  }

  @override
  String get matchFinishedLabel => 'Partit acabat';

  @override
  String minutesShort(Object m) {
    return '$m min';
  }

  @override
  String get pickIn => 'Tria qui entra';

  @override
  String get pickOut => 'Tria qui surt';

  @override
  String selectedPlayer(Object name) {
    return 'Seleccionat: $name';
  }

  @override
  String get statePaused => 'EN PAUSA';

  @override
  String get stateBreak => 'DESCANS';

  @override
  String get saveAndStart => 'Desa i comença';

  @override
  String get sentOffLabel => 'Expulsat';

  @override
  String get notStartedHint => 'El partit encara no ha començat.';

  @override
  String get errSetupNotReady =>
      'La preparació no està a punt: revisa titulars i convocats.';

  @override
  String get errInvalidPhase => 'Aquesta acció no està disponible ara.';

  @override
  String get errNotInProgress => 'El partit no està en joc.';

  @override
  String get errPlayerNotOnField => 'Aquest jugador no és al camp.';

  @override
  String get errPlayerNotAvailable =>
      'Aquest jugador no pot entrar (expulsat o no convocat).';

  @override
  String get errReentry =>
      'En aquest partit un jugador que surt no pot tornar a entrar.';

  @override
  String get errNothingToUndo => 'No hi ha canvis per desfer.';

  @override
  String get errUndoNotPossible => 'Aquest canvi ja no es pot desfer.';

  @override
  String get errInvalidMinute => 'Aquest minut no és vàlid per a aquest canvi.';

  @override
  String get goalBtn => 'Gol';

  @override
  String get opponentGoalBtn => 'Gol rival';

  @override
  String get ownGoalBtn => 'Gol en pròpia';

  @override
  String get cardBtn => 'Targeta';

  @override
  String get pickScorer => 'Qui ha marcat?';

  @override
  String get pickAssist => 'Assistència (opcional)';

  @override
  String get noAssist => 'Sense assistència';

  @override
  String get pickOwnGoal => 'Qui ha marcat en pròpia porteria?';

  @override
  String get pickCardType => 'Tipus de targeta';

  @override
  String get yellowCard => 'Groga';

  @override
  String get redCard => 'Vermella';

  @override
  String get pickCardPlayer => 'A qui?';

  @override
  String get secondYellowRed => 'Segona groga: expulsat';

  @override
  String eventGoal(Object scorer) {
    return 'Gol: $scorer';
  }

  @override
  String eventGoalAssist(Object scorer, Object assist) {
    return 'Gol: $scorer (assist. $assist)';
  }

  @override
  String get eventOpponentGoal => 'Gol del rival';

  @override
  String eventOwnGoal(Object player) {
    return 'Gol en pròpia: $player';
  }

  @override
  String eventYellow(Object player) {
    return 'Groga: $player';
  }

  @override
  String eventRed(Object player) {
    return 'Vermella: $player';
  }

  @override
  String eventInjury(Object player) {
    return 'Lesió: $player';
  }

  @override
  String get injuryBtn => 'Lesió';

  @override
  String get pickInjuryPlayer => 'Qui s\'ha lesionat?';

  @override
  String get confirmDeleteEvent => 'Vols esborrar aquest esdeveniment?';

  @override
  String get summary => 'Resum';

  @override
  String get viewSummary => 'Veure el resum';

  @override
  String get result => 'Resultat';

  @override
  String get scorers => 'Golejadors';

  @override
  String get cardsTitle => 'Targetes';

  @override
  String get timelineTitle => 'Línia de temps';

  @override
  String get minutesTable => 'Minuts per jugador';

  @override
  String get noScorers => 'Sense gols a favor.';

  @override
  String get noCards => 'Sense targetes.';

  @override
  String get ownGoalShort => 'g.p.';

  @override
  String stintEnter(Object m) {
    return 'Entra $m';
  }

  @override
  String stintExit(Object m) {
    return 'Surt $m';
  }

  @override
  String get stintOngoing => 'en joc';

  @override
  String editMinutesOf(Object name) {
    return 'Minuts de $name';
  }

  @override
  String get stintEnterField => 'Entra (min)';

  @override
  String get stintExitField => 'Surt (min)';

  @override
  String get addStint => 'Afegeix tram';

  @override
  String get removeStint => 'Treu el tram';

  @override
  String get tapToEditMinutes =>
      'Toca un jugador de la taula per corregir-ne els minuts.';

  @override
  String get errInvalidStints =>
      'Minuts no vàlids: la sortida ha de ser posterior a l\'entrada, dins de la mateixa part i sense encavalcar-se amb un altre tram.';

  @override
  String totalMin(Object m) {
    return '$m min';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportImage => 'Imatge';

  @override
  String get exportCsv => 'CSV de minuts';

  @override
  String savedTo(Object path) {
    return 'Desat a $path';
  }

  @override
  String get savedGeneric => 'Fitxer desat o compartit.';

  @override
  String exportError(Object error) {
    return 'No s\'ha pogut exportar: $error';
  }

  @override
  String get statsExport => 'Exporta les estadístiques';

  @override
  String get exportCsvShort => 'CSV';

  @override
  String get exportJson => 'JSON';

  @override
  String get statsTitle => 'Estadístiques';

  @override
  String get seasonStats => 'Estadístiques de la temporada';

  @override
  String get colPlayer => 'Jugador';

  @override
  String get colCalled => 'PC';

  @override
  String get colStarts => 'PT';

  @override
  String get colMinutes => 'Min';

  @override
  String get colAvg => 'Mitjana';

  @override
  String get colGoals => 'G';

  @override
  String get colAssists => 'A';

  @override
  String get colYellow => 'Gr';

  @override
  String get colRed => 'V';

  @override
  String get statsLegend =>
      'PC: partits convocat · PT: titularitats · Min: minuts totals · Mitjana: minuts per partit convocat · G: gols · A: assistències · Gr: grogues · V: vermelles';

  @override
  String get noFinishedMatches => 'Encara no hi ha partits acabats.';

  @override
  String finishedMatchesCount(Object count) {
    return '$count partits acabats';
  }

  @override
  String get csvNumber => 'Dorsal';

  @override
  String get csvPlayer => 'Jugador';

  @override
  String get csvRole => 'Rol';

  @override
  String get csvStints => 'Trams';

  @override
  String get csvMinutes => 'Minuts';

  @override
  String get csvGoals => 'Gols';

  @override
  String get csvAssists => 'Assistències';

  @override
  String get csvYellows => 'Grogues';

  @override
  String get csvRed => 'Vermella';

  @override
  String get yes => 'Sí';

  @override
  String get eventSubShort => 'Canvi';

  @override
  String get matchSingle => 'Partit';

  @override
  String get settings => 'Configuració';

  @override
  String get navHome => 'Inici';

  @override
  String get clubNamePrompt => 'Introdueix el nom del club';

  @override
  String get clubNameHint => 'Nom oficial del club';

  @override
  String get clubNameHelp =>
      'L\'usarem per identificar el teu club i filtrar partits i equips. Podràs canviar-lo a Configuració.';

  @override
  String get clubNameContinue => 'Continua';

  @override
  String get club => 'Club';

  @override
  String get clubNameMin => 'Escriu almenys 2 caràcters';

  @override
  String get clubCrest => 'Escut';

  @override
  String get clubCrestPick => 'Tria l\'escut';

  @override
  String get clubCrestChange => 'Canvia l\'escut';

  @override
  String get clubCrestRemove => 'Treu l\'escut';

  @override
  String get clubCrestError => 'No s\'ha pogut carregar la imatge';

  @override
  String get homeSubtitle => 'El teu equip, a la banda';

  @override
  String get appearance => 'Aparença';

  @override
  String get themeLight => 'Clar';

  @override
  String get themeDark => 'Fosc';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get noMatchesYet => 'Encara no hi ha partits.';

  @override
  String get noPendingMatch => 'No hi ha cap partit pendent.';

  @override
  String get chooseTeam => 'Tria l\'equip';

  @override
  String get playerSheet => 'Fitxa del jugador';

  @override
  String get statCalled => 'Convocatòries';

  @override
  String get statStarts => 'Titularitats';

  @override
  String get statMinutes => 'Minuts';

  @override
  String get statAverage => 'Mitjana min.';

  @override
  String get statReds => 'Vermelles';

  @override
  String get matchByMatch => 'Partit a partit';

  @override
  String get noPlayerMatches =>
      'Encara no ha estat convocat en cap partit acabat.';

  @override
  String get playedAsStarter => 'Titular';

  @override
  String get playedAsSub => 'Suplent';

  @override
  String playerExistsInTeam(Object name, Object team) {
    return '$name ja està donat d\'alta a l\'equip $team';
  }

  @override
  String importOtherTeam(Object name, Object team) {
    return '$name: ja és a l\'equip $team, no s\'importa';
  }

  @override
  String importOmittedOtherTeams(Object count) {
    return 'S\'han omès $count jugadors que ja són en altres equips.';
  }

  @override
  String get actaPlayersOtherTeams =>
      'No es pot importar l\'acta: hi ha jugadors que ja estan donats d\'alta en un altre equip. Corregeix l\'acta o dona de baixa abans aquests jugadors a l\'altre equip.';

  @override
  String get teamsNoPermission =>
      'El teu perfil d\'entrenador no permet crear ni editar equips. Demana-ho al coordinador del club.';

  @override
  String get birthDate => 'Data de naixement';

  @override
  String get clearBirthDate => 'Treu la data';

  @override
  String get playerCode => 'Codi de jugador';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldTeam => 'Equip';

  @override
  String get fieldAge => 'Edat';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String ageYears(Object years) {
    return '$years anys';
  }

  @override
  String get compCompetition => 'Competició';

  @override
  String get compGroup => 'Nom del grup';

  @override
  String get compTeam => 'Nom de l\'equip';

  @override
  String get compPoints => 'Punts de l\'equip';

  @override
  String get sheetSeason => 'Temporada';

  @override
  String get sheetMatches => 'Partits';

  @override
  String get sheetGoals => 'Gols';

  @override
  String get sheetCards => 'Targetes';

  @override
  String get sheetCalled => 'Convocats';

  @override
  String get sheetStarter => 'Titular';

  @override
  String get sheetSub => 'Suplent';

  @override
  String get sheetPlayed => 'Jugats';

  @override
  String get sheetTotalGoals => 'Total de gols';

  @override
  String get sheetGoalsAvg => 'Mitjana de gols per partit';

  @override
  String get sheetYellow => 'Grogues';

  @override
  String get sheetRed => 'Vermelles';

  @override
  String get sheetDoubleYellow => 'Doble groga';

  @override
  String get sheetAssists => 'Assistències';

  @override
  String get sheetMinutesTotal => 'Minuts totals';

  @override
  String get sheetMinutesAvg => 'Mitjana de minuts';

  @override
  String get sheetPhoto => 'Foto del jugador';

  @override
  String get importCalendar => 'Importa el calendari';

  @override
  String get calendarHint =>
      'Carrega el calendari complet (enllaç, fitxer, foto o text copiat). S\'importen tots els partits del teu equip, jugats (amb el resultat) i pendents.';

  @override
  String get calendarUnreadable => 'No es reconeix cap partit al text.';

  @override
  String get whichTeam => 'El teu equip al calendari';

  @override
  String provisionalTime(Object time) {
    return 'Hora provisional: $time';
  }

  @override
  String calendarSkipped(Object loaded) {
    return 'S\'ometen $loaded ja carregats.';
  }

  @override
  String roundName(Object round) {
    return 'Jornada $round';
  }

  @override
  String get importFrom => 'Carrega des de';

  @override
  String get sourcePaste => 'Enganxa';

  @override
  String get sourceFile => 'Fitxer';

  @override
  String get sourceCamera => 'Foto';

  @override
  String get sourceGallery => 'Captura';

  @override
  String get sourceLink => 'Enllaç';

  @override
  String get linkTitle => 'Enllaç del calendari';

  @override
  String get linkLabel => 'Adreça de la pàgina';

  @override
  String get linkLoad => 'Carrega';

  @override
  String get importReading => 'Llegint…';

  @override
  String get importErrEmptyClipboard => 'No hi ha text copiat.';

  @override
  String get importErrUnsupported =>
      'No se sap llegir aquest fitxer. Usa text, CSV, Excel o una imatge (si és un PDF, fes una captura).';

  @override
  String get importErrNoOcr =>
      'Llegir fotos només funciona al mòbil o a la tauleta.';

  @override
  String get importErrNothing => 'No s\'ha trobat text.';

  @override
  String get importErrNetwork => 'No s\'ha pogut obrir la pàgina.';

  @override
  String get sharedTitle => 'Importa el contingut compartit';

  @override
  String get sharedKindRoster => 'Llista de jugadors';

  @override
  String get sharedKindCalendar => 'Calendari';

  @override
  String get sharedWhichTeam => 'A quin equip?';

  @override
  String get sharedNoTeams => 'Crea primer un equip per poder importar.';

  @override
  String get sharedContinue => 'Continua';

  @override
  String get pickTeamTitle => 'Quin és el teu equip?';

  @override
  String get pickTeamHelp =>
      'Només s\'importaran els partits d\'aquest equip; la resta del calendari s\'ignora.';

  @override
  String pickTeamClub(Object club) {
    return 'Equips de $club';
  }

  @override
  String get showAllTeams => 'Veure tots els equips';

  @override
  String get changeTeam => 'Canvia d\'equip';

  @override
  String get otherCalendar => 'Un altre calendari';

  @override
  String calendarOfTeam(Object team) {
    return 'Calendari de $team';
  }

  @override
  String get noPendingMatches => 'No hi ha partits nous per importar.';

  @override
  String get importActa => 'Importa l\'acta';

  @override
  String get actaHint =>
      'Carrega l\'acta del partit: enllaç de la federació, captura o foto, o text copiat de la pàgina. S\'hi incorporen els minuts, gols i targetes del teu equip.';

  @override
  String get actaLinkTitle => 'Enllaç de l\'acta';

  @override
  String get actaUnreadable =>
      'No es reconeix cap acta en el que s\'ha carregat.';

  @override
  String actaOurTeam(Object team) {
    return 'El teu equip: $team';
  }

  @override
  String get actaNotThisTeam => 'No és aquest equip';

  @override
  String get actaOther => 'Una altra acta';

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
    return 'Minuts segons els canvis de l\'acta · $periods × $minutes min';
  }

  @override
  String actaRulesUnlisted(Object sub, Object periods, Object minutes) {
    return 'L\'acta no anota els canvis: titulars tot el partit i suplents $sub min · $periods × $minutes min';
  }

  @override
  String actaNewPlayers(Object count, Object names) {
    return 'Es donaran d\'alta $count jugadors que no són a la plantilla: $names';
  }

  @override
  String actaUnmatched(Object count) {
    return '$count dades de l\'acta citen jugadors que no s\'han pogut identificar i s\'ometen.';
  }

  @override
  String get actaCardsApprox =>
      'Amb una foto o text no es distingeix la groga de la vermella: totes les targetes es consideren grogues.';

  @override
  String get actaPending =>
      'Acta carregada, pendent de desar. Prem Desa per aplicar-la o Cancel·la per descartar-la.';

  @override
  String get actaReplace =>
      'Aquest partit ja té convocatòria o minuts: se substituiran pels de l\'acta.';

  @override
  String actaOtherDate(Object date) {
    return 'La data de l\'acta ($date) no coincideix amb la del partit. Comprova que és l\'acta correcta.';
  }

  @override
  String get liveTabField => 'Camp';

  @override
  String get liveTabTimeline => 'Cronologia';

  @override
  String get liveMore => 'Més';

  @override
  String get liveUndo => 'Desfés';

  @override
  String get liveNoPlayers => 'No hi ha jugadors disponibles.';

  @override
  String get liveBenchEmpty => 'Banqueta buida';

  @override
  String get liveStatGoalsFor => 'Gols a favor';

  @override
  String get liveStatGoalsAgainst => 'Gols en contra';

  @override
  String get liveStatYellow => 'Grogues';

  @override
  String get liveStatRed => 'Vermelles';

  @override
  String get liveStatSubs => 'Canvis';

  @override
  String get liveStatInjuries => 'Lesions';

  @override
  String get liveStatsPlayerCol => 'JUGADOR';

  @override
  String get liveStatsMinCol => 'MIN';

  @override
  String get liveStatsGoalsCol => 'G';

  @override
  String get liveStatsAssistsCol => 'A';

  @override
  String get liveStatsCardsCol => 'TG';

  @override
  String get liveStatsInjuriesCol => 'LES';

  @override
  String get liveStatsLegend =>
      'MIN minuts jugats · G gols · A assistències · TG targetes (V = expulsat) · LES lesions';

  @override
  String rosterMinutesMark(Object m) {
    return '$m\'';
  }

  @override
  String rosterFairShare(Object m) {
    return 'Repartiment just: $m min per jugador';
  }

  @override
  String get rosterNoMinutesYet =>
      'Encara no hi ha minuts jugats aquesta temporada.';

  @override
  String get rosterMarkInactive => 'Marca com a inactiu';

  @override
  String get rosterMarkActive => 'Marca com a actiu';

  @override
  String rosterPlayerActions(Object name) {
    return 'Accions de $name';
  }

  @override
  String get rosterEmptyHint =>
      'Afegeix els teus jugadors un a un o importa la llista d\'un cop.';

  @override
  String get rosterMinutesLegend =>
      'La barra compara els minuts del jugador amb el repartiment just de l\'equip.';

  @override
  String get teamsEmptyHint =>
      'Un equip reuneix els seus jugadors, partits i estadístiques.';

  @override
  String get teamsSubtitle => 'Gestiona els equips del teu club';

  @override
  String get teamsSearchHint => 'Cerca equip o categoria';

  @override
  String get teamsFilterAll => 'Tots';

  @override
  String get teamsNoMatch => 'Cap equip coincideix amb els filtres.';

  @override
  String get teamsNoCategory => 'Sense categoria';

  @override
  String teamsFootball(int n) {
    return 'Futbol $n';
  }

  @override
  String teamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count equips',
      one: '1 equip',
      zero: 'Sense equips',
    );
    return '$_temp0';
  }

  @override
  String teamsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 categoria',
      zero: 'Sense categories',
    );
    return '$_temp0';
  }

  @override
  String teamsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugant ara',
      one: '1 jugant ara',
    );
    return '$_temp0';
  }

  @override
  String teamsRecordLabel(int w, int d, int l) {
    return 'Guanyats $w, empatats $d, perduts $l';
  }

  @override
  String teamPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadors',
      one: '1 jugador',
      zero: 'Sense jugadors',
    );
    return '$_temp0';
  }

  @override
  String teamActions(Object name) {
    return 'Accions de $name';
  }

  @override
  String get teamFormSubtitle => 'Nom i categoria de l\'equip';

  @override
  String get teamFormDataTitle => 'Dades de l\'equip';

  @override
  String get teamFormHintName =>
      'Com l\'anomenes al club: Infantil A, Juvenil B…';

  @override
  String get teamFormHintCategory =>
      'Marca el tipus de futbol (7 o 11) de l\'equip.';

  @override
  String get back => 'Enrere';

  @override
  String get retry => 'Torna-ho a provar';

  @override
  String get teamsLoadError => 'No s\'han pogut carregar els equips.';

  @override
  String get summaryFinalResult => 'Resultat final';

  @override
  String get setupDataTitle => 'Dades del partit';

  @override
  String get lineupTitle => 'Alineació';

  @override
  String startersCount(Object count, Object max) {
    return '$count/$max titulars';
  }

  @override
  String get benchTitle => 'Banqueta';

  @override
  String get notCalledTitle => 'Sense convocar';

  @override
  String get lineupHint => 'Toca un suplent per posar-lo al camp.';

  @override
  String lineupSwapPrompt(Object name) {
    return 'Tria al camp a qui substitueix $name.';
  }

  @override
  String get lineupEmpty =>
      'Encara no hi ha titulars. Toca un suplent per posar-lo al camp.';

  @override
  String get sendToBench => 'Passa a la banqueta';

  @override
  String get sendToField => 'Posa al camp';

  @override
  String get changeNumber => 'Canvia el dorsal';

  @override
  String get removeFromCallup => 'Treu de la convocatòria';

  @override
  String get callUpPlayer => 'Convoca';

  @override
  String matchSettingsSummary(Object players, Object periods, Object minutes) {
    return '$players jugadors · $periods × $minutes min';
  }
}
