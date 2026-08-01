import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:io';

import 'package:dns_checker/entity/AppConfig.dart';
import 'package:dns_checker/ext/StringExt.dart';
import 'package:dns_checker/util/FileUtil.dart';
import 'package:dns_checker/util/Logger.dart';

class ConfigManager {
  static const String tag = "ConfigMgr";

  final _configPath = "${Directory.current.path}${Platform.pathSeparator}config.json";

  static final ConfigManager _instance = ConfigManager._();

  factory ConfigManager() => _instance;

  late AppConfig _appConfig;

  String get domain => _appConfig.testDomain;

  int get testCount => _appConfig.testCount;

  int get threadCount => _appConfig.testThreads;

  int get singleProtocolTimeout => _appConfig.singleProtocolTimeout;

  bool get testTcp => _appConfig.testTCP;

  bool get testUdp => _appConfig.testUDP;

  bool get testDoh => _appConfig.testDoH;

  bool get filterNoLog => _appConfig.noLog;

  bool get noContentFilter => _appConfig.noFilter;

  ConfigManager._() {
    _initializeConfig();
  }

  void _initializeConfig() {
    AppConfig? config;
    try {
      final json = FileUtil.readStringSync(_configPath);
      final map = jsonDecode(json) as Map<String, dynamic>;

      config = AppConfig.fromJson(map);
    } catch (e) {
      Logger.eLog(tag, "failed to load the config file");
      config = AppConfig();
    }

    _appConfig = config;
  }

  void _saveConfig() async {
    await FileUtil.writeString(_configPath, jsonEncode(_appConfig.toJson()));
  }

  void updateConfig({
    String? domain,
    int? timeout,
    int? threadCount,
    int? testCount,
    bool? testTcp,
    bool? testUdp,
    bool? testDoH,
    bool? noLog,
    bool? noFilter,
  }) {
    _appConfig
      ..testDomain = domain.orEmpty().trim().isNotEmpty ? domain.orEmpty().trim() : "www.google.com"
      ..singleProtocolTimeout = timeout ?? 3000
      ..testThreads = threadCount ?? 3
      ..testCount = testCount ?? 3
      ..testTCP = testTcp ?? true
      ..testUDP = testUdp ?? true
      ..testDoH = testDoH ?? true
      ..noLog = noLog ?? true
      ..noFilter = noFilter ?? true;

    _saveConfig();
  }

  void save(String key, dynamic value) {
    _appConfig.data[key] = value.toString();

    _saveConfig();
  }

  int readInt(String key, {int defaultValue = 0}) {
    final v = _appConfig.data[key];
    return v != null ? v.toInt(defaultValue) : defaultValue;
  }

  String readString(String key, {String defaultValue = ""}) {
    final v = _appConfig.data[key];
    return v ?? defaultValue;
  }

  double readDouble(String key, {double defaultValue = 0}) {
    final v = _appConfig.data[key];
    return v != null ? v.toDouble(defaultValue) : defaultValue;
  }
}
