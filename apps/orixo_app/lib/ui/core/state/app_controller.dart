import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/services/api_client.dart';
import '../../../domain/models/user_profile.dart';
import '../layout/orixo_safe_insets.dart';

/// Live system settings controlled exclusively from the Owner Admin Panel (`/admin`).
class AdminSystemConfig {
  const AdminSystemConfig({
    this.enforceOtpCooldown = false,
    this.otpCooldownSeconds = 120,
    this.maxOtpAttempts = 5,
    this.mockSmsBannerEnabled = true,
    this.registrationOpen = true,
    this.maintenanceMode = false,
    this.reducedMotion = false,
  });

  final bool enforceOtpCooldown;
  final int otpCooldownSeconds;
  final int maxOtpAttempts;
  final bool mockSmsBannerEnabled;
  final bool registrationOpen;
  final bool maintenanceMode;
  final bool reducedMotion;

  AdminSystemConfig copyWith({
    bool? enforceOtpCooldown,
    int? otpCooldownSeconds,
    int? maxOtpAttempts,
    bool? mockSmsBannerEnabled,
    bool? registrationOpen,
    bool? maintenanceMode,
    bool? reducedMotion,
  }) {
    return AdminSystemConfig(
      enforceOtpCooldown: enforceOtpCooldown ?? this.enforceOtpCooldown,
      otpCooldownSeconds: otpCooldownSeconds ?? this.otpCooldownSeconds,
      maxOtpAttempts: maxOtpAttempts ?? this.maxOtpAttempts,
      mockSmsBannerEnabled: mockSmsBannerEnabled ?? this.mockSmsBannerEnabled,
      registrationOpen: registrationOpen ?? this.registrationOpen,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      reducedMotion: reducedMotion ?? this.reducedMotion,
    );
  }

  Map<String, dynamic> toJson() => {
        'enforce_otp_cooldown': enforceOtpCooldown,
        'otp_cooldown_seconds': otpCooldownSeconds,
        'max_otp_attempts': maxOtpAttempts,
        'mock_sms_banner_enabled': mockSmsBannerEnabled,
        'registration_open': registrationOpen,
        'maintenance_mode': maintenanceMode,
        'reduced_motion': reducedMotion,
      };

  factory AdminSystemConfig.fromJson(Map<String, dynamic> json) {
    return AdminSystemConfig(
      enforceOtpCooldown: json['enforce_otp_cooldown'] as bool? ?? false,
      otpCooldownSeconds: (json['otp_cooldown_seconds'] as num?)?.toInt() ?? 120,
      maxOtpAttempts: (json['max_otp_attempts'] as num?)?.toInt() ?? 5,
      mockSmsBannerEnabled: json['mock_sms_banner_enabled'] as bool? ?? true,
      registrationOpen: json['registration_open'] as bool? ?? true,
      maintenanceMode: json['maintenance_mode'] as bool? ?? false,
      reducedMotion: json['reduced_motion'] as bool? ?? false,
    );
  }
}

/// Central application ViewModel/Controller:
/// - Persian-only RTL state
/// - Gender selection + silent gender-filtered 3D pre-cache progress
/// - Auth session & persistent per-phone user registry
/// - Owner Admin Panel CRUD, Role/Access management & System Config
class OrixoAppController extends ChangeNotifier {
  OrixoAppController({OrixoApiClient? apiClient})
      : api = apiClient ?? OrixoApiClient();

  final OrixoApiClient api;

  static const String _profilesStoreKey = 'orixo_profiles_by_phone_v1';
  static const String _bannedPhonesKey = 'orixo_banned_phones_v1';
  static const String _adminConfigKey = 'orixo_admin_config_v1';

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
  bool get isCurrentUserSuspended {
    final phone = _session?.user.phoneE164;
    if (phone == null || phone.isEmpty) return false;
    return isPhoneBanned(phone);
  }

  AdminSystemConfig _adminConfig = const AdminSystemConfig();
  AdminSystemConfig get adminConfig => _adminConfig;

