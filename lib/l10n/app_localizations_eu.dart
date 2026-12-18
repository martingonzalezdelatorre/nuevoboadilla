// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Basque (`eu`).
class AppLocalizationsEu extends AppLocalizations {
  AppLocalizationsEu([String locale = 'eu']) : super(locale);

  @override
  String get appTitle => 'Banquillo';

  @override
  String get teams => 'Taldeak';

  @override
  String get newTeam => 'Talde berria';

  @override
  String get editTeam => 'Editatu taldea';

  @override
  String get teamName => 'Taldearen izena';

  @override
  String get teamCategory => 'Kategoria';

  @override
  String get noTeams => 'Oraindik ez dago talderik. Sortu lehena.';

  @override
  String get roster => 'Plantilla';

  @override
  String get noPlayers => 'Talde honek ez du jokalaririk oraindik.';

  @override
  String get newPlayer => 'Jokalari berria';

  @override
  String get editPlayer => 'Editatu jokalaria';

  @override
  String get importPlayers => 'Inportatu zerrenda';

  @override
  String get importHint =>
      'Jokalari bat lerroko: ABIZENAK, IZENA. Dortsala aurrean jar dezakezu; bestela, lehen librea esleituko da. Kargatu zerrenda botoiekin edo idatzi hemen.';

  @override
  String importSkipped(Object name) {
    return '$name: badago jada, ez da inportatzen';
  }

  @override
  String importCount(Object count) {
    return 'Inportatu $count';
  }

  @override
  String get firstName => 'Izena';

  @override
  String get lastName => 'Abizenak';

  @override
  String get number => 'Dortsala';

  @override
  String get position => 'Posizioa (aukerakoa)';

  @override
  String get noPosition => 'Posiziorik gabe';

  @override
  String get active => 'Aktibo';

  @override
  String get inactive => 'Ez-aktibo';

  @override
  String get photo => 'Argazkia';

  @override
  String get choosePhoto => 'Aukeratu argazkia';

  @override
  String get removePhoto => 'Kendu argazkia';

  @override
  String get save => 'Gorde';

  @override
  String get cancel => 'Utzi';

  @override
  String get delete => 'Ezabatu';

  @override
  String get required => 'Derrigorrezko eremua';

  @override
  String get invalidNumber => 'Sartu 0 eta 99 arteko zenbaki bat';

  @override
  String duplicateNumber(Object number, Object player) {
    return '$number dortsala $player(e)k darabil jada';
  }

  @override
  String confirmDeletePlayer(Object name) {
    return '$name ezabatu? Bere historia galduko da.';
  }

  @override
  String confirmDeleteTeam(Object name) {
    return '$name taldea ezabatu plantilla osoarekin?';
  }

  @override
  String playersCount(Object count) {
    return '$count jokalari';
  }

  @override
  String get matches => 'Partidak';

  @override
  String get newMatch => 'Partida berria';

  @override
  String get prepareMatch => 'Prestatu partida';

  @override
  String get noMatches => 'Oraindik ez dago talde honen partidarik.';

  @override
  String get opponent => 'Arerioa';

  @override
  String get dateTime => 'Data eta ordua';

  @override
  String get home => 'Etxekoa';

  @override
  String get away => 'Kanpokoa';

  @override
  String get competition => 'Lehiaketa edo jardunaldia';

  @override
  String get matchSettings => 'Konfigurazioa';

  @override
  String get playersOnField => 'Jokalariak zelaian';

  @override
  String get numPeriods => 'Zati kopurua';

  @override
  String get periodMinutes => 'Minutuak zatiko';

  @override
  String get unlimitedSubs =>
      'Aldaketa mugagabeak, berriro sartzeko aukerarekin';

  @override
  String get callup => 'Deialdia';

  @override
  String calledCount(Object count, Object max) {
    return '$count/$max deituta';
  }

  @override
  String callupFull(Object max) {
    return 'Deialdi osoa: gehienez $max jokalari.';
  }

  @override
  String issueTooManyCalled(Object actual, Object needed) {
    return '$actual jokalari deitu dira eta gehienezkoa $needed da.';
  }

  @override
  String get starter => 'HASIERAKOA';

