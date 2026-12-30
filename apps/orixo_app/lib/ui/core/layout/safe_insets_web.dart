import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import 'safe_insets_stub.dart';
export 'safe_insets_stub.dart' show WebSafeInsetsData;

@JS('__orixoReadSafeInsets')
external JSString? _jsReadSafeInsets();

@JS('__orixoAddKeyboardCloseListener')
external void _jsAddKeyboardCloseListener(JSFunction cb);

@JS('__orixoRemoveKeyboardCloseListener')
external void _jsRemoveKeyboardCloseListener(JSFunction cb);

WebSafeInsetsData readPlatformWebSafeInsets() {
  try {
    final raw = _jsReadSafeInsets()?.toDart;
    if (raw == null || raw.isEmpty) return const WebSafeInsetsData();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return WebSafeInsetsData(
      top: (map['top'] as num?)?.toDouble() ?? 0,
      bottom: (map['bottom'] as num?)?.toDouble() ?? 0,
      isIos: map['isIos'] as bool? ?? false,
      isStandalone: map['isStandalone'] as bool? ?? false,
      screenHeight: (map['screenHeight'] as num?)?.toDouble() ?? 0,
    );
  } catch (_) {
    return const WebSafeInsetsData();
  }
}

VoidCallback registerPlatformKeyboardCloseListener(VoidCallback onClosed) {
  try {
    final jsFn = (() {
      onClosed();
    }).toJS;
    _jsAddKeyboardCloseListener(jsFn);
    return () {
      try {
        _jsRemoveKeyboardCloseListener(jsFn);
      } catch (_) {}
    };
  } catch (_) {
    return () {};
  }
}
