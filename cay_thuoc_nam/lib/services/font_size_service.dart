import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FontSizeService {
  static const _key = 'user_font_scale';
  // Mức phóng đại mặc định 1.0 (100%), phạm vi từ 0.80 (80%) đến 1.50 (150%)
  static final ValueNotifier<double> fontScale = ValueNotifier(1.0);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    fontScale.value = prefs.getDouble(_key) ?? 1.0;
  }

  static Future<void> increase() async {
    if (fontScale.value < 1.5) {
      final newValue = double.parse(
        (fontScale.value + 0.05).toStringAsFixed(2),
      );
      fontScale.value = newValue;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_key, newValue);
    }
  }

  static Future<void> decrease() async {
    if (fontScale.value > 0.8) {
      final newValue = double.parse(
        (fontScale.value - 0.05).toStringAsFixed(2),
      );
      fontScale.value = newValue;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_key, newValue);
    }
  }

  static Future<void> reset() async {
    fontScale.value = 1.0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, 1.0);
  }
}
