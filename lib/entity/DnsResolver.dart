import 'package:dns_checker/entity/DnsServer.dart';
import 'package:json_annotation/json_annotation.dart';

part 'DnsResolver.g.dart';

@JsonSerializable(createJsonSchema: true, explicitToJson: true)
class DnsResolver {
  String name = "";

  String description = "";

  List<String> sdns = List.empty(growable: true);

  List<DnsServer> dnsServers = List.empty(growable: true);

  DnsResolver(this.name);

  factory DnsResolver.fromJson(Map<String, dynamic> json) => _$DnsResolverFromJson(json);

  Map<String, dynamic> toJson() => _$DnsResolverToJson(this);
}
