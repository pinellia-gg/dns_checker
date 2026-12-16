// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'AppConfig.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfig _$AppConfigFromJson(Map<String, dynamic> json) => AppConfig()
  ..testDomain = json['testDomain'] as String
  ..singleProtocolTimeout = (json['singleProtocolTimeout'] as num).toInt()
  ..testThreads = (json['testThreads'] as num).toInt()
  ..testCount = (json['testCount'] as num).toInt()
  ..testTCP = json['testTCP'] as bool
  ..testUDP = json['testUDP'] as bool
  ..testDoH = json['testDoH'] as bool
  ..noLog = json['noLog'] as bool
  ..noFilter = json['noFilter'] as bool
  ..lastDownloadDataTime = (json['lastDownloadDataTime'] as num).toInt()
  ..data = Map<String, String>.from(json['data'] as Map)
  ..dnsCheckOptions = DnsCheckOptions.fromJson(
    json['dnsCheckOptions'] as Map<String, dynamic>,
  );

Map<String, dynamic> _$AppConfigToJson(AppConfig instance) => <String, dynamic>{
  'testDomain': instance.testDomain,
  'singleProtocolTimeout': instance.singleProtocolTimeout,
  'testThreads': instance.testThreads,
  'testCount': instance.testCount,
  'testTCP': instance.testTCP,
  'testUDP': instance.testUDP,
  'testDoH': instance.testDoH,
  'noLog': instance.noLog,
  'noFilter': instance.noFilter,
  'lastDownloadDataTime': instance.lastDownloadDataTime,
  'data': instance.data,
  'dnsCheckOptions': instance.dnsCheckOptions,
};