  @override
  String get substitute => 'ORDEZKOA';

  @override
  String get matchNumber => 'Partidako dortsala';

  @override
  String issueNotEnoughCalled(Object actual, Object needed) {
    return '$actual jokalari deitu dira eta gutxienez $needed behar dira.';
  }

  @override
  String issueStartersMismatch(Object actual, Object needed) {
    return '$actual hasierako jokalari daude eta $needed jokalarirekin jokatzen da.';
  }

  @override
  String issueDuplicateNumber(Object number, Object players) {
    return '$number dortsala errepikatuta: $players.';
  }

  @override
  String get setupReady => 'Partida hasteko prest';

  @override
  String get matchLocked => 'Partida hasi da jada: prestaketa ezin da editatu.';

  @override
  String get statusScheduled => 'Programatuta';

  @override
  String get statusInProgress => 'Jokoan';

  @override
  String get statusFinished => 'Amaituta';

  @override
  String confirmDeleteMatch(Object opponent) {
    return '$opponent aurkako partida ezabatu?';
  }

  @override
  String get noCandidates =>
      'Taldeak ez du jokalari aktiborik. Gehitu itzazu plantillan.';

  @override
  String get resetNumber => 'Erabili ohiko dortsala';

  @override
  String get liveStartMatch => 'Hasi partida';

  @override
  String get livePause => 'Gelditu';

  @override
  String get liveResume => 'Berrekin';

  @override
  String get liveEndPeriod => 'Amaitu zatia';

  @override
  String liveStartPeriod(Object n) {
    return 'Hasi $n. zatia';
  }

  @override
  String get liveEndMatch => 'Amaitu partida';

  @override
  String get confirmEndPeriod => 'Zatia amaitu? Ezin da desegin.';

  @override
  String get confirmEndMatchLive => 'Partida amaitu? Ezin da desegin.';

  @override
  String get confirm => 'Berretsi';

  @override
  String get zoneField => 'ZELAIAN';

  @override
  String get zoneBench => 'BANKUA';

  @override
  String get history => 'Historia';

  @override
  String get undoSub => 'Desegin aldaketa';

  @override
  String get noEvents => 'Oraindik ez dago gertaerarik.';

  @override
  String eventSub(Object out, Object inn) {
    return 'Irteten da $out · Sartzen da $inn';
  }

  @override
  String get editMinute => 'Editatu minutua';

  @override
  String get minute => 'Minutua';

  @override
  String periodLabel(Object n) {
    return '$n. zatia';
  }

  @override
  String get matchFinishedLabel => 'Partida amaituta';

  @override
  String minutesShort(Object m) {
    return '$m min';
  }

  @override
  String get pickIn => 'Aukeratu nor sartzen den';

  @override
  String get pickOut => 'Aukeratu nor irteten den';

  @override
  String selectedPlayer(Object name) {
    return 'Hautatuta: $name';
  }

  @override
  String get statePaused => 'GELDITUTA';

  @override
  String get stateBreak => 'ATSEDENALDIA';

  @override
  String get saveAndStart => 'Gorde eta hasi';

  @override
  String get sentOffLabel => 'Kanporatua';

  @override
  String get notStartedHint => 'Partida ez da oraindik hasi.';

  @override
  String get errSetupNotReady =>
      'Prestaketa ez dago prest: berrikusi hasierakoak eta deitutakoak.';

  @override
  String get errInvalidPhase => 'Ekintza hori ez dago eskuragarri orain.';

  @override
  String get errNotInProgress => 'Partida ez dago jokoan.';

  @override
  String get errPlayerNotOnField => 'Jokalari hori ez dago zelaian.';

  @override
  String get errPlayerNotAvailable =>
      'Jokalari hori ezin da sartu (kanporatua edo deitu gabea).';

  @override
  String get errReentry =>
      'Partida honetan, irteten den jokalaria ezin da berriro sartu.';

  @override
  String get errNothingToUndo => 'Ez dago desegiteko aldaketarik.';

  @override
  String get errUndoNotPossible => 'Aldaketa hau ezin da dagoeneko desegin.';

  @override
  String get errInvalidMinute =>
      'Minutu hori ez da baliozkoa aldaketa honetarako.';

