import 'dart:collection';
import 'dart:core';

import 'package:dns_checker/entity/DnsCheckOptions.dart';
import 'package:json_annotation/json_annotation.dart';

part 'AppConfig.g.dart';

@JsonSerializable()
class AppConfig {
  Map<String,String> data = HashMap();
  DnsCheckOptions dnsCheckOptions = DnsCheckOptions();

  AppConfig();

  factory AppConfig.fromJson(Map<String, dynamic> json) => _$AppConfigFromJson(json);

  Map<String, dynamic> toJson() => _$AppConfigToJson(this);
}
