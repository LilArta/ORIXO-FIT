import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../domain/models/user_profile.dart';

class OrixoApiException implements Exception {
  OrixoApiException(this.message, {this.retryAfterSeconds});
  final String message;
  final int? retryAfterSeconds;

  @override
  String toString() => message;
}

/// API client communicating with the Rust Axum backend.
/// Automatically falls back to local preview auth if the API server is offline
/// (useful for standalone PWA UI testing before backend deployment).
class OrixoApiClient {
  OrixoApiClient({
    String? baseUrl,
    http.Client? httpClient,
  })  : baseUrl = baseUrl ??
            const String.fromEnvironment('API_BASE_URL', defaultValue: '/api/v1'),
        _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;
  String? _lastLocalOtp;
  final Map<String, DateTime> _localCooldownUntil = {};

  static const int otpCooldownSeconds = 120;
  // Disabled during local/preview testing so repeated login/logout works immediately.
  static const bool enforceLocalCooldown = false;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<OtpDispatchResult> requestOtp({
    required String phone,
    required String language,
  }) async {
    try {
      final resp = await _http
          .post(
            _uri('/auth/otp/request'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': phone, 'language': language}),
          )
          .timeout(const Duration(seconds: 4));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final retryAfter =
            (data['retry_after_seconds'] as num?)?.toInt() ?? otpCooldownSeconds;
        _localCooldownUntil[phone] =
            DateTime.now().add(Duration(seconds: retryAfter));
        return OtpDispatchResult(
          phoneE164: data['phone_e164']?.toString() ?? phone,
          expiresInSeconds: (data['expires_in_seconds'] as num?)?.toInt() ?? 180,
          retryAfterSeconds: retryAfter,
          devOtpPreview: data['dev_otp_preview']?.toString(),
        );
      }
      final backendErr = _tryExtractBackendErrorDetails(resp.body);
      if (backendErr != null) {
        throw OrixoApiException(
          backendErr.message,
          retryAfterSeconds: backendErr.retryAfterSeconds,
        );
      }
      throw const FormatException('Static host or offline backend');
    } on OrixoApiException {
      rethrow;
    } catch (_) {
      // Offline/preview fallback (5-digit OTP; cooldown toggled via enforceLocalCooldown)
      final now = DateTime.now();
      if (enforceLocalCooldown) {
        final until = _localCooldownUntil[phone];
        if (until != null && until.isAfter(now)) {
          final remaining =
              until.difference(now).inSeconds.clamp(1, otpCooldownSeconds);
          throw OrixoApiException(
            'برای دریافت مجدد کد تایید لطفاً $remaining ثانیه صبر کنید.',
            retryAfterSeconds: remaining,
          );
        }
      }
      final code = (10000 + Random.secure().nextInt(90000)).toString();
      _lastLocalOtp = code;
      _localCooldownUntil[phone] =
          now.add(const Duration(seconds: otpCooldownSeconds));
      return OtpDispatchResult(
        phoneE164: phone,
        expiresInSeconds: 180,
        retryAfterSeconds: otpCooldownSeconds,
        devOtpPreview: code,
      );
    }
  }