  @override
  String get goalBtn => 'Gola';

  @override
  String get opponentGoalBtn => 'Arerioaren gola';

  @override
  String get ownGoalBtn => 'Autogola';

  @override
  String get cardBtn => 'Txartela';

  @override
  String get pickScorer => 'Nork sartu du?';

  @override
  String get pickAssist => 'Asistentzia (aukerakoa)';

  @override
  String get noAssist => 'Asistentziarik gabe';

  @override
  String get pickOwnGoal => 'Nork sartu du autogola?';

  @override
  String get pickCardType => 'Txartel mota';

  @override
  String get yellowCard => 'Horia';

  @override
  String get redCard => 'Gorria';

  @override
  String get pickCardPlayer => 'Nori?';

  @override
  String get secondYellowRed => 'Bigarren horia: kanporatua';

  @override
  String eventGoal(Object scorer) {
    return 'Gola: $scorer';
  }

  @override
  String eventGoalAssist(Object scorer, Object assist) {
    return 'Gola: $scorer (asist. $assist)';
  }

  @override
  String get eventOpponentGoal => 'Arerioaren gola';

  @override
  String eventOwnGoal(Object player) {
    return 'Autogola: $player';
  }

  @override
  String eventYellow(Object player) {
    return 'Horia: $player';
  }

  @override
  String eventRed(Object player) {
    return 'Gorria: $player';
  }

  @override
  String eventInjury(Object player) {
    return 'Lesioa: $player';
  }

  @override
  String get injuryBtn => 'Lesioa';

  @override
  String get pickInjuryPlayer => 'Nor lesionatu da?';

  @override
  String get confirmDeleteEvent => 'Gertaera hau ezabatu?';

  @override
  String get summary => 'Laburpena';

  @override
  String get viewSummary => 'Ikusi laburpena';

  @override
  String get result => 'Emaitza';

  @override
  String get scorers => 'Goleatzaileak';

  @override
  String get cardsTitle => 'Txartelak';

  @override
  String get timelineTitle => 'Denbora-lerroa';

  @override
  String get minutesTable => 'Minutuak jokalariko';

  @override
  String get noScorers => 'Aldeko golik gabe.';

  @override
  String get noCards => 'Txartelik gabe.';

  @override
  String get ownGoalShort => 'a.g.';

  @override
  String stintEnter(Object m) {
    return 'Sartzen da $m';
  }

  @override
  String stintExit(Object m) {
    return 'Irteten da $m';
  }

  @override
  String get stintOngoing => 'jokoan';

  @override
  String editMinutesOf(Object name) {
    return '$name(r)en minutuak';
  }

  @override
  String get stintEnterField => 'Sartzen da (min)';

  @override
  String get stintExitField => 'Irteten da (min)';

  @override
  String get addStint => 'Gehitu tartea';

  @override
  String get removeStint => 'Kendu tartea';

  @override
  String get tapToEditMinutes =>
      'Ukitu taulako jokalari bat bere minutuak zuzentzeko.';

  @override
  String get errInvalidStints =>
      'Minutu baliogabeak: irteerak sarreraren ondoren izan behar du, zati berean eta beste tarte batekin gainjarri gabe.';

