// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'DnsResolver.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DnsResolver _$DnsResolverFromJson(Map<String, dynamic> json) =>
    DnsResolver(json['name'] as String)
      ..description = json['description'] as String
      ..sdns = (json['sdns'] as List<dynamic>).map((e) => e as String).toList()
      ..dnsServers = (json['dnsServers'] as List<dynamic>)
          .map((e) => DnsServer.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$DnsResolverToJson(DnsResolver instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'sdns': instance.sdns,
      'dnsServers': instance.dnsServers.map((e) => e.toJson()).toList(),
    };

const _$DnsResolverJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'name': {'type': 'string'},
    'description': {'type': 'string'},
    'sdns': {
      'type': 'array',
      'items': {'type': 'string'},
    },
    'dnsServers': {
      'type': 'array',
      'items': {r'$ref': r'#/$defs/DnsServer'},
    },
  },
  'required': ['name'],
  r'$defs': {
    'DnsServer': {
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
    },
  },
};
