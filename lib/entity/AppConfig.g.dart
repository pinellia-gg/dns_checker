// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'AppConfig.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfig _$AppConfigFromJson(Map<String, dynamic> json) => AppConfig()
  ..data = Map<String, String>.from(json['data'] as Map)
  ..dnsCheckOptions = DnsCheckOptions.fromJson(
    json['dnsCheckOptions'] as Map<String, dynamic>,
  );

Map<String, dynamic> _$AppConfigToJson(AppConfig instance) => <String, dynamic>{
  'data': instance.data,
  'dnsCheckOptions': instance.dnsCheckOptions,
};