  @override
  String totalMin(Object m) {
    return '$m min';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportImage => 'Irudia';

  @override
  String get exportCsv => 'Minutuen CSV';

  @override
  String savedTo(Object path) {
    return 'Hemen gorde da: $path';
  }

  @override
  String get savedGeneric => 'Fitxategia gorde edo partekatu da.';

  @override
  String exportError(Object error) {
    return 'Ezin izan da esportatu: $error';
  }

  @override
  String get statsExport => 'Esportatu estatistikak';

  @override
  String get exportCsvShort => 'CSV';

  @override
  String get exportJson => 'JSON';

  @override
  String get statsTitle => 'Estatistikak';

  @override
  String get seasonStats => 'Denboraldiko estatistikak';

  @override
  String get colPlayer => 'Jokalaria';

  @override
  String get colCalled => 'DP';

  @override
  String get colStarts => 'HP';

  @override
  String get colMinutes => 'Min';

  @override
  String get colAvg => 'Bat.';

  @override
  String get colGoals => 'G';

  @override
  String get colAssists => 'A';

  @override
  String get colYellow => 'Ho';

  @override
  String get colRed => 'Go';

  @override
  String get statsLegend =>
      'DP: deitutako partidak · HP: hasierako partidak · Min: minutu guztiak · Bat.: minutuak deitutako partidako · G: golak · A: asistentziak · Ho: horiak · Go: gorriak';

  @override
  String get noFinishedMatches => 'Oraindik ez dago amaitutako partidarik.';

  @override
  String finishedMatchesCount(Object count) {
    return '$count partida amaituta';
  }

  @override
  String get csvNumber => 'Dortsala';

  @override
  String get csvPlayer => 'Jokalaria';

  @override
  String get csvRole => 'Rola';

  @override
  String get csvStints => 'Tarteak';

  @override
  String get csvMinutes => 'Minutuak';

  @override
  String get csvGoals => 'Golak';

  @override
  String get csvAssists => 'Asistentziak';

  @override
  String get csvYellows => 'Horiak';

  @override
  String get csvRed => 'Gorria';

  @override
  String get yes => 'Bai';

  @override
  String get eventSubShort => 'Aldaketa';

  @override
  String get matchSingle => 'Partida';

  @override
  String get settings => 'Ezarpenak';

  @override
  String get navHome => 'Hasiera';

  @override
  String get clubNamePrompt => 'Sartu klubaren izena';

  @override
  String get clubNameHint => 'Klubaren izen ofiziala';

  @override
  String get clubNameHelp =>
      'Zure kluba identifikatzeko eta partidak eta taldeak iragazteko erabiliko dugu. Ezarpenetan alda dezakezu.';

  @override
  String get clubNameContinue => 'Jarraitu';

  @override
  String get club => 'Kluba';

  @override
  String get clubNameMin => 'Idatzi gutxienez 2 karaktere';

  @override
  String get clubCrest => 'Ezkutua';

  @override
  String get clubCrestPick => 'Aukeratu ezkutua';

  @override
  String get clubCrestChange => 'Aldatu ezkutua';

  @override
  String get clubCrestRemove => 'Kendu ezkutua';

  @override
  String get clubCrestError => 'Ezin izan da irudia kargatu';

  @override
  String get homeSubtitle => 'Zure taldea, zelai ertzean';

  @override
  String get appearance => 'Itxura';

  @override
  String get themeLight => 'Argia';

  @override
  String get themeDark => 'Iluna';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get noMatchesYet => 'Oraindik ez dago partidarik.';

  @override
  String get noPendingMatch => 'Ez dago partida pendienteko bat ere.';

  @override
  String get chooseTeam => 'Aukeratu taldea';

  @override
  String get playerSheet => 'Jokalariaren fitxa';

  @override
  String get statCalled => 'Deialdiak';

  @override
  String get statStarts => 'Hasierakotasunak';

  @override
  String get statMinutes => 'Minutuak';

  @override
  String get statAverage => 'Bat. min.';

  @override
  String get statReds => 'Gorriak';

  @override
  String get matchByMatch => 'Partidaz partida';

  @override
  String get noPlayerMatches =>
      'Oraindik ez dute deitu amaitutako partida batean ere.';

  @override
  String get playedAsStarter => 'Hasierakoa';

  @override
  String get playedAsSub => 'Ordezkoa';

  @override
  String playerExistsInTeam(Object name, Object team) {
    return '$name alta emanda dago jada $team taldean';
  }

  @override
  String importOtherTeam(Object name, Object team) {
    return '$name: $team taldean dago jada, ez da inportatzen';
  }

  @override
  String importOmittedOtherTeams(Object count) {
    return '$count jokalari saltatu dira, beste talde batzuetan daudelako jada.';
  }

  @override
  String get actaPlayersOtherTeams =>
      'Ezin da akta inportatu: badaude beste talde batean alta emanda dauden jokalariak. Zuzendu akta edo eman baja lehenik jokalari horiei beste taldean.';

  @override
  String get teamsNoPermission =>
      'Zure entrenatzaile-profilak ez du uzten taldeak sortzen edo editatzen. Eskatu klubaren koordinatzaileari.';

  @override
  String get birthDate => 'Jaiotza-data';

  @override
  String get clearBirthDate => 'Kendu data';

  @override
  String get playerCode => 'Jokalariaren kodea';

  @override
  String get fieldName => 'Izena';

  @override
  String get fieldTeam => 'Taldea';

  @override
  String get fieldAge => 'Adina';

  @override
  String get fieldCategory => 'Kategoria';

  @override
  String ageYears(Object years) {
    return '$years urte';
  }

  @override
  String get compCompetition => 'Lehiaketa';

  @override
  String get compGroup => 'Multzoaren izena';

  @override
  String get compTeam => 'Taldearen izena';

  @override
  String get compPoints => 'Taldearen puntuak';

  @override
  String get sheetSeason => 'Denboraldia';

  @override
  String get sheetMatches => 'Partidak';

  @override
  String get sheetGoals => 'Golak';

  @override
  String get sheetCards => 'Txartelak';

  @override
  String get sheetCalled => 'Deituak';

  @override
  String get sheetStarter => 'Hasierakoa';

  @override
  String get sheetSub => 'Ordezkoa';

  @override
  String get sheetPlayed => 'Jokatuak';

  @override
  String get sheetTotalGoals => 'Gol guztiak';

  @override
  String get sheetGoalsAvg => 'Golen batez bestekoa partidako';

  @override
  String get sheetYellow => 'Horiak';

  @override
  String get sheetRed => 'Gorriak';

  @override
  String get sheetDoubleYellow => 'Bi horiak';

  @override
  String get sheetAssists => 'Asistentziak';

  @override
  String get sheetMinutesTotal => 'Minutu guztiak';

  @override
  String get sheetMinutesAvg => 'Minutuen batez bestekoa';

  @override
  String get sheetPhoto => 'Jokalariaren argazkia';

  @override
  String get importCalendar => 'Inportatu egutegia';

  @override
  String get calendarHint =>
      'Kargatu egutegi osoa (esteka, fitxategia, argazkia edo kopiatutako testua). Zure taldearen partida guztiak inportatzen dira, jokatuak (emaitzarekin) eta pendienteak.';

  @override
  String get calendarUnreadable => 'Ez da partidarik ezagutzen testuan.';

  @override
  String get whichTeam => 'Zure taldea egutegian';

  @override
  String provisionalTime(Object time) {
    return 'Behin-behineko ordua: $time';
  }

  @override
  String calendarSkipped(Object loaded) {
    return '$loaded saltatu dira, kargatuta daudelako jada.';
  }

  @override
  String roundName(Object round) {
    return '$round. jardunaldia';
  }

  @override
  String get importFrom => 'Kargatu hemendik';

  @override
  String get sourcePaste => 'Itsatsi';

  @override
  String get sourceFile => 'Fitxategia';

  @override
  String get sourceCamera => 'Argazkia';

  @override
  String get sourceGallery => 'Pantaila-argazkia';

  @override
  String get sourceLink => 'Esteka';

  @override
  String get linkTitle => 'Egutegiaren esteka';

  @override
  String get linkLabel => 'Orriaren helbidea';

  @override
  String get linkLoad => 'Kargatu';

  @override
  String get importReading => 'Irakurtzen…';

  @override
  String get importErrEmptyClipboard => 'Ez dago kopiatutako testurik.';

  @override
  String get importErrUnsupported =>
      'Fitxategi hori ezin da irakurri. Erabili testua, CSV, Excel edo irudi bat (PDF bada, egin pantaila-argazki bat).';

  @override
  String get importErrNoOcr =>
      'Argazkiak irakurtzea mugikorrean edo tabletan soilik dabil.';

  @override
  String get importErrNothing => 'Ez da testurik aurkitu.';

  @override
  String get importErrNetwork => 'Ezin izan da orria ireki.';

  @override
  String get sharedTitle => 'Inportatu partekatutakoa';

  @override
  String get sharedKindRoster => 'Jokalarien zerrenda';

  @override
  String get sharedKindCalendar => 'Egutegia';

  @override
  String get sharedWhichTeam => 'Zein taldetan?';

  @override
  String get sharedNoTeams => 'Sortu lehenik talde bat inportatu ahal izateko.';

  @override
  String get sharedContinue => 'Jarraitu';

  @override
  String get pickTeamTitle => 'Zein da zure taldea?';

  @override
  String get pickTeamHelp =>
      'Talde horren partidak soilik inportatuko dira; egutegiaren gainerakoa baztertu egiten da.';

  @override
  String pickTeamClub(Object club) {
    return '$club klubaren taldeak';
  }

  @override
  String get showAllTeams => 'Ikusi talde guztiak';

  @override
  String get changeTeam => 'Aldatu taldea';

  @override
  String get otherCalendar => 'Beste egutegi bat';

  @override
  String calendarOfTeam(Object team) {
    return '$team taldearen egutegia';
  }

  @override
  String get noPendingMatches => 'Ez dago inportatzeko partida berririk.';

  @override
  String get importActa => 'Inportatu akta';

  @override
  String get actaHint =>
      'Kargatu partidaren akta: federazioaren esteka, pantaila-argazkia edo argazkia, edo orritik kopiatutako testua. Zure taldearen minutuak, golak eta txartelak gehitzen dira.';

  @override
  String get actaLinkTitle => 'Aktaren esteka';

  @override
  String get actaUnreadable => 'Ez da aktarik ezagutzen kargatutakoan.';

  @override
  String actaOurTeam(Object team) {
    return 'Zure taldea: $team';
  }

  @override
  String get actaNotThisTeam => 'Ez da talde hau';

  @override
  String get actaOther => 'Beste akta bat';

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
    return 'Minutuak aktako aldaketen arabera · $periods × $minutes min';
  }

