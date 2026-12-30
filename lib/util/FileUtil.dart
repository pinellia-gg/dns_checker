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

  static Future<bool> renameFolderTo(String oldPath, String newPath) async {
    var success = true;

    try {
      await Directory(oldPath).rename(newPath);
    } catch (e, stacktrace) {
      Logger.eLog(tag, "rename from $oldPath to $newPath failed", error: e, stacktrace: stacktrace);
      success = false;
    }

    return success;
  }

  static Future<bool> fileExist(String path) async {
    return File(path).exists();
  }

  static Future<bool> dirExist(String path) async {
    return Directory(path).exists();
  }

  static Future<bool> deleteFolder(String path, {bool recursive = true}) async {
    var success = true;

    try {
      final dir = Directory(path);
      if (await dir.exists()) {
        await dir.delete(recursive: recursive);
      }
    } catch (e, stacktrace) {
      Logger.eLog(tag, "read file $path failed", error: e, stacktrace: stacktrace);
      success = false;
    }

    return success;
  }
}
