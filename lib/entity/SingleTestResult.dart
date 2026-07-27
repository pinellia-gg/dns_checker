import '../ext/IntExt.dart' show IntExt;

class SingleTestResult {
  static const VALUE_TIMEOUT = -1;
  static const VALUE_NOT_CALCULATE = -2;

  int _min = VALUE_NOT_CALCULATE;

  int get min => minLatency();

  int _max = VALUE_NOT_CALCULATE;

  int get max => maxLatency();

  int _average = VALUE_NOT_CALCULATE;

  int get average => avaLatency();

  int timeoutCount = VALUE_NOT_CALCULATE;

  final list = <int>[];

  int get count => list.length;

  double _packageLostRate = VALUE_NOT_CALCULATE.toDouble();

  double get packageLostRate => lostRate();

  SingleTestResult() {}

  int minLatency() {
    if (list.isEmpty) {
      _min = 0;
    } else if (_min == VALUE_NOT_CALCULATE) {
      final finalList = list.where((it) {
        return it > 0 && it < IntExt.maxValue();
      }).toList();
      finalList.sort();
      if (finalList.isNotEmpty) {
        _min = finalList[0];
      }
    }

    return _min;
  }

  int maxLatency() {
    if (list.isEmpty) {
      _max = 0;
    } else if (_max == VALUE_NOT_CALCULATE) {
      final finalList = list.where((it) {
        return it > 0 && it < IntExt.maxValue();
      }).toList();
      finalList.sort();
      if (finalList.isNotEmpty) {
        _max = finalList[finalList.length - 1];
      }
    }

    return _max;
  }

  int avaLatency() {
    if (list.isEmpty) {
      _average = 0;
    } else if (_average == VALUE_NOT_CALCULATE) {
      final finalList = list.where((it) {
        return it > 0 && it < IntExt.maxValue();
      }).toList();
      var sum = 0;
      for (var i in finalList) {
        sum += i;
      }

      if (finalList.isEmpty) {
        _average == 0;
      } else {
        _average = (sum / finalList.length).toInt();
      }
    }

    return _average;
  }

  double lostRate() {
    if (list.isEmpty) {
      _packageLostRate = 0;
    } else if (_packageLostRate == VALUE_NOT_CALCULATE.toDouble()) {
      final totalCount = list.length;
      final lostCount = list.where((it) {
        return it == VALUE_TIMEOUT;
      }).length;

      if (totalCount == 0) {
        _packageLostRate = 0;
      } else {
        _packageLostRate = lostCount / totalCount;
      }
    }

    return _packageLostRate;
  }
}
