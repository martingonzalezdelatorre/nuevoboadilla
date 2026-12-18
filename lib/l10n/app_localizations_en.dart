// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Banquillo';

  @override
  String get teams => 'Teams';

  @override
  String get newTeam => 'New team';

  @override
  String get editTeam => 'Edit team';

  @override
  String get teamName => 'Team name';

  @override
  String get teamCategory => 'Category';

  @override
  String get noTeams => 'No teams yet. Create the first one.';

  @override
  String get roster => 'Squad';

  @override
  String get noPlayers => 'This team has no players yet.';

  @override
  String get newPlayer => 'New player';

  @override
  String get editPlayer => 'Edit player';

  @override
  String get importPlayers => 'Import list';

  @override
  String get importHint =>
      'One player per line: SURNAME, FIRST NAME. You can put the shirt number first; otherwise the first free one is assigned. Load the list with the buttons or type it here.';

  @override
  String importSkipped(Object name) {
    return '$name: already exists, not imported';
  }

  @override
  String importCount(Object count) {
    return 'Import $count';
  }

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Surname';

  @override
  String get number => 'Shirt number';

  @override
  String get position => 'Position (optional)';

  @override
  String get noPosition => 'No position';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get photo => 'Photo';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get required => 'Required field';

  @override
  String get invalidNumber => 'Enter a number between 0 and 99';

  @override
  String duplicateNumber(Object number, Object player) {
    return 'Shirt number $number is already used by $player';
  }

  @override
  String confirmDeletePlayer(Object name) {
    return 'Delete $name? Their history will be lost.';
  }

  @override
  String confirmDeleteTeam(Object name) {
    return 'Delete the team $name and its entire squad?';
  }

  @override
  String playersCount(Object count) {
    return '$count players';
  }

  @override
  String get matches => 'Matches';

  @override
  String get newMatch => 'New match';

  @override
  String get prepareMatch => 'Prepare match';

  @override
  String get noMatches => 'No matches for this team yet.';

  @override
  String get opponent => 'Opponent';

  @override
  String get dateTime => 'Date and time';

  @override
  String get home => 'Home';

  @override
  String get away => 'Away';

  @override
  String get competition => 'Competition or matchday';

  @override
  String get matchSettings => 'Settings';

  @override
  String get playersOnField => 'Players on the pitch';

  @override
  String get numPeriods => 'Number of periods';

  @override
  String get periodMinutes => 'Minutes per period';

  @override
  String get unlimitedSubs => 'Unlimited substitutions with re-entry';

  @override
  String get callup => 'Matchday squad';

  @override
  String calledCount(Object count, Object max) {
    return '$count/$max selected';
  }

  @override
  String callupFull(Object max) {
    return 'Squad full: maximum $max players.';
  }

  @override
  String issueTooManyCalled(Object actual, Object needed) {
    return '$actual players selected and the maximum is $needed.';
  }

  @override
  String get starter => 'STARTER';

  @override
  String get substitute => 'SUB';

  @override
  String get matchNumber => 'Match shirt number';

  @override
  String issueNotEnoughCalled(Object actual, Object needed) {
    return '$actual players selected and at least $needed are needed.';
  }

  @override
  String issueStartersMismatch(Object actual, Object needed) {
    return 'There are $actual starters but the match is played with $needed.';
  }

  @override
  String issueDuplicateNumber(Object number, Object players) {
    return 'Shirt number $number repeated: $players.';
  }

  @override
  String get setupReady => 'Match ready to start';

  @override
  String get matchLocked =>
      'This match has already started: the setup can no longer be edited.';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusInProgress => 'In play';

  @override
  String get statusFinished => 'Finished';

  @override
  String confirmDeleteMatch(Object opponent) {
    return 'Delete the match against $opponent?';
  }

  @override
  String get noCandidates =>
      'The team has no active players. Add them in the squad.';

  @override
  String get resetNumber => 'Use usual shirt number';

  @override
  String get liveStartMatch => 'Start match';

  @override
  String get livePause => 'Pause';

  @override
  String get liveResume => 'Resume';

  @override
  String get liveEndPeriod => 'End period';

  @override
  String liveStartPeriod(Object n) {
    return 'Start period $n';
  }

  @override
  String get liveEndMatch => 'End match';

  @override
  String get confirmEndPeriod => 'End the period? This cannot be undone.';

  @override
  String get confirmEndMatchLive => 'End the match? This cannot be undone.';

  @override
  String get confirm => 'Confirm';

  @override
  String get zoneField => 'ON THE PITCH';

  @override
  String get zoneBench => 'BENCH';

  @override
  String get history => 'History';

  @override
  String get undoSub => 'Undo substitution';

  @override
  String get noEvents => 'No events yet.';

  @override
  String eventSub(Object out, Object inn) {
    return 'Off $out · On $inn';
  }

  @override
  String get editMinute => 'Edit minute';

  @override
  String get minute => 'Minute';

  @override
  String periodLabel(Object n) {
    return 'Period $n';
  }

  @override
  String get matchFinishedLabel => 'Match finished';

  @override
  String minutesShort(Object m) {
    return '$m min';
  }

  @override
  String get pickIn => 'Choose who comes on';

  @override
  String get pickOut => 'Choose who goes off';

  @override
  String selectedPlayer(Object name) {
    return 'Selected: $name';
  }

  @override
  String get statePaused => 'PAUSED';

  @override
  String get stateBreak => 'HALF-TIME';

  @override
  String get saveAndStart => 'Save and start';

  @override
  String get sentOffLabel => 'Sent off';

  @override
  String get notStartedHint => 'The match hasn\'t started yet.';

  @override
  String get errSetupNotReady =>
      'The setup isn\'t ready: check starters and selected players.';

  @override
  String get errInvalidPhase => 'That action isn\'t available right now.';

  @override
  String get errNotInProgress => 'The match isn\'t in play.';

  @override
  String get errPlayerNotOnField => 'That player isn\'t on the pitch.';

  @override
  String get errPlayerNotAvailable =>
      'That player can\'t come on (sent off or not selected).';

  @override
  String get errReentry =>
      'In this match a player who goes off cannot come back on.';

  @override
  String get errNothingToUndo => 'There are no substitutions to undo.';

  @override
  String get errUndoNotPossible => 'This substitution can no longer be undone.';

  @override
  String get errInvalidMinute =>
      'That minute isn\'t valid for this substitution.';

  @override
  String get goalBtn => 'Goal';

  @override
  String get opponentGoalBtn => 'Opp. goal';

  @override
  String get ownGoalBtn => 'Own goal';

  @override
  String get cardBtn => 'Card';

  @override
  String get pickScorer => 'Who scored?';

  @override
  String get pickAssist => 'Assist (optional)';

  @override
  String get noAssist => 'No assist';

  @override
  String get pickOwnGoal => 'Who scored the own goal?';

  @override
  String get pickCardType => 'Card type';

  @override
  String get yellowCard => 'Yellow';

  @override
  String get redCard => 'Red';

  @override
  String get pickCardPlayer => 'Who got it?';

  @override
  String get secondYellowRed => 'Second yellow: sent off';

  @override
  String eventGoal(Object scorer) {
    return 'Goal: $scorer';
  }

  @override
  String eventGoalAssist(Object scorer, Object assist) {
    return 'Goal: $scorer (assist $assist)';
  }

  @override
  String get eventOpponentGoal => 'Opponent goal';

  @override
  String eventOwnGoal(Object player) {
    return 'Own goal: $player';
  }

  @override
  String eventYellow(Object player) {
    return 'Yellow: $player';
  }

  @override
  String eventRed(Object player) {
    return 'Red: $player';
  }

  @override
  String eventInjury(Object player) {
    return 'Injury: $player';
  }

  @override
  String get injuryBtn => 'Injury';

  @override
  String get pickInjuryPlayer => 'Who got injured?';

  @override
  String get confirmDeleteEvent => 'Delete this event?';

  @override
  String get summary => 'Summary';

  @override
  String get viewSummary => 'View summary';

  @override
  String get result => 'Result';

  @override
  String get scorers => 'Scorers';

  @override
  String get cardsTitle => 'Cards';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get minutesTable => 'Minutes per player';

  @override
  String get noScorers => 'No goals scored.';

  @override
  String get noCards => 'No cards.';

  @override
  String get ownGoalShort => 'o.g.';

  @override
  String stintEnter(Object m) {
    return 'On $m';
  }

  @override
  String stintExit(Object m) {
    return 'Off $m';
  }

  @override
  String get stintOngoing => 'in play';

  @override
  String editMinutesOf(Object name) {
    return '$name\'s minutes';
  }

  @override
  String get stintEnterField => 'On (min)';

  @override
  String get stintExitField => 'Off (min)';

  @override
  String get addStint => 'Add spell';

  @override
  String get removeStint => 'Remove spell';

  @override
  String get tapToEditMinutes =>
      'Tap a player in the table to correct their minutes.';

  @override
  String get errInvalidStints =>
      'Invalid minutes: the exit must be after the entry, within the same period and without overlapping another spell.';

  @override
  String totalMin(Object m) {
    return '$m min';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportImage => 'Image';

  @override
  String get exportCsv => 'Minutes CSV';

  @override
  String savedTo(Object path) {
    return 'Saved to $path';
  }

  @override
  String get savedGeneric => 'File saved or shared.';

  @override
  String exportError(Object error) {
    return 'Could not export: $error';
  }

  @override
  String get statsExport => 'Export statistics';

  @override
  String get exportCsvShort => 'CSV';

  @override
  String get exportJson => 'JSON';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get seasonStats => 'Season statistics';

  @override
  String get colPlayer => 'Player';

  @override
  String get colCalled => 'MS';

  @override
  String get colStarts => 'GS';

  @override
  String get colMinutes => 'Min';

  @override
  String get colAvg => 'Avg';

  @override
  String get colGoals => 'G';

  @override
  String get colAssists => 'A';

  @override
  String get colYellow => 'Y';

  @override
  String get colRed => 'R';

  @override
  String get statsLegend =>
      'MS: matches in squad · GS: games started · Min: total minutes · Avg: minutes per match in squad · G: goals · A: assists · Y: yellows · R: reds';

  @override
  String get noFinishedMatches => 'No finished matches yet.';

  @override
  String finishedMatchesCount(Object count) {
    return '$count finished matches';
  }

  @override
  String get csvNumber => 'Shirt number';

  @override
  String get csvPlayer => 'Player';

  @override
  String get csvRole => 'Role';

  @override
  String get csvStints => 'Spells';

  @override
  String get csvMinutes => 'Minutes';

  @override
  String get csvGoals => 'Goals';

  @override
  String get csvAssists => 'Assists';

  @override
  String get csvYellows => 'Yellows';

  @override
  String get csvRed => 'Red';

  @override
  String get yes => 'Yes';

  @override
  String get eventSubShort => 'Sub';

  @override
  String get matchSingle => 'Match';

  @override
  String get settings => 'Settings';

  @override
  String get navHome => 'Home';

  @override
  String get clubNamePrompt => 'Enter the club name';

  @override
  String get clubNameHint => 'Official club name';

  @override
  String get clubNameHelp =>
      'We\'ll use it to identify your club and filter matches and teams. You can change it in Settings.';

  @override
  String get clubNameContinue => 'Continue';

  @override
  String get club => 'Club';

  @override
  String get clubNameMin => 'Enter at least 2 characters';

  @override
  String get clubCrest => 'Crest';

  @override
  String get clubCrestPick => 'Choose crest';

  @override
  String get clubCrestChange => 'Change crest';

  @override
  String get clubCrestRemove => 'Remove crest';

  @override
  String get clubCrestError => 'Could not load the image';

  @override
  String get homeSubtitle => 'Your team, on the touchline';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get noMatchesYet => 'No matches yet.';

  @override
  String get noPendingMatch => 'There are no upcoming matches.';

  @override
  String get chooseTeam => 'Choose team';

  @override
  String get playerSheet => 'Player profile';

  @override
  String get statCalled => 'Squad selections';

  @override
  String get statStarts => 'Starts';

  @override
  String get statMinutes => 'Minutes';

  @override
  String get statAverage => 'Avg. min.';

  @override
  String get statReds => 'Reds';

  @override
  String get matchByMatch => 'Match by match';

  @override
  String get noPlayerMatches => 'Not yet selected for any finished match.';

  @override
  String get playedAsStarter => 'Starter';

  @override
  String get playedAsSub => 'Sub';

  @override
  String playerExistsInTeam(Object name, Object team) {
    return '$name is already registered in the team $team';
  }

  @override
  String importOtherTeam(Object name, Object team) {
    return '$name: already in the team $team, not imported';
  }

  @override
  String importOmittedOtherTeams(Object count) {
    return '$count players already in other teams were skipped.';
  }

  @override
  String get actaPlayersOtherTeams =>
      'The match report can\'t be imported: some players are already registered in another team. Fix the report or first remove those players from the other team.';

  @override
  String get teamsNoPermission =>
      'Your coach profile doesn\'t allow creating or editing teams. Ask the club coordinator.';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get clearBirthDate => 'Clear date';

  @override
  String get playerCode => 'Player code';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldTeam => 'Team';

  @override
  String get fieldAge => 'Age';

  @override
  String get fieldCategory => 'Category';

  @override
  String ageYears(Object years) {
    return '$years years';
  }

  @override
  String get compCompetition => 'Competition';

  @override
  String get compGroup => 'Group name';

  @override
  String get compTeam => 'Team name';

  @override
  String get compPoints => 'Team points';

  @override
  String get sheetSeason => 'Season';

  @override
  String get sheetMatches => 'Matches';

  @override
  String get sheetGoals => 'Goals';

  @override
  String get sheetCards => 'Cards';

  @override
  String get sheetCalled => 'In squad';

  @override
  String get sheetStarter => 'Starter';

  @override
  String get sheetSub => 'Sub';

  @override
  String get sheetPlayed => 'Played';

  @override
  String get sheetTotalGoals => 'Total goals';

  @override
  String get sheetGoalsAvg => 'Goals per match';

  @override
  String get sheetYellow => 'Yellows';

  @override
  String get sheetRed => 'Reds';

  @override
  String get sheetDoubleYellow => 'Double yellow';

  @override
  String get sheetAssists => 'Assists';

  @override
  String get sheetMinutesTotal => 'Total minutes';

  @override
  String get sheetMinutesAvg => 'Average minutes';

  @override
  String get sheetPhoto => 'Player photo';

  @override
  String get importCalendar => 'Import fixtures';

  @override
  String get calendarHint =>
      'Load the full fixture list (link, file, photo or copied text). All your team\'s matches are imported, played (with result) and upcoming.';

  @override
  String get calendarUnreadable => 'No match recognised in the text.';

  @override
  String get whichTeam => 'Your team in the fixtures';

  @override
  String provisionalTime(Object time) {
    return 'Provisional time: $time';
  }

  @override
  String calendarSkipped(Object loaded) {
    return 'Skipping $loaded already loaded.';
  }

  @override
  String roundName(Object round) {
    return 'Matchday $round';
  }

  @override
  String get importFrom => 'Load from';

  @override
  String get sourcePaste => 'Paste';

  @override
  String get sourceFile => 'File';

  @override
  String get sourceCamera => 'Photo';

  @override
  String get sourceGallery => 'Screenshot';

  @override
  String get sourceLink => 'Link';

  @override
  String get linkTitle => 'Fixtures link';

  @override
  String get linkLabel => 'Page address';

  @override
  String get linkLoad => 'Load';

  @override
  String get importReading => 'Reading…';

  @override
  String get importErrEmptyClipboard => 'No text copied.';

  @override
  String get importErrUnsupported =>
      'That file can\'t be read. Use text, CSV, Excel or an image (for a PDF, take a screenshot).';

  @override
  String get importErrNoOcr => 'Reading photos only works on mobile or tablet.';

  @override
  String get importErrNothing => 'No text found.';

  @override
  String get importErrNetwork => 'The page could not be opened.';

  @override
  String get sharedTitle => 'Import shared content';

  @override
  String get sharedKindRoster => 'Player list';

  @override
  String get sharedKindCalendar => 'Fixtures';

  @override
  String get sharedWhichTeam => 'Which team?';

  @override
  String get sharedNoTeams => 'Create a team first to be able to import.';

  @override
  String get sharedContinue => 'Continue';

  @override
  String get pickTeamTitle => 'Which is your team?';

  @override
  String get pickTeamHelp =>
      'Only that team\'s matches will be imported; the rest of the fixtures are ignored.';

  @override
  String pickTeamClub(Object club) {
    return '$club teams';
  }

  @override
  String get showAllTeams => 'Show all teams';

  @override
  String get changeTeam => 'Change team';

  @override
  String get otherCalendar => 'Other fixtures';

  @override
  String calendarOfTeam(Object team) {
    return '$team fixtures';
  }

  @override
  String get noPendingMatches => 'No new matches to import.';

  @override
  String get importActa => 'Import match report';

  @override
  String get actaHint =>
      'Load the match report: federation link, screenshot or photo, or text copied from the page. Your team\'s minutes, goals and cards are added.';

  @override
  String get actaLinkTitle => 'Match report link';

  @override
  String get actaUnreadable => 'No match report recognised in what was loaded.';

  @override
  String actaOurTeam(Object team) {
    return 'Your team: $team';
  }

  @override
  String get actaNotThisTeam => 'Not this team';

  @override
  String get actaOther => 'Other report';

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
    return 'Minutes based on the report\'s substitutions · $periods × $minutes min';
  }

  @override
  String actaRulesUnlisted(Object sub, Object periods, Object minutes) {
    return 'The report doesn\'t list substitutions: starters play the whole match and subs $sub min · $periods × $minutes min';
  }

  @override
  String actaNewPlayers(Object count, Object names) {
    return '$count players not in the squad will be registered: $names';
  }

  @override
  String actaUnmatched(Object count) {
    return '$count entries in the report mention players who could not be identified and are skipped.';
  }

  @override
  String get actaCardsApprox =>
      'A photo or text can\'t tell yellow from red: all cards are treated as yellow.';

  @override
  String get actaPending =>
      'Report loaded, pending save. Tap Save to apply it or Cancel to discard it.';

  @override
  String get actaReplace =>
      'This match already has a squad or minutes: they will be replaced by those from the report.';

  @override
  String actaOtherDate(Object date) {
    return 'The report\'s date ($date) doesn\'t match the match date. Check it\'s the right report.';
  }

  @override
  String get liveTabField => 'Pitch';

  @override
  String get liveTabTimeline => 'Timeline';

  @override
  String get liveMore => 'More';

  @override
  String get liveUndo => 'Undo';

  @override
  String get liveNoPlayers => 'No players available.';

  @override
  String get liveBenchEmpty => 'Bench empty';

  @override
  String get liveStatGoalsFor => 'Goals for';

  @override
  String get liveStatGoalsAgainst => 'Goals against';

  @override
  String get liveStatYellow => 'Yellows';

  @override
  String get liveStatRed => 'Reds';

  @override
  String get liveStatSubs => 'Subs';

  @override
  String get liveStatInjuries => 'Injuries';

  @override
  String get liveStatsPlayerCol => 'PLAYER';

  @override
  String get liveStatsMinCol => 'MIN';

  @override
  String get liveStatsGoalsCol => 'G';

  @override
  String get liveStatsAssistsCol => 'A';

  @override
  String get liveStatsCardsCol => 'YC';

  @override
  String get liveStatsInjuriesCol => 'INJ';

  @override
  String get liveStatsLegend =>
      'MIN minutes played · G goals · A assists · YC cards (R = sent off) · INJ injuries';

  @override
  String rosterMinutesMark(Object m) {
    return '$m\'';
  }

  @override
  String rosterFairShare(Object m) {
    return 'Fair share: $m min per player';
  }

  @override
  String get rosterNoMinutesYet => 'No minutes played this season yet.';

  @override
  String get rosterMarkInactive => 'Mark as inactive';

  @override
  String get rosterMarkActive => 'Mark as active';

  @override
  String rosterPlayerActions(Object name) {
    return 'Actions for $name';
  }

  @override
  String get rosterEmptyHint =>
      'Add your players one by one or import the whole list at once.';

  @override
  String get rosterMinutesLegend =>
      'The bar compares the player\'s minutes with the team\'s fair share.';

  @override
  String get teamsEmptyHint =>
      'A team brings together its players, matches and statistics.';

  @override
  String get teamsSubtitle => 'Manage your club\'s teams';

  @override
  String get teamsSearchHint => 'Search team or category';

  @override
  String get teamsFilterAll => 'All';

  @override
  String get teamsNoMatch => 'No team matches the filters.';

  @override
  String get teamsNoCategory => 'No category';

  @override
  String teamsFootball(int n) {
    return '$n-a-side';
  }

  @override
  String teamsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams',
      one: '1 team',
      zero: 'No teams',
    );
    return '$_temp0';
  }

  @override
  String teamsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
      zero: 'No categories',
    );
    return '$_temp0';
  }

  @override
  String teamsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playing now',
      one: '1 playing now',
    );
    return '$_temp0';
  }

  @override
  String teamsRecordLabel(int w, int d, int l) {
    return 'Won $w, drawn $d, lost $l';
  }

  @override
  String teamPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
      zero: 'No players',
    );
    return '$_temp0';
  }

  @override
  String teamActions(Object name) {
    return 'Actions for $name';
  }

  @override
  String get teamFormSubtitle => 'Team name and category';

  @override
  String get teamFormDataTitle => 'Team details';

  @override
  String get teamFormHintName => 'What you call it at the club: U13 A, U17 B…';

  @override
  String get teamFormHintCategory =>
      'Select the team\'s football type (7 or 11).';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Retry';

  @override
  String get teamsLoadError => 'Could not load the teams.';

  @override
  String get summaryFinalResult => 'Final result';

  @override
  String get setupDataTitle => 'Match details';

  @override
  String get lineupTitle => 'Line-up';

  @override
  String startersCount(Object count, Object max) {
    return '$count/$max starters';
  }

  @override
  String get benchTitle => 'Bench';

  @override
  String get notCalledTitle => 'Not selected';

  @override
  String get lineupHint => 'Tap a sub to put them on the pitch.';

  @override
  String lineupSwapPrompt(Object name) {
    return 'Choose on the pitch who $name replaces.';
  }

  @override
  String get lineupEmpty =>
      'No starters yet. Tap a sub to put them on the pitch.';

  @override
  String get sendToBench => 'Move to bench';

  @override
  String get sendToField => 'Put on pitch';

  @override
  String get changeNumber => 'Change shirt number';

  @override
  String get removeFromCallup => 'Remove from squad';

  @override
  String get callUpPlayer => 'Select';

  @override
  String matchSettingsSummary(Object players, Object periods, Object minutes) {
    return '$players players · $periods × $minutes min';
  }
}
