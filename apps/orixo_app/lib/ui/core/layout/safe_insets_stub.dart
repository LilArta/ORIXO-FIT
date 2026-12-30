import 'package:flutter/foundation.dart';

class WebSafeInsetsData {
  const WebSafeInsetsData({
    this.top = 0,
    this.bottom = 0,
    this.isIos = false,
    this.isStandalone = false,
    this.screenHeight = 0,
  });

  final double top;
  final double bottom;
  final bool isIos;
  final bool isStandalone;
  final double screenHeight;
}

WebSafeInsetsData readPlatformWebSafeInsets() => const WebSafeInsetsData();

VoidCallback registerPlatformKeyboardCloseListener(VoidCallback onClosed) {
  return () {};
}

VoidCallback registerPlatformStorageSyncListener(VoidCallback onChanged) {
  return () {};
}

VoidCallback registerPlatformGyroListener(
  void Function(double x, double y) onTilt,
) {
  return () {};
}

Future<String?> pickPlatformAvatarBase64() async => null;