  @override
  String actaRulesUnlisted(Object sub, Object periods, Object minutes) {
    return 'Aktak ez ditu aldaketak jasotzen: hasierakoak partida osoan eta ordezkoak $sub min · $periods × $minutes min';
  }

  @override
  String actaNewPlayers(Object count, Object names) {
    return 'Plantillan ez dauden $count jokalariri emango zaie alta: $names';
  }

  @override
  String actaUnmatched(Object count) {
    return 'Aktako $count datuk identifikatu ezin izan diren jokalariak aipatzen dituzte eta saltatu egiten dira.';
  }

  @override
  String get actaCardsApprox =>
      'Argazki edo testu batekin ez da bereizten horia eta gorria: txartel guztiak horitzat hartzen dira.';

  @override
  String get actaPending =>
      'Akta kargatuta, gordetzeko dago. Sakatu Gorde aplikatzeko edo Utzi baztertzeko.';

  @override
  String get actaReplace =>
      'Partida honek badu deialdia edo minutuak: aktakoekin ordezkatuko dira.';

  @override
  String actaOtherDate(Object date) {
    return 'Aktaren data ($date) ez dator bat partidarenarekin. Egiaztatu akta zuzena dela.';
  }

  @override
  String get liveTabField => 'Zelaia';

  @override
  String get liveTabTimeline => 'Kronologia';

