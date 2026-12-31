import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dns_checker/ext/ResponseExt.dart';
import 'package:dns_checker/util/FileUtil.dart';
import 'package:dns_checker/util/Logger.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../native/dns_hickory_ffi.dart';

class DnsDataRepository {
  final String tag = "DnsRep";

  final _serverList = <String>[
    "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/refs/heads/master/v3/",
    "https://download.dnscrypt.info/resolvers-list/v3/",
    "https://cdn.jsdelivr.net/gh/DNSCrypt/dnscrypt-resolvers@master/v3/",
  ];

  final _fileNameList = <String>["public-resolvers.md", "public-resolvers.md.minisig"];

  final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 5),
    ),
  );

  final _baseDirPath = "${Directory.current.path}${Platform.pathSeparator}data${Platform.pathSeparator}";

  late final _resolverDirPath = "${_baseDirPath}dnscrypt-resolvers${Platform.pathSeparator}";

  late final String _tempDirPath = "${_baseDirPath}temp${Platform.pathSeparator}";

  late final String _bakDirPath = "${_baseDirPath}dnscrypt-resolvers-bak${Platform.pathSeparator}";

  final _bridge = HickoryDnsBridge();

  final String _assetsFolderPath = "assets/dnscrypt-resolvers/";

  DnsDataRepository();

  Future<bool> isResolverFilesExist() async {
    final resolverPath = "$_resolverDirPath${_fileNameList[0]}";
    final minisigPath = "$_resolverDirPath${_fileNameList[1]}";

    return await FileUtil.fileExist(resolverPath) && await FileUtil.fileExist(minisigPath);
  }

  Future<bool> copyAssetsToLocal() async {
    var success = true;
    Logger.dLog(tag, "copy assets to local...");
    try {
      await Directory(_resolverDirPath).create(recursive: true);

      for (final fileName in _fileNameList) {
        final data = await rootBundle.load("$_assetsFolderPath$fileName");
        final file = File(p.join(_resolverDirPath, fileName));
        await file.writeAsBytes(Uint8List.sublistView(data));
      }
    } catch (e, stacktrace) {
      Logger.eLog(tag, "copy assets resolvers to local failed", error: e, stacktrace: stacktrace);
      success = false;
    }

    return success;
  }

  Future<bool> downloadFilesFromMultiSource() async {
    var allSuccess = false;
    for (String serverPath in _serverList) {
      final resolverUrl = "$serverPath${_fileNameList[0]}";
      final minisigUrl = "$serverPath${_fileNameList[1]}";
      final resolverTempPath = "$_tempDirPath${_fileNameList[0]}";
      final minisigTempPath = "$_tempDirPath${_fileNameList[1]}";

      try {
        final deleteOldTempRet = await FileUtil.deleteFolder(_tempDirPath);

        if (!deleteOldTempRet) {
          break;
        }

        final resolverDownRet = downloadFileTo(resolverUrl, resolverTempPath);
        final minsigDownRet = downloadFileTo(minisigUrl, minisigTempPath);
        final rets = await Future.wait(<Future<bool>>[resolverDownRet, minsigDownRet]);

        final allDownSuc = rets.every((ret) => ret);

        Logger.iLog(tag, "download result：${rets.toString()}   ${allDownSuc.toString()}");
        if (!allDownSuc) continue;

        final hasOldData = await FileUtil.dirExist(_resolverDirPath);

        if (hasOldData) {
          final deleteBakDir = await FileUtil.deleteFolder(_bakDirPath);

          if (!deleteBakDir) break;

          final bakOldRet = await FileUtil.renameFolderTo(_resolverDirPath, _bakDirPath);

          if (!bakOldRet) break;
        }

        final renameToRet = await FileUtil.renameFolderTo(_tempDirPath, _resolverDirPath);

        if (renameToRet) {
          allSuccess = true;
          Logger.iLog(tag, "download form $serverPath all success");
        } else {
          await FileUtil.renameFolderTo(_bakDirPath, _resolverDirPath);
        }

        break;
      } catch (e, stacktrace) {
        Logger.eLog(tag, "download from $serverPath failed", error: e, stacktrace: stacktrace);
      }
    }

    return allSuccess;
  }

  Future<bool> downloadFileTo(String url, String filePath) async {
    var success = true;
    try {
      Logger.dLog(tag, "start download $url");
      final response = await _dio.get(url);

      if (response.isCodeSuccess()) {
        final data = response.data.toString();
        success &= await FileUtil.writeString(filePath, data);
      } else {
        success = false;
        Logger.dLog(tag, "download $url failed: ${response.statusCode} ${response.statusMessage}");
      }
    } catch (e, stacktrace) {
      Logger.eLog(tag, "download error", error: e, stacktrace: stacktrace);
      success = false;
    }

    return success;
  }

  Future<String> readPublicResolversString() async {
    final content = await FileUtil.readString("$_resolverDirPath${Platform.pathSeparator}${_fileNameList[0]}");

    return content;
  }

  Future<DnsProbeResult?> testDns(
    DnsProtocol protocol,
    String serverIp,
    String serverName,
    String queryDomain, {
    int? serverPort,
    bool dnssec = false,
    int timeoutMs = 3000,
  }) async {
    try {
      final result = await _bridge.probe(
        DnsProbeRequest(
          protocol: protocol,
          serverIp: serverIp,
          serverPort: serverPort,
          serverName: serverName,
          queryName: queryDomain,
          dnssecValidate: dnssec,
          timeoutMs: timeoutMs,
        ),
      );

      return result;
    } catch (e, stack) {
      Logger.eLog(
        tag,
        "$protocol query failed for serverIp:$serverIp, serverPort:$serverPort, serverName:$serverName, queryDomain:$queryDomain," +
            "timeout:$timeoutMs,  dnssec:$dnssec",
        error: e,
        stacktrace: stack,
      );

      return null;
    }
  }
}