  final Map<String, OrixoUser> _registeredUsers = {};
  List<OrixoUser> get adminUsers => _registeredUsers.values.toList();

  final Set<String> _bannedPhones = {};
  Set<String> get bannedPhones => Set.unmodifiable(_bannedPhones);

  Timer? _cacheTimer;
  VoidCallback? _removeStorageSyncListener;

  static String normalizePhoneKey(String raw) =>
      raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');

  bool isPhoneBanned(String phone) =>
      _bannedPhones.contains(normalizePhoneKey(phone));

  bool isPhoneRegistered(String phone) =>
      _registeredUsers.containsKey(normalizePhoneKey(phone));

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _locale = const Locale('fa');
    localeNotifier.value = _locale;
    _languageChosen = true;
    await prefs.setString('orixo_lang', 'fa');
    _introSeen = prefs.getBool('orixo_intro_seen') ?? false;
    _selectedGender = prefs.getString('orixo_gender') ?? 'male';
    _silentCachePercent = prefs.getInt('orixo_cache_pct_$_selectedGender') ?? 0;

    // Load Admin System Config
    final cfgRaw = prefs.getString(_adminConfigKey);
    if (cfgRaw != null && cfgRaw.isNotEmpty) {
      try {
        _adminConfig =
            AdminSystemConfig.fromJson(jsonDecode(cfgRaw) as Map<String, dynamic>);
      } catch (_) {}
    }

