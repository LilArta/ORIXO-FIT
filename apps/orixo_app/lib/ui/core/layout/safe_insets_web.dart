import 'dart:async';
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

@JS('__orixoAddStorageSyncListener')
external void _jsAddStorageSyncListener(JSFunction cb);

@JS('__orixoRemoveStorageSyncListener')
external void _jsRemoveStorageSyncListener(JSFunction cb);

@JS('__orixoAddGyroListener')
external void _jsAddGyroListener(JSFunction cb);

@JS('__orixoRemoveGyroListener')
external void _jsRemoveGyroListener(JSFunction cb);

@JS('__orixoPickAvatarImage')
external void _jsPickAvatarImage(JSFunction onDone);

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

VoidCallback registerPlatformStorageSyncListener(VoidCallback onChanged) {
  try {
    final jsFn = (() {
      onChanged();
    }).toJS;
    _jsAddStorageSyncListener(jsFn);
    return () {
      try {
        _jsRemoveStorageSyncListener(jsFn);
      } catch (_) {}
    };
  } catch (_) {
    return () {};
  }
}

VoidCallback registerPlatformGyroListener(
  void Function(double x, double y) onTilt,
) {
  try {
    final jsFn = ((JSNumber nx, JSNumber ny) {
      onTilt(nx.toDartDouble, ny.toDartDouble);
    }).toJS;
    _jsAddGyroListener(jsFn);
    return () {
      try {
        _jsRemoveGyroListener(jsFn);
      } catch (_) {}
    };
  } catch (_) {
    return () {};
  }
}

Future<String?> pickPlatformAvatarBase64() {
  final completer = Completer<String?>();
  try {
    final cb = ((JSString result) {
      final raw = result.toDart;
      if (!completer.isCompleted) {
        completer.complete(raw.isEmpty ? null : raw);
      }
    }).toJS;
    _jsPickAvatarImage(cb);
  } catch (_) {
    if (!completer.isCompleted) completer.complete(null);
  }
  return completer.future;
}
