import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Banquillo'**
  String get appTitle;

  /// No description provided for @teams.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get teams;

  /// No description provided for @newTeam.
  ///
  /// In es, this message translates to:
  /// **'Nuevo equipo'**
  String get newTeam;

  /// No description provided for @editTeam.
  ///
  /// In es, this message translates to:
  /// **'Editar equipo'**
  String get editTeam;

  /// No description provided for @teamName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del equipo'**
  String get teamName;

  /// No description provided for @teamCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get teamCategory;

  /// No description provided for @noTeams.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay equipos. Crea el primero.'**
  String get noTeams;

  /// No description provided for @roster.
  ///
  /// In es, this message translates to:
  /// **'Plantilla'**
  String get roster;

  /// No description provided for @noPlayers.
  ///
  /// In es, this message translates to:
  /// **'Este equipo no tiene jugadores todavía.'**
  String get noPlayers;

  /// No description provided for @newPlayer.
  ///
  /// In es, this message translates to:
  /// **'Nuevo jugador'**
  String get newPlayer;

  /// No description provided for @editPlayer.
  ///
  /// In es, this message translates to:
  /// **'Editar jugador'**
  String get editPlayer;

  /// No description provided for @importPlayers.
  ///
  /// In es, this message translates to:
  /// **'Importar lista'**
  String get importPlayers;

  /// No description provided for @importHint.
  ///
  /// In es, this message translates to:
  /// **'Pega un jugador por línea: APELLIDOS, NOMBRE. Puedes poner el dorsal delante; si no, se asigna el primero libre.'**
  String get importHint;

  /// No description provided for @importSkipped.
  ///
  /// In es, this message translates to:
  /// **'{name}: ya está, no se importa'**
  String importSkipped(Object name);

  /// No description provided for @importCount.
  ///
  /// In es, this message translates to:
  /// **'Importar {count}'**
  String importCount(Object count);

  /// No description provided for @firstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get lastName;

  /// No description provided for @number.
  ///
  /// In es, this message translates to:
  /// **'Dorsal'**
  String get number;

  /// No description provided for @position.
  ///
  /// In es, this message translates to:
  /// **'Posición (opcional)'**
  String get position;

  /// No description provided for @noPosition.
  ///
  /// In es, this message translates to:
  /// **'Sin posición'**
  String get noPosition;

  /// No description provided for @active.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get inactive;

  /// No description provided for @photo.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get photo;

  /// No description provided for @choosePhoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get removePhoto;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get delete;

  /// No description provided for @required.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get required;

  /// No description provided for @invalidNumber.
  ///
  /// In es, this message translates to:
  /// **'Introduce un número entre 0 y 99'**
  String get invalidNumber;

  /// No description provided for @duplicateNumber.
  ///
  /// In es, this message translates to:
  /// **'El dorsal {number} ya lo usa {player}'**
  String duplicateNumber(Object number, Object player);

  /// No description provided for @confirmDeletePlayer.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar a {name}? Se perderá su histórico.'**
  String confirmDeletePlayer(Object name);

  /// No description provided for @confirmDeleteTeam.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el equipo {name} con toda su plantilla?'**
  String confirmDeleteTeam(Object name);

  /// No description provided for @playersCount.
  ///
  /// In es, this message translates to:
  /// **'{count} jugadores'**
  String playersCount(Object count);

  /// No description provided for @matches.
  ///
  /// In es, this message translates to:
  /// **'Partidos'**
  String get matches;

  /// No description provided for @newMatch.
  ///
  /// In es, this message translates to:
  /// **'Nuevo partido'**
  String get newMatch;

  /// No description provided for @prepareMatch.
  ///
  /// In es, this message translates to:
  /// **'Preparar partido'**
  String get prepareMatch;

  /// No description provided for @noMatches.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay partidos de este equipo.'**
  String get noMatches;

  /// No description provided for @opponent.
  ///
  /// In es, this message translates to:
  /// **'Rival'**
  String get opponent;

  /// No description provided for @dateTime.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora'**
  String get dateTime;

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Local'**
  String get home;

  /// No description provided for @away.
  ///
  /// In es, this message translates to:
  /// **'Visitante'**
  String get away;

  /// No description provided for @competition.
  ///
  /// In es, this message translates to:
  /// **'Competición o jornada'**
  String get competition;

  /// No description provided for @matchSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get matchSettings;

  /// No description provided for @playersOnField.
  ///
  /// In es, this message translates to:
  /// **'Jugadores en el campo'**
  String get playersOnField;

  /// No description provided for @numPeriods.
  ///
  /// In es, this message translates to:
  /// **'Número de partes'**
  String get numPeriods;

  /// No description provided for @periodMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos por parte'**
  String get periodMinutes;

  /// No description provided for @unlimitedSubs.
  ///
  /// In es, this message translates to:
  /// **'Cambios ilimitados con reentrada'**
  String get unlimitedSubs;

  /// No description provided for @callup.
  ///
  /// In es, this message translates to:
  /// **'Convocatoria'**
  String get callup;

  /// No description provided for @calledCount.
  ///
  /// In es, this message translates to:
  /// **'{count}/{max} convocados'**
  String calledCount(Object count, Object max);

  /// No description provided for @callupFull.
  ///
  /// In es, this message translates to:
  /// **'Convocatoria completa: máximo {max} jugadores.'**
  String callupFull(Object max);

  /// No description provided for @issueTooManyCalled.
  ///
  /// In es, this message translates to:
  /// **'Hay {actual} convocados y el máximo es {needed}.'**
  String issueTooManyCalled(Object actual, Object needed);

  /// No description provided for @starter.
  ///
  /// In es, this message translates to:
  /// **'TITULAR'**
  String get starter;

  /// No description provided for @substitute.
  ///
  /// In es, this message translates to:
  /// **'SUPLENTE'**
  String get substitute;

  /// No description provided for @matchNumber.
  ///
  /// In es, this message translates to:
  /// **'Dorsal del partido'**
  String get matchNumber;

  /// No description provided for @issueNotEnoughCalled.
  ///
  /// In es, this message translates to:
  /// **'Hay {actual} convocados y se necesitan al menos {needed}.'**
  String issueNotEnoughCalled(Object actual, Object needed);

  /// No description provided for @issueStartersMismatch.
  ///
  /// In es, this message translates to:
  /// **'Hay {actual} titulares y se juega con {needed}.'**
  String issueStartersMismatch(Object actual, Object needed);

  /// No description provided for @issueDuplicateNumber.
  ///
  /// In es, this message translates to:
  /// **'Dorsal {number} repetido: {players}.'**
  String issueDuplicateNumber(Object number, Object players);

  /// No description provided for @setupReady.
  ///
  /// In es, this message translates to:
  /// **'Partido listo para empezar'**
  String get setupReady;

  /// No description provided for @matchLocked.
  ///
  /// In es, this message translates to:
  /// **'Este partido ya ha empezado: la preparación no se puede editar.'**
  String get matchLocked;

  /// No description provided for @statusScheduled.
  ///
  /// In es, this message translates to:
  /// **'Programado'**
  String get statusScheduled;

  /// No description provided for @statusInProgress.
  ///
  /// In es, this message translates to:
  /// **'En juego'**
  String get statusInProgress;

  /// No description provided for @statusFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminado'**
  String get statusFinished;

  /// No description provided for @confirmDeleteMatch.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el partido contra {opponent}?'**
  String confirmDeleteMatch(Object opponent);

  /// No description provided for @noCandidates.
  ///
  /// In es, this message translates to:
  /// **'El equipo no tiene jugadores activos. Añádelos en la plantilla.'**
  String get noCandidates;

  /// No description provided for @resetNumber.
  ///
  /// In es, this message translates to:
  /// **'Usar dorsal habitual'**
  String get resetNumber;

  /// No description provided for @liveStartMatch.
  ///
  /// In es, this message translates to:
  /// **'Empezar partido'**
  String get liveStartMatch;

  /// No description provided for @livePause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get livePause;

  /// No description provided for @liveResume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get liveResume;

  /// No description provided for @liveEndPeriod.
  ///
  /// In es, this message translates to:
  /// **'Terminar parte'**
  String get liveEndPeriod;

  /// No description provided for @liveStartPeriod.
  ///
  /// In es, this message translates to:
  /// **'Empezar {n}ª parte'**
  String liveStartPeriod(Object n);

  /// No description provided for @liveEndMatch.
  ///
  /// In es, this message translates to:
  /// **'Terminar partido'**
  String get liveEndMatch;

  /// No description provided for @confirmEndPeriod.
  ///
  /// In es, this message translates to:
  /// **'¿Terminar la parte? No se puede deshacer.'**
  String get confirmEndPeriod;

  /// No description provided for @confirmEndMatchLive.
  ///
  /// In es, this message translates to:
  /// **'¿Terminar el partido? No se puede deshacer.'**
  String get confirmEndMatchLive;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @zoneField.
  ///
  /// In es, this message translates to:
  /// **'EN EL CAMPO'**
  String get zoneField;

  /// No description provided for @zoneBench.
  ///
  /// In es, this message translates to:
  /// **'BANQUILLO'**
  String get zoneBench;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @undoSub.
  ///
  /// In es, this message translates to:
  /// **'Deshacer cambio'**
  String get undoSub;

  /// No description provided for @noEvents.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay eventos.'**
  String get noEvents;

  /// No description provided for @eventSub.
  ///
  /// In es, this message translates to:
  /// **'Sale {out} · Entra {inn}'**
  String eventSub(Object out, Object inn);

  /// No description provided for @editMinute.
  ///
  /// In es, this message translates to:
  /// **'Editar minuto'**
  String get editMinute;

  /// No description provided for @minute.
  ///
  /// In es, this message translates to:
  /// **'Minuto'**
  String get minute;

  /// No description provided for @periodLabel.
  ///
  /// In es, this message translates to:
  /// **'{n}ª parte'**
  String periodLabel(Object n);

  /// No description provided for @matchFinishedLabel.
  ///
  /// In es, this message translates to:
  /// **'Partido terminado'**
  String get matchFinishedLabel;

  /// No description provided for @minutesShort.
  ///
  /// In es, this message translates to:
  /// **'{m} min'**
  String minutesShort(Object m);

  /// No description provided for @pickIn.
  ///
  /// In es, this message translates to:
  /// **'Elige quién entra'**
  String get pickIn;

  /// No description provided for @pickOut.
  ///
  /// In es, this message translates to:
  /// **'Elige quién sale'**
  String get pickOut;

  /// No description provided for @selectedPlayer.
  ///
  /// In es, this message translates to:
  /// **'Seleccionado: {name}'**
  String selectedPlayer(Object name);

  /// No description provided for @statePaused.
  ///
  /// In es, this message translates to:
  /// **'EN PAUSA'**
  String get statePaused;

  /// No description provided for @stateBreak.
  ///
  /// In es, this message translates to:
  /// **'DESCANSO'**
  String get stateBreak;

  /// No description provided for @saveAndStart.
  ///
  /// In es, this message translates to:
  /// **'Guardar y empezar'**
  String get saveAndStart;

  /// No description provided for @sentOffLabel.
  ///
  /// In es, this message translates to:
  /// **'Expulsado'**
  String get sentOffLabel;

  /// No description provided for @notStartedHint.
  ///
  /// In es, this message translates to:
  /// **'El partido aún no ha empezado.'**
  String get notStartedHint;

  /// No description provided for @errSetupNotReady.
  ///
  /// In es, this message translates to:
  /// **'La preparación no está lista: revisa titulares y convocados.'**
  String get errSetupNotReady;

  /// No description provided for @errInvalidPhase.
  ///
  /// In es, this message translates to:
  /// **'Esa acción no está disponible ahora.'**
  String get errInvalidPhase;

  /// No description provided for @errNotInProgress.
  ///
  /// In es, this message translates to:
  /// **'El partido no está en juego.'**
  String get errNotInProgress;

  /// No description provided for @errPlayerNotOnField.
  ///
  /// In es, this message translates to:
  /// **'Ese jugador no está en el campo.'**
  String get errPlayerNotOnField;

  /// No description provided for @errPlayerNotAvailable.
  ///
  /// In es, this message translates to:
  /// **'Ese jugador no puede entrar (expulsado o no convocado).'**
  String get errPlayerNotAvailable;

  /// No description provided for @errReentry.
  ///
  /// In es, this message translates to:
  /// **'En este partido un jugador que sale no puede volver a entrar.'**
  String get errReentry;

  /// No description provided for @errNothingToUndo.
  ///
  /// In es, this message translates to:
  /// **'No hay cambios que deshacer.'**
  String get errNothingToUndo;

  /// No description provided for @errUndoNotPossible.
  ///
  /// In es, this message translates to:
  /// **'Este cambio ya no se puede deshacer.'**
  String get errUndoNotPossible;

  /// No description provided for @errInvalidMinute.
  ///
  /// In es, this message translates to:
  /// **'Ese minuto no es válido para este cambio.'**
  String get errInvalidMinute;

  /// No description provided for @goalBtn.
  ///
  /// In es, this message translates to:
  /// **'Gol'**
  String get goalBtn;

  /// No description provided for @opponentGoalBtn.
  ///
  /// In es, this message translates to:
  /// **'Gol rival'**
  String get opponentGoalBtn;

  /// No description provided for @ownGoalBtn.
  ///
  /// In es, this message translates to:
  /// **'Propia puerta'**
  String get ownGoalBtn;

  /// No description provided for @cardBtn.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get cardBtn;

  /// No description provided for @pickScorer.
  ///
  /// In es, this message translates to:
  /// **'¿Quién ha marcado?'**
  String get pickScorer;

  /// No description provided for @pickAssist.
  ///
  /// In es, this message translates to:
  /// **'Asistencia (opcional)'**
  String get pickAssist;

  /// No description provided for @noAssist.
  ///
  /// In es, this message translates to:
  /// **'Sin asistencia'**
  String get noAssist;

  /// No description provided for @pickOwnGoal.
  ///
  /// In es, this message translates to:
  /// **'¿Quién ha marcado en propia puerta?'**
  String get pickOwnGoal;

  /// No description provided for @pickCardType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de tarjeta'**
  String get pickCardType;

  /// No description provided for @yellowCard.
  ///
  /// In es, this message translates to:
  /// **'Amarilla'**
  String get yellowCard;

  /// No description provided for @redCard.
  ///
  /// In es, this message translates to:
  /// **'Roja'**
  String get redCard;

  /// No description provided for @pickCardPlayer.
  ///
  /// In es, this message translates to:
  /// **'¿A quién?'**
  String get pickCardPlayer;

  /// No description provided for @secondYellowRed.
  ///
  /// In es, this message translates to:
  /// **'Segunda amarilla: expulsado'**
  String get secondYellowRed;

  /// No description provided for @eventGoal.
  ///
  /// In es, this message translates to:
  /// **'Gol: {scorer}'**
  String eventGoal(Object scorer);

  /// No description provided for @eventGoalAssist.
  ///
  /// In es, this message translates to:
  /// **'Gol: {scorer} (asist. {assist})'**
  String eventGoalAssist(Object scorer, Object assist);

  /// No description provided for @eventOpponentGoal.
  ///
  /// In es, this message translates to:
  /// **'Gol del rival'**
  String get eventOpponentGoal;

  /// No description provided for @eventOwnGoal.
  ///
  /// In es, this message translates to:
  /// **'Propia puerta: {player}'**
  String eventOwnGoal(Object player);

  /// No description provided for @eventYellow.
  ///
  /// In es, this message translates to:
  /// **'Amarilla: {player}'**
  String eventYellow(Object player);

  /// No description provided for @eventRed.
  ///
  /// In es, this message translates to:
  /// **'Roja: {player}'**
  String eventRed(Object player);

  /// No description provided for @confirmDeleteEvent.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este evento?'**
  String get confirmDeleteEvent;

  /// No description provided for @summary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get summary;

  /// No description provided for @viewSummary.
  ///
  /// In es, this message translates to:
  /// **'Ver resumen'**
  String get viewSummary;

  /// No description provided for @result.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get result;

  /// No description provided for @scorers.
  ///
  /// In es, this message translates to:
  /// **'Goleadores'**
  String get scorers;

  /// No description provided for @cardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get cardsTitle;

  /// No description provided for @timelineTitle.
  ///
  /// In es, this message translates to:
  /// **'Línea de tiempo'**
  String get timelineTitle;

  /// No description provided for @minutesTable.
  ///
  /// In es, this message translates to:
  /// **'Minutos por jugador'**
  String get minutesTable;

  /// No description provided for @noScorers.
  ///
  /// In es, this message translates to:
  /// **'Sin goles a favor.'**
  String get noScorers;

  /// No description provided for @noCards.
  ///
  /// In es, this message translates to:
  /// **'Sin tarjetas.'**
  String get noCards;

  /// No description provided for @ownGoalShort.
  ///
  /// In es, this message translates to:
  /// **'p.p.'**
  String get ownGoalShort;

  /// No description provided for @stintEnter.
  ///
  /// In es, this message translates to:
  /// **'Entra {m}'**
  String stintEnter(Object m);

  /// No description provided for @stintExit.
  ///
  /// In es, this message translates to:
  /// **'Sale {m}'**
  String stintExit(Object m);

  /// No description provided for @stintOngoing.
  ///
  /// In es, this message translates to:
  /// **'en juego'**
  String get stintOngoing;

  /// No description provided for @totalMin.
  ///
  /// In es, this message translates to:
  /// **'{m} min'**
  String totalMin(Object m);

  /// No description provided for @exportPdf.
  ///
  /// In es, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @exportImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get exportImage;

  /// No description provided for @exportCsv.
  ///
  /// In es, this message translates to:
  /// **'CSV de minutos'**
  String get exportCsv;

  /// No description provided for @savedTo.
  ///
  /// In es, this message translates to:
  /// **'Guardado en {path}'**
  String savedTo(Object path);

  /// No description provided for @savedGeneric.
  ///
  /// In es, this message translates to:
  /// **'Archivo guardado o compartido.'**
  String get savedGeneric;

  /// No description provided for @exportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar: {error}'**
  String exportError(Object error);

  /// No description provided for @statsTitle.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get statsTitle;

  /// No description provided for @seasonStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas de la temporada'**
  String get seasonStats;

  /// No description provided for @colPlayer.
  ///
  /// In es, this message translates to:
  /// **'Jugador'**
  String get colPlayer;

  /// No description provided for @colCalled.
  ///
  /// In es, this message translates to:
  /// **'PC'**
  String get colCalled;

  /// No description provided for @colStarts.
  ///
  /// In es, this message translates to:
  /// **'PT'**
  String get colStarts;

  /// No description provided for @colMinutes.
  ///
  /// In es, this message translates to:
  /// **'Min'**
  String get colMinutes;

  /// No description provided for @colAvg.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get colAvg;

  /// No description provided for @colGoals.
  ///
  /// In es, this message translates to:
  /// **'G'**
  String get colGoals;

  /// No description provided for @colAssists.
  ///
  /// In es, this message translates to:
  /// **'A'**
  String get colAssists;

  /// No description provided for @colYellow.
  ///
  /// In es, this message translates to:
  /// **'Am'**
  String get colYellow;

  /// No description provided for @colRed.
  ///
  /// In es, this message translates to:
  /// **'R'**
  String get colRed;

  /// No description provided for @statsLegend.
  ///
  /// In es, this message translates to:
  /// **'PC: partidos convocado · PT: titularidades · Min: minutos totales · Media: minutos por partido convocado · G: goles · A: asistencias · Am: amarillas · R: rojas'**
  String get statsLegend;

  /// No description provided for @noFinishedMatches.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay partidos terminados.'**
  String get noFinishedMatches;

  /// No description provided for @finishedMatchesCount.
  ///
  /// In es, this message translates to:
  /// **'{count} partidos terminados'**
  String finishedMatchesCount(Object count);

  /// No description provided for @csvNumber.
  ///
  /// In es, this message translates to:
  /// **'Dorsal'**
  String get csvNumber;

  /// No description provided for @csvPlayer.
  ///
  /// In es, this message translates to:
  /// **'Jugador'**
  String get csvPlayer;

  /// No description provided for @csvRole.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get csvRole;

  /// No description provided for @csvStints.
  ///
  /// In es, this message translates to:
  /// **'Tramos'**
  String get csvStints;

  /// No description provided for @csvMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get csvMinutes;

  /// No description provided for @csvGoals.
  ///
  /// In es, this message translates to:
  /// **'Goles'**
  String get csvGoals;

  /// No description provided for @csvAssists.
  ///
  /// In es, this message translates to:
  /// **'Asistencias'**
  String get csvAssists;

  /// No description provided for @csvYellows.
  ///
  /// In es, this message translates to:
  /// **'Amarillas'**
  String get csvYellows;

  /// No description provided for @csvRed.
  ///
  /// In es, this message translates to:
  /// **'Roja'**
  String get csvRed;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @eventSubShort.
  ///
  /// In es, this message translates to:
  /// **'Cambio'**
  String get eventSubShort;

  /// No description provided for @matchSingle.
  ///
  /// In es, this message translates to:
  /// **'Partido'**
  String get matchSingle;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @homeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu equipo, en la banda'**
  String get homeSubtitle;

  /// No description provided for @appearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @noMatchesYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay partidos.'**
  String get noMatchesYet;

  /// No description provided for @noPendingMatch.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún partido pendiente.'**
  String get noPendingMatch;

  /// No description provided for @chooseTeam.
  ///
  /// In es, this message translates to:
  /// **'Elige equipo'**
  String get chooseTeam;

  /// No description provided for @playerSheet.
  ///
  /// In es, this message translates to:
  /// **'Ficha del jugador'**
  String get playerSheet;

  /// No description provided for @statCalled.
  ///
  /// In es, this message translates to:
  /// **'Convocatorias'**
  String get statCalled;

  /// No description provided for @statStarts.
  ///
  /// In es, this message translates to:
  /// **'Titularidades'**
  String get statStarts;

  /// No description provided for @statMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get statMinutes;

  /// No description provided for @statAverage.
  ///
  /// In es, this message translates to:
  /// **'Media min.'**
  String get statAverage;

  /// No description provided for @statReds.
  ///
  /// In es, this message translates to:
  /// **'Rojas'**
  String get statReds;

  /// No description provided for @matchByMatch.
  ///
  /// In es, this message translates to:
  /// **'Partido a partido'**
  String get matchByMatch;

  /// No description provided for @noPlayerMatches.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha sido convocado en ningún partido terminado.'**
  String get noPlayerMatches;

  /// No description provided for @playedAsStarter.
  ///
  /// In es, this message translates to:
  /// **'Titular'**
  String get playedAsStarter;

  /// No description provided for @playedAsSub.
  ///
  /// In es, this message translates to:
  /// **'Suplente'**
  String get playedAsSub;

  /// No description provided for @importCalendar.
  ///
  /// In es, this message translates to:
  /// **'Importar calendario'**
  String get importCalendar;

  /// No description provided for @calendarHint.
  ///
  /// In es, this message translates to:
  /// **'Copia el calendario completo de la web y pégalo aquí. Solo se cargan los partidos pendientes de tu equipo.'**
  String get calendarHint;

  /// No description provided for @calendarUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se reconoce ningún partido en el texto.'**
  String get calendarUnreadable;

  /// No description provided for @whichTeam.
  ///
  /// In es, this message translates to:
  /// **'Tu equipo en el calendario'**
  String get whichTeam;

  /// No description provided for @provisionalTime.
  ///
  /// In es, this message translates to:
  /// **'Hora provisional: {time}'**
  String provisionalTime(Object time);

  /// No description provided for @calendarSkipped.
  ///
  /// In es, this message translates to:
  /// **'Se omiten {played} ya jugados y {loaded} ya cargados.'**
  String calendarSkipped(Object played, Object loaded);

  /// No description provided for @roundName.
  ///
  /// In es, this message translates to:
  /// **'Jornada {round}'**
  String roundName(Object round);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
