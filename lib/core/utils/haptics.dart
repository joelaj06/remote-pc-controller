import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Utility class for haptic feedback.
class AppHaptics {
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  static Future<void> click() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 10);
    } else {
      await HapticFeedback.selectionClick();
    }
  }
}