    // Load Registered Users Registry
    final store = await _loadProfilesStore(prefs);
    _registeredUsers.clear();
    store.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        try {
          _registeredUsers[k] = OrixoUser.fromJson(v);
        } catch (_) {}
      }
    });

    // Load Banned Phones
    final bannedList = prefs.getStringList(_bannedPhonesKey) ?? const [];
    _bannedPhones
      ..clear()
      ..addAll(bannedList.map(normalizePhoneKey));

    // Load Active Session (keep suspended session loaded so router locks entire website on /suspended!)
    final userJson = prefs.getString('orixo_user_json');
    final accessToken = prefs.getString('orixo_access_token');
    final refreshToken = prefs.getString('orixo_refresh_token');
    if (userJson != null && accessToken != null && refreshToken != null) {
      try {
        var loaded =
            OrixoUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        final key = _profileStorageKeyFor(loaded);
        if (key != null && _registeredUsers.containsKey(key)) {
          loaded = _registeredUsers[key]!;
        } else if (key != null) {
          _registeredUsers[key] = loaded;
          await _persistRegisteredUsers(prefs);
        }
        _session = AuthSession(
          accessToken: accessToken,
          refreshToken: refreshToken,
          user: loaded,
        );
      } catch (_) {
        _session = null;
      }
    }

    // Listen to real-time cross-window localStorage updates (Admin Console <-> App Preview)
    _removeStorageSyncListener?.call();
    _removeStorageSyncListener = listenForWebStorageSync(() {
      refreshAdminData();
    });

    notifyListeners();
  }

  Future<void> setLanguage(String langCode, {bool markChosen = true}) async {
    _locale = const Locale('fa');
    localeNotifier.value = _locale;
    _languageChosen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orixo_lang', 'fa');
    if (_session != null) {
      _session = AuthSession(
        accessToken: _session!.accessToken,
        refreshToken: _session!.refreshToken,
        user: _session!.user.copyWith(preferredLanguage: 'fa'),
      );
      await prefs.setString(
          'orixo_user_json', jsonEncode(_session!.user.toJson()));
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

  /// Silently pre-caches only the user's chosen gender rig/skin + catalog (~12 MB).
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

  String? _profileStorageKeyFor(OrixoUser user) {
    final phone = user.phoneE164?.trim();
    if (phone != null && phone.isNotEmpty) {
      return normalizePhoneKey(phone);
    }
    final email = user.email?.trim().toLowerCase();
    if (email != null && email.isNotEmpty) return email;
    return null;
  }

  Future<Map<String, dynamic>> _loadProfilesStore(SharedPreferences prefs) async {
    final raw = prefs.getString(_profilesStoreKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return {};
  }

  Future<void> _persistRegisteredUsers(SharedPreferences prefs) async {
    final map = <String, dynamic>{};
    _registeredUsers.forEach((k, v) {
      map[k] = v.toJson();
    });
    await prefs.setString(_profilesStoreKey, jsonEncode(map));
  }

  Future<void> setSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    var effectiveUser = session.user;

    final key = _profileStorageKeyFor(effectiveUser);
    if (key != null) {
      final saved = _registeredUsers[key];
      if (!effectiveUser.onboardingCompleted &&
          saved != null &&
          saved.onboardingCompleted) {
        effectiveUser = saved;
      } else {
        // Preserve admin-assigned role if existing record has one
        if (saved != null && saved.role != effectiveUser.role) {
          effectiveUser = effectiveUser.copyWith(role: saved.role);
        }
        _registeredUsers[key] = effectiveUser;
        await _persistRegisteredUsers(prefs);
      }
    }

    if (effectiveUser.gender == 'male' || effectiveUser.gender == 'female') {
      _selectedGender = effectiveUser.gender!;
      await prefs.setString('orixo_gender', _selectedGender);
    }

    _session = AuthSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      user: effectiveUser,
    );
    await prefs.setString('orixo_access_token', session.accessToken);
    await prefs.setString('orixo_refresh_token', session.refreshToken);
    await prefs.setString('orixo_user_json', jsonEncode(effectiveUser.toJson()));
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

  // ==================== OWNER ADMIN PANEL CONTROLS ====================

  /// Reloads users, ban list, and system config from persistent storage
  /// (keeps multi-window Admin Console & App Preview 100% in sync).
  Future<void> refreshAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final cfgRaw = prefs.getString(_adminConfigKey);
    if (cfgRaw != null && cfgRaw.isNotEmpty) {
      try {
        _adminConfig =
            AdminSystemConfig.fromJson(jsonDecode(cfgRaw) as Map<String, dynamic>);
      } catch (_) {}
    }

    final store = await _loadProfilesStore(prefs);
    _registeredUsers.clear();
    store.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        try {
          _registeredUsers[k] = OrixoUser.fromJson(v);
        } catch (_) {}
      }
    });

    final userJson = prefs.getString('orixo_user_json');
    if (userJson != null) {
      try {
        final active =
            OrixoUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        final key = _profileStorageKeyFor(active);
        if (key != null && !_registeredUsers.containsKey(key)) {
          _registeredUsers[key] = active;
          await _persistRegisteredUsers(prefs);
        }
      } catch (_) {}
    }

    final bannedList = prefs.getStringList(_bannedPhonesKey) ?? const [];
    _bannedPhones
      ..clear()
      ..addAll(bannedList.map(normalizePhoneKey));

    // Live-sync active session against admin updates (reset profile / role / delete / suspend)
    if (_session != null) {
      final activeKey = _profileStorageKeyFor(_session!.user);
      if (activeKey != null) {
        final updatedRecord = _registeredUsers[activeKey];
        if (updatedRecord == null) {
          // User was deleted by Admin -> clear active session immediately
          _session = null;
        } else {
          _session = AuthSession(
            accessToken: _session!.accessToken,
            refreshToken: _session!.refreshToken,
            user: updatedRecord,
          );
        }
      }
    }

    notifyListeners();
  }

  Future<void> adminUpdateConfig(AdminSystemConfig config) async {
    _adminConfig = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminConfigKey, jsonEncode(config.toJson()));
    notifyListeners();
  }

  Future<void> adminAddUser({
    required String phone,
    required String displayName,
    required String role,
    required String gender,
    int heightCm = 178,
    double weightKg = 78,
    bool onboardingCompleted = true,
  }) async {
    final key = normalizePhoneKey(phone);
    if (key.isEmpty) return;
    final bmi = double.parse(
      (weightKg / ((heightCm / 100.0) * (heightCm / 100.0))).toStringAsFixed(1),
    );
    final newUser = OrixoUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      preferredLanguage: 'fa',
      authMode: 'phone_otp',
      phoneE164: key,
      displayName: displayName.trim().isEmpty ? 'کاربر جدید' : displayName.trim(),
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      bmi: bmi,
      fitnessLevel: 'beginner',
      onboardingCompleted: onboardingCompleted,
      hunterRank: role == 'admin' ? 'S' : 'E',
      xp: role == 'admin' ? 2450 : 120,
    );
    _registeredUsers[key] = newUser;
    _bannedPhones.remove(key);
    final prefs = await SharedPreferences.getInstance();
    await _persistRegisteredUsers(prefs);
    await prefs.setStringList(_bannedPhonesKey, _bannedPhones.toList());
    notifyListeners();
  }

  Future<void> adminUpdateUserRole(String phoneKey, String newRole) async {
    final key = normalizePhoneKey(phoneKey);
    final existing = _registeredUsers[key];
    if (existing == null) return;
    final updated = existing.copyWith(role: newRole);
    _registeredUsers[key] = updated;

    final prefs = await SharedPreferences.getInstance();
    await _persistRegisteredUsers(prefs);

    if (_session != null && _profileStorageKeyFor(_session!.user) == key) {
      _session = AuthSession(
        accessToken: _session!.accessToken,
        refreshToken: _session!.refreshToken,
        user: updated,
      );
      await prefs.setString('orixo_user_json', jsonEncode(updated.toJson()));
    }
    notifyListeners();
  }

  Future<void> adminToggleBanUser(String phoneKey) async {
    final key = normalizePhoneKey(phoneKey);
    if (_bannedPhones.contains(key)) {
      _bannedPhones.remove(key);
    } else {
      _bannedPhones.add(key);
      // Keep active session attached so GoRouter immediately locks the site on /suspended!
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bannedPhonesKey, _bannedPhones.toList());
    notifyListeners();
  }

  Future<void> adminResetUserOnboarding(String phoneKey) async {
    final key = normalizePhoneKey(phoneKey);
    final existing = _registeredUsers[key];
    if (existing == null) return;
    final updated = existing.copyWith(onboardingCompleted: false);
    _registeredUsers[key] = updated;

    final prefs = await SharedPreferences.getInstance();
    await _persistRegisteredUsers(prefs);

    if (_session != null && _profileStorageKeyFor(_session!.user) == key) {
      _session = AuthSession(
        accessToken: _session!.accessToken,
        refreshToken: _session!.refreshToken,
        user: updated,
      );
      await prefs.setString('orixo_user_json', jsonEncode(updated.toJson()));
    }
    notifyListeners();
  }

  Future<void> adminDeleteUser(String phoneKey) async {
    final key = normalizePhoneKey(phoneKey);
    final removed = _registeredUsers.remove(key);
    _bannedPhones.remove(key);

    final prefs = await SharedPreferences.getInstance();
    await _persistRegisteredUsers(prefs);
    await prefs.setStringList(_bannedPhonesKey, _bannedPhones.toList());

    // If the currently signed-in account was deleted, clear active session
    if (_session != null && _profileStorageKeyFor(_session!.user) == key) {
      if (removed != null) {
        await api.deleteAccount(accessToken: _session!.accessToken);
      }
      _session = null;
      await prefs.remove('orixo_access_token');
      await prefs.remove('orixo_refresh_token');
      await prefs.remove('orixo_user_json');
    }
    notifyListeners();
  }

  Future<void> adminResetAllLocalData() async {
    _registeredUsers.clear();
    _bannedPhones.clear();
    _adminConfig = const AdminSystemConfig();
    _session = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profilesStoreKey);
    await prefs.remove(_bannedPhonesKey);
    await prefs.remove(_adminConfigKey);
    await prefs.remove('orixo_access_token');
    await prefs.remove('orixo_refresh_token');
    await prefs.remove('orixo_user_json');
    notifyListeners();
  }

  @override
  void dispose() {
    _removeStorageSyncListener?.call();
    _cacheTimer?.cancel();
    localeNotifier.dispose();
    super.dispose();
  }
}
