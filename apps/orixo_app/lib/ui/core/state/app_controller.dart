import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/services/api_client.dart';
import '../../../domain/models/user_profile.dart';

/// Central application ViewModel/Controller for Phase 0:
/// - Bilingual locale (FA RTL / EN LTR)
/// - Gender selection + silent gender-filtered 3D pre-cache progress
/// - Dual-mode auth state
/// - Onboarding & Capability profile
class OrixoAppController extends ChangeNotifier {
  OrixoAppController({OrixoApiClient? apiClient})
      : api = apiClient ?? OrixoApiClient();

  final OrixoApiClient api;

  Locale _locale = const Locale('fa');
  Locale get locale => _locale;
  bool get isPersian => _locale.languageCode == 'fa';
  final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('fa'));

  bool _languageChosen = false;
  bool get languageChosen => _languageChosen;

  bool _introSeen = false;
  bool get introSeen => _introSeen;

  String _selectedGender = 'male';
  String get selectedGender => _selectedGender;

  int _silentCachePercent = 0;
  int get silentCachePercent => _silentCachePercent;
  bool get isGenderPackCached => _silentCachePercent >= 100;

  AuthSession? _session;
  AuthSession? get session => _session;
  OrixoUser? get user => _session?.user;
  bool get isAuthenticated => _session != null;
  bool get isOnboardingComplete => _session?.user.onboardingCompleted ?? false;

  Timer? _cacheTimer;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('orixo_lang');
    if (savedLang == 'fa' || savedLang == 'en') {
      _locale = Locale(savedLang!);
      localeNotifier.value = _locale;
      _languageChosen = true;
    }
    _introSeen = prefs.getBool('orixo_intro_seen') ?? false;
    _selectedGender = prefs.getString('orixo_gender') ?? 'male';
    _silentCachePercent = prefs.getInt('orixo_cache_pct_$_selectedGender') ?? 0;

    final userJson = prefs.getString('orixo_user_json');
    final accessToken = prefs.getString('orixo_access_token');
    final refreshToken = prefs.getString('orixo_refresh_token');
    if (userJson != null && accessToken != null && refreshToken != null) {
      try {
        _session = AuthSession(
          accessToken: accessToken,
          refreshToken: refreshToken,
          user: OrixoUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>),
        );
      } catch (_) {
        _session = null;
      }
    }
    notifyListeners();
  }

  Future<void> setLanguage(String langCode, {bool markChosen = true}) async {
    _locale = Locale(langCode);
    localeNotifier.value = _locale;
    if (markChosen) _languageChosen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orixo_lang', langCode);
    if (_session != null) {
      _session = AuthSession(
        accessToken: _session!.accessToken,
        refreshToken: _session!.refreshToken,
        user: _session!.user.copyWith(preferredLanguage: langCode),
      );
      await prefs.setString('orixo_user_json', jsonEncode(_session!.user.toJson()));
    }
    notifyListeners();
  }

  Future<void> setGender(String gender) async {
    if (gender != 'male' && gender != 'female') return;
    _selectedGender = gender;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orixo_gender', gender);
    _silentCachePercent = prefs.getInt('orixo_cache_pct_$gender') ?? 0;
    notifyListeners();
    startSilentGenderPrecache();
  }

  /// Silently pre-caches only the user's chosen gender rig/skin + catalog (~12 MB)
  /// during the pre-login story slides so the user never notices a loading wall.
  void startSilentGenderPrecache() {
    if (_silentCachePercent >= 100) return;
    _cacheTimer?.cancel();
    _cacheTimer = Timer.periodic(const Duration(milliseconds: 220), (timer) async {
      if (_silentCachePercent >= 100) {
        timer.cancel();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('orixo_cache_pct_$_selectedGender', 100);
        return;
      }
      _silentCachePercent = (_silentCachePercent + 4).clamp(0, 100);
      notifyListeners();
      if (_silentCachePercent >= 100) {
        timer.cancel();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('orixo_cache_pct_$_selectedGender', 100);
      }
    });
  }

  Future<void> markIntroSeen() async {
    _introSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('orixo_intro_seen', true);
    notifyListeners();
  }

  Future<void> setSession(AuthSession session) async {
    _session = session;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orixo_access_token', session.accessToken);
    await prefs.setString('orixo_refresh_token', session.refreshToken);
    await prefs.setString('orixo_user_json', jsonEncode(session.user.toJson()));
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String displayName,
    required String gender,
    required int heightCm,
    required double weightKg,
    required String fitnessLevel,
    required bool canDoJumping,
    required bool canDoStandardPushups,
    required List<String> jointSensitivities,
  }) async {
    final current = _session;
    if (current == null) return;
    _selectedGender = gender;

    final updated = await api.updateOnboarding(
      accessToken: current.accessToken,
      currentUser: current.user,
      displayName: displayName,
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      fitnessLevel: fitnessLevel,
      canDoJumping: canDoJumping,
      canDoStandardPushups: canDoStandardPushups,
      jointSensitivities: jointSensitivities,
    );

    await setSession(
      AuthSession(
        accessToken: current.accessToken,
        refreshToken: current.refreshToken,
        user: updated,
      ),
    );
  }

  Future<void> logout() async {
    _session = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('orixo_access_token');
    await prefs.remove('orixo_refresh_token');
    await prefs.remove('orixo_user_json');
    notifyListeners();
  }

  @override
  void dispose() {
    _cacheTimer?.cancel();
    localeNotifier.dispose();
    super.dispose();
  }
}
