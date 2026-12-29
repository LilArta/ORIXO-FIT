import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ORIXO-FIT'**
  String get appTitle;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get selectLanguageTitle;

  /// No description provided for @selectLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can switch between English and Persian anytime in Settings.'**
  String get selectLanguageSubtitle;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @nextBtn.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextBtn;

  /// No description provided for @backBtn.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backBtn;

  /// No description provided for @getStartedBtn.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStartedBtn;

  /// No description provided for @skipBtn.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipBtn;

  /// No description provided for @maleLabel.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get maleLabel;

  /// No description provided for @femaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get femaleLabel;

  /// No description provided for @genderRigChip.
  ///
  /// In en, this message translates to:
  /// **'3D Model: {gender}'**
  String genderRigChip(String gender);

  /// No description provided for @silentCacheProgress.
  ///
  /// In en, this message translates to:
  /// **'Silent 3D Cache: {percent}%'**
  String silentCacheProgress(int percent);

  /// No description provided for @silentCacheReady.
  ///
  /// In en, this message translates to:
  /// **'3D Offline Pack Ready ({mb} MB)'**
  String silentCacheReady(String mb);

  /// No description provided for @slide1Title.
  ///
  /// In en, this message translates to:
  /// **'684 Interactive 3D\nExercises Offline'**
  String get slide1Title;

  /// No description provided for @slide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Rotate 360°, isolate target muscles, and compare right vs. wrong form — cached for your selected 3D body.'**
  String get slide1Subtitle;

  /// No description provided for @slide2Title.
  ///
  /// In en, this message translates to:
  /// **'Solo Leveling\nCamera AI Counter'**
  String get slide2Title;

  /// No description provided for @slide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'100% on-device pose detection counts full-ROM reps at home and levels up your Hunter Rank from E to S.'**
  String get slide2Subtitle;

  /// No description provided for @slide3Title.
  ///
  /// In en, this message translates to:
  /// **'Coach Plans, Diet\n& Monthly Ranks'**
  String get slide3Title;

  /// No description provided for @slide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Link your coach with one profile code for workouts & meal plans, or build your own pro gym tracker.'**
  String get slide3Subtitle;

  /// No description provided for @loginTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Sign In to ORIXO-FIT'**
  String get loginTitleEn;

  /// No description provided for @registerTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Create Your Hunter Account'**
  String get registerTitleEn;

  /// No description provided for @switchToRegister.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get switchToRegister;

  /// No description provided for @switchToLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get switchToLogin;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @identifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or Email'**
  String get identifierLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (min 8 chars)'**
  String get passwordLabel;

  /// No description provided for @loginBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginBtn;

  /// No description provided for @registerBtn.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerBtn;

  /// No description provided for @loginTitleFa.
  ///
  /// In en, this message translates to:
  /// **'Sign In with Mobile'**
  String get loginTitleFa;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Iranian Mobile Number (09...)'**
  String get phoneLabel;

  /// No description provided for @sendOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendOtpBtn;

  /// No description provided for @verifyOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyOtpBtn;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Code'**
  String get otpCodeLabel;

  /// No description provided for @devOtpBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Dev Auto-Code (SMS Gateway Not Connected)'**
  String get devOtpBannerTitle;

  /// No description provided for @devOtpTapFill.
  ///
  /// In en, this message translates to:
  /// **'Tap to auto-fill: {code}'**
  String devOtpTapFill(String code);

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Build Your Athlete Profile'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to tailor your 3D body model, BMI insights, and safe starting quests.'**
  String get profileSetupSubtitle;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayNameLabel;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightLabel;

  /// No description provided for @bmiReadout.
  ///
  /// In en, this message translates to:
  /// **'BMI: {bmi}'**
  String bmiReadout(String bmi);

  /// No description provided for @fitnessLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience Level'**
  String get fitnessLevelLabel;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @capabilitiesHeading.
  ///
  /// In en, this message translates to:
  /// **'Your Capabilities (No Forced Limits)'**
  String get capabilitiesHeading;

  /// No description provided for @canJumpQuestion.
  ///
  /// In en, this message translates to:
  /// **'Comfortable with light jumping moves (e.g. Burpees)?'**
  String get canJumpQuestion;

  /// No description provided for @canPushupQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can you do 5+ standard floor push-ups?'**
  String get canPushupQuestion;

  /// No description provided for @jointSensitivitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Joint Sensitivities (for 1-Tap Swap)'**
  String get jointSensitivitiesLabel;

  /// No description provided for @jointWrist.
  ///
  /// In en, this message translates to:
  /// **'Wrist'**
  String get jointWrist;

  /// No description provided for @jointArm.
  ///
  /// In en, this message translates to:
  /// **'Arm / Elbow'**
  String get jointArm;

  /// No description provided for @jointShoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulder'**
  String get jointShoulder;

  /// No description provided for @jointKnee.
  ///
  /// In en, this message translates to:
  /// **'Knee'**
  String get jointKnee;

  /// No description provided for @jointAnkle.
  ///
  /// In en, this message translates to:
  /// **'Ankle'**
  String get jointAnkle;

  /// No description provided for @jointBack.
  ///
  /// In en, this message translates to:
  /// **'Lower Back'**
  String get jointBack;

  /// No description provided for @awakeningTitle.
  ///
  /// In en, this message translates to:
  /// **'System Awakening'**
  String get awakeningTitle;

  /// No description provided for @awakeningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Caching your {gender} 3D rig, skin, and 684-exercise catalog for offline gym use...'**
  String awakeningSubtitle(String gender);

  /// No description provided for @enterDashboardBtn.
  ///
  /// In en, this message translates to:
  /// **'Enter ORIXO-FIT'**
  String get enterDashboardBtn;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @hunterRankBadge.
  ///
  /// In en, this message translates to:
  /// **'RANK {rank}'**
  String hunterRankBadge(String rank);

  /// No description provided for @activePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Phase 0 Ready · 684 3D Offline Engine'**
  String get activePlanTitle;

  /// No description provided for @activePlanSub.
  ///
  /// In en, this message translates to:
  /// **'Gender-filtered rig cached • Dual Auth active'**
  String get activePlanSub;

  /// No description provided for @dailyQuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Solo Leveling Daily Quest'**
  String get dailyQuestTitle;

  /// No description provided for @swapExerciseBtn.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swapExerciseBtn;

  /// No description provided for @swapSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'\'t do this exercise? Swap safely'**
  String get swapSheetTitle;

  /// No description provided for @swapSheetSub.
  ///
  /// In en, this message translates to:
  /// **'Pick the reason — ORIXO-FIT swaps it to an exercise targeting the same primary muscle safely:'**
  String get swapSheetSub;

  /// No description provided for @swapReasonTooHard.
  ///
  /// In en, this message translates to:
  /// **'Too Hard (Easier Tier)'**
  String get swapReasonTooHard;

  /// No description provided for @swapReasonNoEquip.
  ///
  /// In en, this message translates to:
  /// **'No Equipment Available'**
  String get swapReasonNoEquip;

  /// No description provided for @swappedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Swapped to: {exercise}'**
  String swappedSuccess(String exercise);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get navGym;

  /// No description provided for @navQuests.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get navQuests;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @phase1ComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Phase 1: 684 3D Gym Builder & Smart Rest Timer'**
  String get phase1ComingSoon;

  /// No description provided for @phase2ComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Phase 2: On-Device Camera AI Rep Counter'**
  String get phase2ComingSoon;

  /// No description provided for @logoutBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get logoutBtn;

  /// No description provided for @languageSettingLabel.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get languageSettingLabel;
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
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
