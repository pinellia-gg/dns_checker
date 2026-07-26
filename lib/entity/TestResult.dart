
import '../ext/IntExt.dart' show IntExt;

class SingleTestResult {
  int count = 0;

  int min = 0;
  int max = IntExt.maxValue();

  int average = 0;

  int timeoutCount = 0;

  final list = <int>{};

  SingleTestResult(int count) {
  }
}
