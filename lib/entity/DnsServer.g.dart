// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'DnsServer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DnsServer _$DnsServerFromJson(Map<String, dynamic> json) => DnsServer()
  ..isIpv4 = json['isIpv4'] as bool
  ..hostname = json['hostname'] as String
  ..address = json['address'] as String
  ..serverIp = json['serverIp'] as String
  ..serverPort = (json['serverPort'] as num?)?.toInt()
  ..supportDoT = json['supportDoT'] as bool
  ..supportDoH = json['supportDoH'] as bool
  ..supportDoQ = json['supportDoQ'] as bool
  ..supportDnsCrypt = json['supportDnsCrypt'] as bool
  ..noLog = json['noLog'] as bool
  ..stamp = json['stamp'] as String
  ..protocol = json['protocol'] as String
  ..noFilter = json['noFilter'] as bool
  ..dnssec = json['dnssec'] as bool;

Map<String, dynamic> _$DnsServerToJson(DnsServer instance) => <String, dynamic>{
  'isIpv4': instance.isIpv4,
  'hostname': instance.hostname,
  'address': instance.address,
  'serverIp': instance.serverIp,
  'serverPort': instance.serverPort,
  'supportDoT': instance.supportDoT,
  'supportDoH': instance.supportDoH,
  'supportDoQ': instance.supportDoQ,
  'supportDnsCrypt': instance.supportDnsCrypt,
  'noLog': instance.noLog,
  'stamp': instance.stamp,
  'protocol': instance.protocol,
  'noFilter': instance.noFilter,
  'dnssec': instance.dnssec,
};

const _$DnsServerJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'isIpv4': {'type': 'boolean'},
    'hostname': {'type': 'string'},
    'address': {'type': 'string'},
    'serverIp': {'type': 'string'},
    'serverPort': {'type': 'integer'},
    'supportDoT': {'type': 'boolean'},
    'supportDoH': {'type': 'boolean'},
    'supportDoQ': {'type': 'boolean'},
    'supportDnsCrypt': {'type': 'boolean'},
    'noLog': {'type': 'boolean'},
    'stamp': {'type': 'string'},
    'protocol': {'type': 'string'},
    'noFilter': {'type': 'boolean'},
    'dnssec': {'type': 'boolean'},
  },
};
