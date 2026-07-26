
import 'package:dns_checker/util/TimeUtil.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

class Logger {
  static void vLog(String tag, String content) {
    final log = "${TimeUtil.curTimeMillStr()} $tag [D] $content";

    _printLog(log);
  }

  static void dLog(String tag, String content) {
    final log = "${TimeUtil.curTimeMillStr()} $tag [V] $content";

    _printLog(log);
  }

  static void iLog(String tag, String content) {
    final log = "${TimeUtil.curTimeMillStr()} $tag [I] $content";

    _printLog(log);
  }

  static void wLog(
    String tag,
    String content, {
    Object? error,
    StackTrace? stacktrace,
  }) {
    final log =
        "${TimeUtil.curTimeMillStr()} $tag [W] $content $error $stacktrace";

    _printLog(log);
  }

  static void eLog(
    String tag,
    String content, {
    Object? error,
    StackTrace? stacktrace,
  }) {
    final log =
        "${TimeUtil.curTimeMillStr()} $tag [E] $content $error $stacktrace";

    _printLog(log);
  }

  static void aLog(
    String tag,
    String content, {
    Object? error,
    StackTrace? stacktrace,
  }) {
    final log =
        "${TimeUtil.curTimeMillStr()} $tag [A] $content $error $stacktrace";

    _printLog(log);
  }

  static void _printLog(String log) {
    if (kDebugMode) {
      print(log);
    }
  }
}
