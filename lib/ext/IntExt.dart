
import 'package:flutter/foundation.dart';

extension IntExt on int? {
  static const maxInt64 = 0x7fffffffffffffff;

  static const maxSafeWebInt = 0x1fffffffffffff;

  /// 判断数值是否在范围内
  /// 最大值：包含
  /// 最小值：包含
  bool isInRange(int min, int max) {
    final value = this;

    return value != null && value >= min && value <= max;
  }

  static int maxValue() {
    if (kIsWeb) {
      return maxSafeWebInt;
    } else {
      return maxInt64;
    }
  }
}
