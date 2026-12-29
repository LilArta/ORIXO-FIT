// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ORIXO-FIT';

  @override
  String get selectLanguageTitle => 'Choose Your Language';

  @override
  String get selectLanguageSubtitle =>
      'You can switch between English and Persian anytime in Settings.';

  @override
  String get continueBtn => 'Continue';

  @override
  String get nextBtn => 'Next';

  @override
  String get backBtn => 'Back';

  @override
  String get getStartedBtn => 'Get Started';

  @override
  String get skipBtn => 'Skip';

  @override
  String get maleLabel => 'Male';

  @override
  String get femaleLabel => 'Female';

  @override
  String genderRigChip(String gender) {
    return '3D Model: $gender';
  }

  @override
  String silentCacheProgress(int percent) {
    return 'Silent 3D Cache: $percent%';
  }

  @override
  String silentCacheReady(String mb) {
    return '3D Offline Pack Ready ($mb MB)';
  }

  @override
  String get slide1Title => '684 Interactive 3D\nExercises Offline';

  @override
  String get slide1Subtitle =>
      'Rotate 360°, isolate target muscles, and compare right vs. wrong form — cached for your selected 3D body.';

  @override
  String get slide2Title => 'Solo Leveling\nCamera AI Counter';

  @override
  String get slide2Subtitle =>
      '100% on-device pose detection counts full-ROM reps at home and levels up your Hunter Rank from E to S.';

  @override
  String get slide3Title => 'Coach Plans, Diet\n& Monthly Ranks';

  @override
  String get slide3Subtitle =>
      'Link your coach with one profile code for workouts & meal plans, or build your own pro gym tracker.';

  @override
  String get loginTitleEn => 'Sign In to ORIXO-FIT';

  @override
  String get registerTitleEn => 'Create Your Hunter Account';

  @override
  String get switchToRegister => 'New here? Create an account';

  @override
  String get switchToLogin => 'Already have an account? Sign in';

  @override
  String get usernameLabel => 'Username';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get identifierLabel => 'Username or Email';

  @override
  String get passwordLabel => 'Password (min 8 chars)';

  @override
  String get loginBtn => 'Sign In';

  @override
  String get registerBtn => 'Create Account';

  @override
  String get loginTitleFa => 'Sign In with Mobile';

  @override
  String get phoneLabel => 'Iranian Mobile Number (09...)';

  @override
  String get sendOtpBtn => 'Send Verification Code';

  @override
  String get verifyOtpBtn => 'Verify & Continue';

  @override
  String get otpCodeLabel => '6-Digit Code';

  @override
  String get devOtpBannerTitle => 'Dev Auto-Code (SMS Gateway Not Connected)';

  @override
  String devOtpTapFill(String code) {
    return 'Tap to auto-fill: $code';
  }

  @override
  String get profileSetupTitle => 'Build Your Athlete Profile';

  @override
  String get profileSetupSubtitle =>
      'Used to tailor your 3D body model, BMI insights, and safe starting quests.';

  @override
  String get displayNameLabel => 'Display Name';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String bmiReadout(String bmi) {
    return 'BMI: $bmi';
  }

  @override
  String get fitnessLevelLabel => 'Experience Level';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get capabilitiesHeading => 'Your Capabilities (No Forced Limits)';

  @override
  String get canJumpQuestion =>
      'Comfortable with light jumping moves (e.g. Burpees)?';

  @override
  String get canPushupQuestion => 'Can you do 5+ standard floor push-ups?';

  @override
  String get jointSensitivitiesLabel => 'Joint Sensitivities (for 1-Tap Swap)';

  @override
  String get jointWrist => 'Wrist';

  @override
  String get jointArm => 'Arm / Elbow';

  @override
  String get jointShoulder => 'Shoulder';

  @override
  String get jointKnee => 'Knee';

  @override
  String get jointAnkle => 'Ankle';

  @override
  String get jointBack => 'Lower Back';

  @override
  String get awakeningTitle => 'System Awakening';

  @override
  String awakeningSubtitle(String gender) {
    return 'Caching your $gender 3D rig, skin, and 684-exercise catalog for offline gym use...';
  }

  @override
  String get enterDashboardBtn => 'Enter ORIXO-FIT';

  @override
  String dashboardGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String hunterRankBadge(String rank) {
    return 'RANK $rank';
  }

  @override
  String get activePlanTitle => 'Phase 0 Ready · 684 3D Offline Engine';

  @override
  String get activePlanSub => 'Gender-filtered rig cached • Dual Auth active';

  @override
  String get dailyQuestTitle => 'Solo Leveling Daily Quest';

  @override
  String get swapExerciseBtn => 'Swap';

  @override
  String get swapSheetTitle => 'Can\'t do this exercise? Swap safely';

  @override
  String get swapSheetSub =>
      'Pick the reason — ORIXO-FIT swaps it to an exercise targeting the same primary muscle safely:';

  @override
  String get swapReasonTooHard => 'Too Hard (Easier Tier)';

  @override
  String get swapReasonNoEquip => 'No Equipment Available';

  @override
  String swappedSuccess(String exercise) {
    return 'Swapped to: $exercise';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navGym => 'Gym';

  @override
  String get navQuests => 'Quests';

  @override
  String get navProfile => 'Profile';

  @override
  String get phase1ComingSoon =>
      'Phase 1: 684 3D Gym Builder & Smart Rest Timer';

  @override
  String get phase2ComingSoon => 'Phase 2: On-Device Camera AI Rep Counter';

  @override
  String get logoutBtn => 'Sign Out';

  @override
  String get languageSettingLabel => 'App Language';
}