  @override
  String get liveMore => 'Gehiago';

  @override
  String get liveUndo => 'Desegin';

  @override
  String get liveNoPlayers => 'Ez dago jokalaririk eskuragarri.';

  @override
  String get liveBenchEmpty => 'Bankua hutsik';

  @override
  String get liveStatGoalsFor => 'Aldeko golak';

  @override
  String get liveStatGoalsAgainst => 'Kontrako golak';

  @override
  String get liveStatYellow => 'Horiak';

  @override
  String get liveStatRed => 'Gorriak';

  @override
  String get liveStatSubs => 'Aldaketak';

  @override
  String get liveStatInjuries => 'Lesioak';

  @override
  String get liveStatsPlayerCol => 'JOKALARIA';

  @override
  String get liveStatsMinCol => 'MIN';

  @override
  String get liveStatsGoalsCol => 'G';

  @override
  String get liveStatsAssistsCol => 'A';

  @override
  String get liveStatsCardsCol => 'TX';

  @override
  String get liveStatsInjuriesCol => 'LES';

  @override
  String get liveStatsLegend =>
      'MIN jokatutako minutuak · G golak · A asistentziak · TX txartelak (R = kanporatua) · LES lesioak';

  @override
  String rosterMinutesMark(Object m) {
    return '$m\'';
  }

