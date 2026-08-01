import 'package:dns_checker/util/Logger.dart';

extension StringExt on String? {
  String orEmpty() {
    final value = this;

    if (value != null) {
      return value;
    } else {
      return "";
    }
  }



  int toInt(int defaultValue) {
    int value;
    try {
      value = int.parse(orEmpty());
    } catch (e, stack) {
      Logger.eLog("String", "FormatException: try parse $this into int", error: e, stacktrace: stack);
      value = defaultValue;
    }

    return value;
  }


  double toDouble(double defaultValue) {
    double value;
    try {
      value = double.parse(orEmpty());
    } catch (e, stack) {
      Logger.eLog("String", "FormatException: try parse $this into int", error: e, stacktrace: stack);
      value = defaultValue;
    }

    return value;
  }
}
