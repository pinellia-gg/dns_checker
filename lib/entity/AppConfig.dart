import 'dart:core';

import 'package:json_annotation/json_annotation.dart';

part 'AppConfig.g.dart';

@JsonSerializable()
class AppConfig {
  String testDomain = "www.google.com";
  int singleProtocolTimeout = 2;
  int testThreads = 3;
  int testCount = 3;
  bool testTCP = true;
  bool testUDP = true;
  bool testDoH = true;
  bool noLog = false;
  bool noFilter = false;

  AppConfig();

  factory AppConfig.fromJson(Map<String, dynamic> json) => _$AppConfigFromJson(json);

  Map<String, dynamic> toJson() => _$AppConfigToJson(this);
}