  @override
  String rosterFairShare(Object m) {
    return 'Banaketa bidezkoa: $m min jokalariko';
  }

  @override
  String get rosterNoMinutesYet =>
      'Oraindik ez dago jokatutako minuturik denboraldi honetan.';

  @override
  String get rosterMarkInactive => 'Markatu ez-aktibo gisa';

  @override
  String get rosterMarkActive => 'Markatu aktibo gisa';

  @override
  String rosterPlayerActions(Object name) {
    return '$name(r)en ekintzak';
  }

  @override
  String get rosterEmptyHint =>
      'Gehitu zure jokalariak banan-banan edo inportatu zerrenda batera.';

  @override
  String get rosterMinutesLegend =>
      'Barrak jokalariaren minutuak konparatzen ditu taldearen banaketa bidezkoarekin.';

  @override
  String get teamsEmptyHint =>
      'Talde batek bere jokalariak, partidak eta estatistikak biltzen ditu.';

  @override
  String get teamsSubtitle => 'Kudeatu zure klubaren taldeak';

  @override
  String get teamsSearchHint => 'Bilatu taldea edo kategoria';

  @override
  String get teamsFilterAll => 'Guztiak';

  @override
  String get teamsNoMatch => 'Ez dago iragazkiekin bat datorren talderik.';

  @override
  String get teamsNoCategory => 'Kategoriarik gabe';

  @override
  String teamsFootball(int n) {
    return '$n futbola';
  }

  @override
  String teamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count talde',
      one: 'Talde 1',
      zero: 'Talderik gabe',
    );
    return '$_temp0';
  }

  @override
  String teamsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategoria',
      one: 'Kategoria 1',
      zero: 'Kategoriarik gabe',
    );
    return '$_temp0';
  }

  @override
  String teamsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orain jokatzen',
      one: '1 orain jokatzen',
    );
    return '$_temp0';
  }

  @override
  String teamsRecordLabel(int w, int d, int l) {
    return 'Irabazitakoak $w, berdinduak $d, galdutakoak $l';
  }

  @override
  String teamPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jokalari',
      one: 'Jokalari 1',
      zero: 'Jokalaririk gabe',
    );
    return '$_temp0';
  }

  @override
  String teamActions(Object name) {
    return '$name(r)en ekintzak';
  }

  @override
  String get teamFormSubtitle => 'Taldearen izena eta kategoria';

  @override
  String get teamFormDataTitle => 'Taldearen datuak';

  @override
  String get teamFormHintName => 'Nola deitzen diozu klubean: Haur A, Gazte B…';

  @override
  String get teamFormHintCategory =>
      'Markatu taldearen futbol mota (7 edo 11).';

  @override
  String get back => 'Itzuli';

  @override
  String get retry => 'Saiatu berriro';

  @override
  String get teamsLoadError => 'Ezin izan dira taldeak kargatu.';

  @override
  String get summaryFinalResult => 'Azken emaitza';

  @override
  String get setupDataTitle => 'Partidaren datuak';

  @override
  String get lineupTitle => 'Alineazioa';

  @override
  String startersCount(Object count, Object max) {
    return '$count/$max hasierako';
  }

  @override
  String get benchTitle => 'Bankua';

  @override
  String get notCalledTitle => 'Deitu gabe';

  @override
  String get lineupHint => 'Ukitu ordezko bat zelaian jartzeko.';

  @override
  String lineupSwapPrompt(Object name) {
    return 'Aukeratu zelaian nor ordezkatzen duen $name(e)k.';
  }

  @override
  String get lineupEmpty =>
      'Oraindik ez dago hasierakorik. Ukitu ordezko bat zelaian jartzeko.';

  @override
  String get sendToBench => 'Pasatu bankura';

  @override
  String get sendToField => 'Jarri zelaian';

  @override
  String get changeNumber => 'Aldatu dortsala';

  @override
  String get removeFromCallup => 'Kendu deialditik';

  @override
  String get callUpPlayer => 'Deitu';

  @override
  String matchSettingsSummary(Object players, Object periods, Object minutes) {
    return '$players jokalari · $periods × $minutes min';
  }
}