  Future<AuthSession> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final resp = await _http
          .post(
            _uri('/auth/otp/verify'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': phone, 'code': code}),
          )
          .timeout(const Duration(seconds: 4));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return AuthSession(
          accessToken: data['access_token'].toString(),
          refreshToken: data['refresh_token'].toString(),
          user: OrixoUser.fromJson(data['user'] as Map<String, dynamic>),
        );
      }
      final backendErr = _tryExtractBackendError(resp.body);
      if (backendErr != null) {
        throw OrixoApiException(backendErr);
      }
      throw const FormatException('Static host or offline backend');
    } on OrixoApiException {
      rethrow;
    } catch (_) {
      if (_lastLocalOtp != null && code.trim() != _lastLocalOtp) {
        throw OrixoApiException('کد تایید نادرست است');
      }
      return AuthSession(
        accessToken: 'local-preview-access-token',
        refreshToken: 'local-preview-refresh-token',
        user: OrixoUser(
          id: 'local-fa-user',
          role: 'athlete',
          preferredLanguage: 'fa',
          authMode: 'phone_otp',
          phoneE164: phone,
          hunterRank: 'E',
          xp: 120,
        ),
      );
    }
  }

  Future<AuthSession> registerEmail({
    required String username,
    required String email,
    required String password,
    required String language,
  }) async {
    try {
      final resp = await _http
          .post(
            _uri('/auth/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
              'language': language,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return AuthSession(
          accessToken: data['access_token'].toString(),
          refreshToken: data['refresh_token'].toString(),
          user: OrixoUser.fromJson(data['user'] as Map<String, dynamic>),
        );
      }
      throw OrixoApiException(_extractError(resp.body));
    } on OrixoApiException {
      rethrow;
    } catch (_) {
      return AuthSession(
        accessToken: 'local-preview-access-token',
        refreshToken: 'local-preview-refresh-token',
        user: OrixoUser(
          id: 'local-en-user',
          role: 'athlete',
          preferredLanguage: language,
          authMode: 'email_password',
          username: username,
          email: email,
          displayName: username,
          hunterRank: 'E',
          xp: 120,
        ),
      );
    }
  }

  Future<AuthSession> loginEmail({
    required String identifier,
    required String password,
  }) async {
    try {
      final resp = await _http
          .post(
            _uri('/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'identifier': identifier, 'password': password}),
          )
          .timeout(const Duration(seconds: 4));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return AuthSession(
          accessToken: data['access_token'].toString(),
          refreshToken: data['refresh_token'].toString(),
          user: OrixoUser.fromJson(data['user'] as Map<String, dynamic>),
        );
      }
      throw OrixoApiException(_extractError(resp.body));
    } on OrixoApiException {
      rethrow;
    } catch (_) {
      return AuthSession(
        accessToken: 'local-preview-access-token',
        refreshToken: 'local-preview-refresh-token',
        user: OrixoUser(
          id: 'local-en-user',
          role: 'athlete',
          preferredLanguage: 'en',
          authMode: 'email_password',
          username: identifier,
          email: identifier.contains('@') ? identifier : '$identifier@orixo.fit',
          displayName: identifier,
          hunterRank: 'E',
          xp: 120,
        ),
      );
    }
  }

  Future<OrixoUser> updateOnboarding({
    required String accessToken,
    required OrixoUser currentUser,
    required String displayName,
    required String gender,
    required int heightCm,
    required double weightKg,
    required String fitnessLevel,
    required bool canDoJumping,
    required bool canDoStandardPushups,
    required List<String> jointSensitivities,
  }) async {
    final bmi = double.parse(
      (weightKg / ((heightCm / 100.0) * (heightCm / 100.0))).toStringAsFixed(1),
    );
    try {
      final resp = await _http
          .patch(
            _uri('/me/onboarding'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: jsonEncode({
              'display_name': displayName,
              'gender': gender,
              'height_cm': heightCm,
              'weight_kg': weightKg,
              'fitness_level': fitnessLevel,
              'can_do_jumping': canDoJumping,
              'can_do_standard_pushups': canDoStandardPushups,
              'joint_sensitivities': jointSensitivities,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return OrixoUser.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
      }
      throw OrixoApiException(_extractError(resp.body));
    } catch (_) {
      return currentUser.copyWith(
        displayName: displayName,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
        bmi: bmi,
        fitnessLevel: fitnessLevel,
        canDoJumping: canDoJumping,
        canDoStandardPushups: canDoStandardPushups,
        jointSensitivities: jointSensitivities,
        onboardingCompleted: true,
      );
    }
  }

  Future<void> deleteAccount({required String accessToken}) async {
    try {
      await _http
          .delete(
            _uri('/me'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      // Offline/static preview fallback succeeds locally
    }
  }

  ({String message, int? retryAfterSeconds})? _tryExtractBackendErrorDetails(
    String body,
  ) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final err = decoded['error'];
        if (err is Map<String, dynamic> && err['message'] != null) {
          return (
            message: err['message'].toString(),
            retryAfterSeconds: (err['retry_after_seconds'] as num?)?.toInt(),
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String? _tryExtractBackendError(String body) {
    return _tryExtractBackendErrorDetails(body)?.message;
  }

  String _extractError(String body) {
    return _tryExtractBackendError(body) ?? 'Request failed';
  }
}
