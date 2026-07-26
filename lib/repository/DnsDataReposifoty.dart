import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dns_checker/ext/ResponseExt.dart';
import 'package:dns_checker/util/FileUtil.dart';
import 'package:dns_checker/util/Logger.dart';

class DnsDataRepository {
  final String tag = "DnsRep";

  final Map<String, String> _nameUrlMap = {
    "public-resolver.md":
        "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/refs/heads/master/v3/public-resolvers.md",
    "public-resolver.md.minsig":
        "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/refs/heads/master/v3/public-resolvers.md.minisig",
  };

  final _dio = Dio();

  final _path = "${Directory.current.path}${Platform.pathSeparator}dnscrypt-resolvers${Platform.pathSeparator}";

  DnsDataRepository();

  Future<bool> downloadFiles() async {
    var allSuccess = true;

    for (final item in _nameUrlMap.entries) {
      try {
        final name = item.key;
        final url = item.value;
        Logger.dLog(tag, "start download $url");
        final response = await _dio.get(url);

        if (response.isCodeSuccess()) {
          FileUtil.writeString("$_path$name", response.data.toString());
        } else {
          allSuccess = false;
          Logger.dLog(tag, "download $url failed: ${response.statusCode} ${response.statusMessage}");
          break;
        }
      } catch (e, stacktrace) {
        Logger.eLog(tag, "download error", error: e, stacktrace: stacktrace);
        allSuccess = false;
      }
    }

    _nameUrlMap.forEach((name, url) async {});

    Logger.dLog(tag, "download finished, allSuccess=$allSuccess");

    return allSuccess;
  }

  Future<String> readPublicResolversString() async {
    final content = await FileUtil.readString("$_path${Platform.pathSeparator}public-resolver.md");

    return content;
  }
}
