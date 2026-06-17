import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class LockService {
  static const _lockChannel = MethodChannel('com.fokusin/lock');
  static const _phoneStateChannel = EventChannel('com.fokusin/phone_state');

  static Future<void> startLockTask() async {
    if (!defaultTargetPlatform.isAndroid) return;
    try {
      await _lockChannel.invokeMethod('startLockTask');
    } catch (_) {}
  }

  static Future<void> stopLockTask() async {
    if (!defaultTargetPlatform.isAndroid) return;
    try {
      await _lockChannel.invokeMethod('stopLockTask');
    } catch (_) {}
  }

  static Future<bool> isLockTaskActive() async {
    if (!defaultTargetPlatform.isAndroid) return false;
    try {
      return await _lockChannel.invokeMethod('isLockTaskActive') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Stream<String> get phoneStateStream {
    return _phoneStateChannel
        .receiveBroadcastStream()
        .map((event) => (event as Map)['state'] as String);
  }
}

extension _Platform on TargetPlatform {
  bool get isAndroid => this == TargetPlatform.android;
}
