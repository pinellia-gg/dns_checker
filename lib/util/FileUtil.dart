import 'dart:io';

import 'package:dns_checker/util/Logger.dart';

class FileUtil {
  static const String tag = "FileUtil";

  static Future<bool> writeString(String path, String content) async {
    var suc = true;

    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(content, flush: true);
    } catch (e, stackTrace) {
      Logger.eLog(tag, "write file $path failed", error: e, stacktrace: stackTrace);

      suc = false;
    }

    return suc;
  }

  static Future<String> readString(String path) async {
    var content = "";

    try {
      content = await File(path).readAsString();
    } catch (e, stacktrace) {
      Logger.eLog(tag, "read file $path failed", error: e, stacktrace: stacktrace);
    }

    return content;
  }

  static String readStringSync(String path) {
    var content = "";

    try {
      content = File(path).readAsStringSync();
    } catch (e, stacktrace) {
      Logger.eLog(tag, "read file $path failed", error: e, stacktrace: stacktrace);
    }

    return content;
  }
}
