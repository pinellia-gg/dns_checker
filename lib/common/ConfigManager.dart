import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:io';

import 'package:dns_checker/entity/AppConfig.dart';
import 'package:dns_checker/entity/DnsCheckOptions.dart';
import 'package:dns_checker/ext/StringExt.dart';
import 'package:dns_checker/util/FileUtil.dart';
import 'package:dns_checker/util/Logger.dart';

class ConfigManager {
  static const String tag = "ConfigMgr";

  final _configPath =
      "${Directory.current.path}${Platform.pathSeparator}config.json";

  static final ConfigManager _instance = ConfigManager._();

  factory ConfigManager() => _instance;

  late AppConfig _appConfig;

  ConfigManager._() {
    _initializeConfig();
  }

  void _initializeConfig() {
    AppConfig? config;
    try {
      Logger.iLog(tag, "配置文件路径：$_configPath");
      final json = FileUtil.readStringSync(_configPath);
      final map = jsonDecode(json) as Map<String, dynamic>;

      config = AppConfig.fromJson(map);
      _appConfig = config;
    } catch (e) {
      Logger.eLog(tag, "failed to load the config file", error: e);
      config = AppConfig();

      _appConfig = config;
      _saveConfigSync();
    }

  }

  void _saveConfigSync() {
    FileUtil.writeString(_configPath, jsonEncode(_appConfig.toJson()));
  }

  void _saveConfig() async {
    await FileUtil.writeString(_configPath, jsonEncode(_appConfig.toJson()));
  }

  DnsCheckOptions getDnsCheckOptions() => _appConfig.dnsCheckOptions;

  void updateDnsCheckOptions(DnsCheckOptions options) {
    _appConfig.dnsCheckOptions
      ..domain = options.domain
      ..timeoutMs = options.timeoutMs
      ..threadCount = options.threadCount
      ..testCount = options.testCount
      ..testTcp = options.testTcp
      ..testUdp = options.testUdp
      ..testDoH = options.testDoH
      ..filterNoLog = options.filterNoLog
      ..noContentFilter = options.noContentFilter;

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
