import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'safe_insets_stub.dart'
    if (dart.library.js_interop) 'safe_insets_web.dart' as platform_insets;

/// Resolved safe-area metrics across iOS Safari, iOS Standalone PWA (Dynamic Island blur),
/// Android, and Desktop.
class OrixoSafeMetrics {
  const OrixoSafeMetrics({
    required this.top,
    required this.bottom,
    required this.isIosPwa,
  });

  /// Top clearance that guarantees header buttons & banners stay below
  /// iPhone Dynamic Island / status-bar translucent blur in PWA mode.
  final double top;

  /// Bottom clearance above home indicator without leaving a phantom Safari bar gap.
  final double bottom;

  final bool isIosPwa;

  static OrixoSafeMetrics of(BuildContext context) {
    final media = MediaQuery.paddingOf(context);
    final web = kIsWeb
        ? platform_insets.readPlatformWebSafeInsets()
        : const platform_insets.WebSafeInsetsData();

    final isIosPwa = web.isIos && web.isStandalone;
    double resolvedTop = math.max(media.top, web.top);
    double resolvedBottom = math.max(media.bottom, web.bottom);

    if (isIosPwa) {
      // Dynamic Island iPhones (14 Pro / 15 / 16 / 17 Pro, screenHeight >= 852)
      // render a translucent top blur zone (~59-64pt) in standalone PWA.
      final dynamicIslandFloor = web.screenHeight >= 840 ? 64.0 : 50.0;
      resolvedTop = math.max(resolvedTop, dynamicIslandFloor) + 12.0;
      // Keep bottom tight right above the home indicator so Intro/Navbar sit low cleanly.
      resolvedBottom = resolvedBottom > 0 ? math.min(resolvedBottom, 24.0) : 14.0;
    } else if (web.isIos) {
      // iOS Safari browser tab
      resolvedTop = math.max(resolvedTop, 16.0);
      resolvedBottom = math.max(resolvedBottom, 10.0);
    } else {
      // Native iOS/Android or Desktop
      resolvedTop = resolvedTop > 0 ? resolvedTop + 8.0 : 16.0;
      resolvedBottom = math.max(resolvedBottom, 12.0);
    }

    return OrixoSafeMetrics(
      top: resolvedTop,
      bottom: resolvedBottom,
      isIosPwa: isIosPwa,
    );
  }
}

/// Registers a callback fired when the iOS Safari/PWA keyboard closes
/// (e.g. user taps the iOS keyboard toolbar checkmark `✓` / Done button).
VoidCallback listenForWebKeyboardDismiss(VoidCallback onClosed) {
  if (!kIsWeb) return () {};
  return platform_insets.registerPlatformKeyboardCloseListener(onClosed);
}

/// Registers a callback fired immediately when another browser window/tab
/// (e.g. Owner Admin Console) mutates localStorage.
VoidCallback listenForWebStorageSync(VoidCallback onChanged) {
  if (!kIsWeb) return () {};
  return platform_insets.registerPlatformStorageSyncListener(onChanged);
}

/// Registers a callback for real mobile gyroscope/tilt parallax (normalized -1..+1).
VoidCallback listenForWebGyroTilt(void Function(double x, double y) onTilt) {
  if (!kIsWeb) return () {};
  return platform_insets.registerPlatformGyroListener(onTilt);
}

/// Opens native photo gallery/file picker on Web/iOS PWA and returns a compact
/// 256x256 center-cropped JPEG base64 string (or null if cancelled).
Future<String?> pickAvatarPhotoBase64() {
  if (!kIsWeb) return Future.value(null);
  return platform_insets.pickPlatformAvatarBase64();
}
