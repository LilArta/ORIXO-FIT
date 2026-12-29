// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'اوریکسوفیت';

  @override
  String get selectLanguageTitle => 'زبان اپلیکیشن را انتخاب کنید';

  @override
  String get selectLanguageSubtitle =>
      'هر زمان بخواهید می‌توانید از تنظیمات بین فارسی و انگلیسی تغییر دهید.';

  @override
  String get continueBtn => 'ادامه';

  @override
  String get nextBtn => 'بعدی';

  @override
  String get backBtn => 'قبلی';

  @override
  String get getStartedBtn => 'شروع کنیم';

  @override
  String get skipBtn => 'رد کردن';

  @override
  String get maleLabel => 'مرد';

  @override
  String get femaleLabel => 'زن';

  @override
  String genderRigChip(String gender) {
    return 'مدل ۳ بعدی: $gender';
  }

  @override
  String silentCacheProgress(int percent) {
    return 'کش مخفی ۳ بعدی: $percent٪';
  }

  @override
  String silentCacheReady(String mb) {
    return 'پک آفلاین ۳ بعدی آماده ($mb مگابایت)';
  }

  @override
  String get slide1Title => '۶۸۴ حرکت ۳ بعدی\nآفلاین در باشگاه';

  @override
  String get slide1Subtitle =>
      'مدل بدن مرد و زن، چرخش ۳۶۰ درجه، تمرکز روی عضله هدف و مقایسه فرم صحیح با اشتباهات رایج.';

  @override
  String get slide2Title => 'سولو لولینگ با\nهوش مصنوعی دوربین';

  @override
  String get slide2Subtitle =>
      'شمارش ۱۰۰٪ آفلاین تکرارهای با دامنه حرکتی کامل در خانه و ارتقای رنک شخصی شما از E تا S.';

  @override
  String get slide3Title => 'پنل مربی، رژیم غذایی\nو لیدربورد ماهانه';

  @override
  String get slide3Subtitle =>
      'با کد پروفایل مربی برنامه‌تان را فوری دریافت کنید یا برنامه تمرینی اختصاصی خودتان را بسازید.';

  @override
  String get loginTitleEn => 'ورود به اوریکسوفیت';

  @override
  String get registerTitleEn => 'ساخت حساب کاربری';

  @override
  String get switchToRegister => 'حساب ندارید؟ ثبت‌نام کنید';

  @override
  String get switchToLogin => 'حساب دارید؟ وارد شوید';

  @override
  String get usernameLabel => 'نام کاربری';

  @override
  String get emailLabel => 'ایمیل';

  @override
  String get identifierLabel => 'نام کاربری یا ایمیل';

  @override
  String get passwordLabel => 'رمز عبور (حداقل ۸ کاراکتر)';

  @override
  String get loginBtn => 'ورود';

  @override
  String get registerBtn => 'ثبت‌نام';

  @override
  String get loginTitleFa => 'ورود با شماره موبایل';

  @override
  String get phoneLabel => 'شماره موبایل (مثلاً 09123456789)';

  @override
  String get sendOtpBtn => 'دریافت کد تایید';

  @override
  String get verifyOtpBtn => 'تایید و ادامه';

  @override
  String get otpCodeLabel => 'کد تایید ۶ رقمی';

  @override
  String get devOtpBannerTitle => 'کد تایید نمایشی (تا زمان اتصال پنل پیامک)';

  @override
  String devOtpTapFill(String code) {
    return 'برای تکمیل خودکار لمس کنید: $code';
  }

  @override
  String get profileSetupTitle => 'ساخت پروفایل ورزشی شما';

  @override
  String get profileSetupSubtitle =>
      'برای تنظیم مدل ۳ بعدی، محاسبه BMI و پیشنهاد حرکات ایمن متناسب با توانمندی شما.';

  @override
  String get displayNameLabel => 'نام نمایشی';

  @override
  String get heightLabel => 'قد (سانتی‌متر)';

  @override
  String get weightLabel => 'وزن (کیلوگرم)';

  @override
  String bmiReadout(String bmi) {
    return 'شاخص BMI: $bmi';
  }

  @override
  String get fitnessLevelLabel => 'سطح فعلی آمادگی';

  @override
  String get levelBeginner => 'مبتدی';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'حرفه‌ای';

  @override
  String get capabilitiesHeading => 'توانمندی‌های شما (بدون محدودیت اجباری)';

  @override
  String get canJumpQuestion =>
      'حرکات پرشی سبک (مثل برپی) را می‌توانید انجام دهید؟';

  @override
  String get canPushupQuestion => 'می‌توانید ۵ شنای استاندارد روی زمین بزنید؟';

  @override
  String get jointSensitivitiesLabel => 'حساسیت مفاصل (برای جایگزینی تک‌لمسی)';

  @override
  String get jointWrist => 'مچ دست';

  @override
  String get jointArm => 'بازو / آرنج';

  @override
  String get jointShoulder => 'شانه';

  @override
  String get jointKnee => 'زانو';

  @override
  String get jointAnkle => 'مچ پا';

  @override
  String get jointBack => 'کمر';

  @override
  String get awakeningTitle => 'بیداری سیستم';

  @override
  String awakeningSubtitle(String gender) {
    return 'در حال ذخیره مدل ۳ بعدی $gender و کاتالوگ ۶۸۴ حرکت برای اجرای آفلاین در باشگاه...';
  }

  @override
  String get enterDashboardBtn => 'ورود به اوریکسوفیت';

  @override
  String dashboardGreeting(String name) {
    return 'سلام $name';
  }

  @override
  String hunterRankBadge(String rank) {
    return 'رنک $rank';
  }

  @override
  String get activePlanTitle => 'فاز ۰ آماده • موتور ۶۸۴ حرکت ۳ بعدی';

  @override
  String get activePlanSub => 'مدل جنسیت شما کش شد • ورود دوزبانه فعال است';

  @override
  String get dailyQuestTitle => 'مأموریت روزانه سولو لولینگ';

  @override
  String get swapExerciseBtn => 'جایگزین';

  @override
  String get swapSheetTitle => 'این حرکت را نمی‌توانید بزنید؟ جایگزین ایمن';

  @override
  String get swapSheetSub =>
      'دلیلش را انتخاب کنید تا حرکتی با همان عضله هدف و بدون فشار روی مفصل جایگزین شود:';

  @override
  String get swapReasonTooHard => 'خیلی سخته (سطح ساده‌تر)';

  @override
  String get swapReasonNoEquip => 'وسیله/دستگاهش نیست';

  @override
  String swappedSuccess(String exercise) {
    return 'جایگزین شد با: $exercise';
  }

  @override
  String get navHome => 'خانه';

  @override
  String get navGym => 'باشگاه';

  @override
  String get navQuests => 'مأموریت';

  @override
  String get navProfile => 'پروفایل';

  @override
  String get phase1ComingSoon =>
      'فاز ۱: برنامه‌ساز باشگاهی ۶۸۴ حرکت ۳ بعدی و تایمر هوشمند';

  @override
  String get phase2ComingSoon =>
      'فاز ۲: شمارشگر تکرار با هوش مصنوعی دوربین روی گوشی';

  @override
  String get logoutBtn => 'خروج از حساب';

  @override
  String get languageSettingLabel => 'زبان اپلیکیشن';
}
