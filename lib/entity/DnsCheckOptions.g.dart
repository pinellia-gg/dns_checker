// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'DnsCheckOptions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DnsCheckOptions _$DnsCheckOptionsFromJson(Map<String, dynamic> json) =>
    DnsCheckOptions()
      ..domain = json['domain'] as String
      ..timeoutMs = (json['timeoutMs'] as num).toInt()
      ..threadCount = (json['threadCount'] as num).toInt()
      ..testCount = (json['testCount'] as num).toInt()
      ..testTcp = json['testTcp'] as bool
      ..testUdp = json['testUdp'] as bool
      ..testDoH = json['testDoH'] as bool
      ..filterNoLog = json['filterNoLog'] as bool
      ..noContentFilter = json['noContentFilter'] as bool
      ..supportIPv4 = json['supportIPv4'] as bool
      ..supportIPv6 = json['supportIPv6'] as bool;

Map<String, dynamic> _$DnsCheckOptionsToJson(DnsCheckOptions instance) =>
    <String, dynamic>{
      'domain': instance.domain,
      'timeoutMs': instance.timeoutMs,
      'threadCount': instance.threadCount,
      'testCount': instance.testCount,
      'testTcp': instance.testTcp,
      'testUdp': instance.testUdp,
      'testDoH': instance.testDoH,
      'filterNoLog': instance.filterNoLog,
      'noContentFilter': instance.noContentFilter,
      'supportIPv4': instance.supportIPv4,
      'supportIPv6': instance.supportIPv6,
    };
