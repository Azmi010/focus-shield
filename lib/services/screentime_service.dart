import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class ScreenTimeService {
  static const MethodChannel _channel = MethodChannel('com.lomba.focusshield/screentime');

  static final StreamController<Map<String, dynamic>> _timeUpdateController = 
      StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get onTimeUpdate => _timeUpdateController.stream;

  static bool _isInitialized = false;

  static void init() {
    if (_isInitialized) return;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onTimeUpdate') {
        final Map<dynamic, dynamic>? args = call.arguments as Map<dynamic, dynamic>?;
        if (args != null) {
          _timeUpdateController.add(Map<String, dynamic>.from(args));
        }
      }
    });
    _isInitialized = true;
  }

  /// Starts the background tracking service.
  static Future<bool> startService({
    required int limitMinutes,
    required String pin,
    String limitType = 'daily',
    int limitHours = 60,
  }) async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('startService', {
        'limitType': limitType,
        'limitMinutes': limitMinutes,
        'limitHours': limitHours,
        'pin': pin,
      });
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Stops the background tracking service.
  static Future<bool> stopService() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('stopService');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Checks if the background tracking service is active.
  static Future<bool> isServiceRunning() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('isServiceRunning');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Checks if the application has System Alert Window overlay permission.
  static Future<bool> checkOverlayPermission() async {
    if (!Platform.isAndroid) return true; // Non-Android doesn't need overlay
    try {
      final bool? result = await _channel.invokeMethod<bool>('checkOverlayPermission');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Opens the settings screen to request overlay permission.
  static Future<void> requestOverlayPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } on PlatformException catch (e) {
      debugPrint("Failed to request overlay permission: ${e.message}");
    }
  }

  /// Checks if the application has Usage Stats (Usage Access) permission.
  static Future<bool> checkUsageStatsPermission() async {
    if (!Platform.isAndroid) return true;
    try {
      final bool? result = await _channel.invokeMethod<bool>('checkUsageStatsPermission');
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Opens the settings screen to request usage statistics access.
  static Future<void> requestUsageStatsPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestUsageStatsPermission');
    } on PlatformException catch (e) {
      debugPrint("Failed to request usage stats permission: ${e.message}");
    }
  }

  static Future<Map<String, dynamic>> getScreenTimeToday() async {
    if (!Platform.isAndroid) {
      return {'secondsToday': 0, 'limitSeconds': 3600, 'isLocked': false};
    }
    try {
      final Map<dynamic, dynamic>? result = 
          await _channel.invokeMethod<Map<dynamic, dynamic>>('getScreenTimeToday');
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
    } on PlatformException catch (e) {
      debugPrint("Failed to get screen time: ${e.message}");
    }
    return {'secondsToday': 0, 'limitSeconds': 3600, 'isLocked': false};
  }

  /// Dynamically updates the daily/weekly limit.
  static Future<bool> updateLimit(int limit, {String limitType = 'daily'}) async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('updateLimit', {
        'limitType': limitType,
        if (limitType == 'weekly') 'limitHours': limit,
        if (limitType == 'daily') 'limitMinutes': limit,
      });
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Dynamically updates the unlock PIN.
  static Future<bool> updatePin(String pin) async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('updatePin', {
        'pin': pin,
      });
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> resetScreenTime({int seconds = 0, String? limitType}) async {
    if (!Platform.isAndroid) return false;
    try {
      final bool? result = await _channel.invokeMethod<bool>('resetScreenTime', {
        'seconds': seconds,
        if (limitType != null) 'limitType': limitType,
      });
      return result ?? false;
    } on PlatformException catch (_) {
      return false;
    }
  }
}
