

class TimeUtil {

  /// 当前的时间字符串，到秒
  static String curTimeStr() {
    final time = DateTime.now();
    return "${time.year}-${time.month}-${time.day} ${time.hour}:${time.minute}:${time.second}";
  }


  /// 当前的时间字符串，到毫秒
  static String curTimeMillStr() {
    final time = DateTime.now();
    return "${time.year}-${time.month}-${time.day} ${time.hour}:${time.minute}:${time.second}:${time.millisecond}";
  }

}