class OrixoUser {
  const OrixoUser({
    required this.id,
    required this.role,
    required this.preferredLanguage,
    required this.authMode,
    this.phoneE164,
    this.username,
    this.email,
    this.displayName,
    this.gender,
    this.heightCm,
    this.weightKg,
    this.bmi,
    this.fitnessLevel = 'beginner',
    this.canDoJumping = true,
    this.canDoStandardPushups = false,
    this.jointSensitivities = const [],
    this.onboardingCompleted = false,
    this.hunterRank = 'E',
    this.xp = 0,
    this.streakDays = 0,
    this.prCount = 0,
    this.adherencePercent = 0,
  });

  final String id;
  final String role;
  final String preferredLanguage;
  final String authMode;
  final String? phoneE164;
  final String? username;
  final String? email;
  final String? displayName;
  final String? gender;
  final int? heightCm;
  final double? weightKg;
  final double? bmi;
  final String fitnessLevel;
  final bool canDoJumping;
  final bool canDoStandardPushups;
  final List<String> jointSensitivities;
  final bool onboardingCompleted;
  final String hunterRank;
  final int xp;
  final int streakDays;
  final int prCount;
  final int adherencePercent;

  String get effectiveName {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!;
    }
    if (username != null && username!.trim().isNotEmpty) {
      return username!;
    }
    return preferredLanguage == 'fa' ? 'شکارچی' : 'Hunter';
  }

  factory OrixoUser.fromJson(Map<String, dynamic> json) {
    final joints = (json['joint_sensitivities'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];

    return OrixoUser(
      id: json['id']?.toString() ?? 'local-user',
      role: json['role']?.toString() ?? 'athlete',
      preferredLanguage: json['preferred_language']?.toString() ?? 'fa',
      authMode: json['auth_mode']?.toString() ?? 'phone_otp',
      phoneE164: json['phone_e164']?.toString(),
      username: json['username']?.toString(),
      email: json['email']?.toString(),
      displayName: json['display_name']?.toString(),
      gender: json['gender']?.toString(),
      heightCm: (json['height_cm'] as num?)?.toInt(),
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      bmi: (json['bmi'] as num?)?.toDouble(),
      fitnessLevel: json['fitness_level']?.toString() ?? 'beginner',
      canDoJumping: json['can_do_jumping'] as bool? ?? true,
      canDoStandardPushups: json['can_do_standard_pushups'] as bool? ?? false,
      jointSensitivities: joints,
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      hunterRank: json['hunter_rank']?.toString() ?? 'E',
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      prCount: (json['pr_count'] as num?)?.toInt() ?? 0,
      adherencePercent: (json['adherence_percent'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'preferred_language': preferredLanguage,
        'auth_mode': authMode,
        'phone_e164': phoneE164,
        'username': username,
        'email': email,
        'display_name': displayName,
        'gender': gender,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'bmi': bmi,
        'fitness_level': fitnessLevel,
        'can_do_jumping': canDoJumping,
        'can_do_standard_pushups': canDoStandardPushups,
        'joint_sensitivities': jointSensitivities,
        'onboarding_completed': onboardingCompleted,
        'hunter_rank': hunterRank,
        'xp': xp,
        'streak_days': streakDays,
        'pr_count': prCount,
        'adherence_percent': adherencePercent,
      };

  OrixoUser copyWith({
    String? role,
    String? preferredLanguage,
    String? displayName,
    String? gender,
    int? heightCm,
    double? weightKg,
    double? bmi,
    String? fitnessLevel,
    bool? canDoJumping,
    bool? canDoStandardPushups,
    List<String>? jointSensitivities,
    bool? onboardingCompleted,
    String? hunterRank,
    int? xp,
    int? streakDays,
    int? prCount,
    int? adherencePercent,
  }) {
    return OrixoUser(
      id: id,
      role: role ?? this.role,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      authMode: authMode,
      phoneE164: phoneE164,
      username: username,
      email: email,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bmi: bmi ?? this.bmi,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      canDoJumping: canDoJumping ?? this.canDoJumping,
      canDoStandardPushups: canDoStandardPushups ?? this.canDoStandardPushups,
      jointSensitivities: jointSensitivities ?? this.jointSensitivities,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      hunterRank: hunterRank ?? this.hunterRank,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      prCount: prCount ?? this.prCount,
      adherencePercent: adherencePercent ?? this.adherencePercent,
    );
  }
}

class OtpDispatchResult {
  const OtpDispatchResult({
    required this.phoneE164,
    required this.expiresInSeconds,
    this.retryAfterSeconds = 120,
    this.devOtpPreview,
  });

  final String phoneE164;
  final int expiresInSeconds;
  final int retryAfterSeconds;
  final String? devOtpPreview;
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final OrixoUser user;
}
