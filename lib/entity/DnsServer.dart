import 'package:dns_checker/util/DnsStampUtil.dart';
import 'package:json_annotation/json_annotation.dart';

part 'DnsServer.g.dart';

@JsonSerializable(createJsonSchema: true)
class DnsServer {
  // String name = "";

  bool isIpv4 = true;

  String hostname = "";

  String address = "";

  String serverIp = "";

  int? serverPort;

  bool supportDoT = false;

  bool supportDoH = false;

  bool supportDoQ = false;

  bool supportDnsCrypt = false;

  bool noLog = false;

  String stamp = "";

  String protocol = "";

  bool noFilter = false;
  bool dnssec = false;

  DnsServer();

  DnsServer parseFromStamp(String stamp) {
    final map = DnsStampUtil.parse(stamp);

    final DnsServer dnsServer = DnsServer();
    dnsServer.stamp = stamp;
    dnsServer.isIpv4 = map["isIpv4"] ?? false;
    dnsServer.hostname = map["hostname"] ?? '';
    dnsServer.address = map["address"] ?? '';
    dnsServer.serverIp = map["serverIp"] ?? '';
    dnsServer.serverPort = map["serverPort"];
    dnsServer.noLog = map["noLog"] ?? false;
    dnsServer.protocol = map["protocol"] ?? "";
    dnsServer.noFilter = map["noFilter"] ?? false;
    dnsServer.dnssec = map["dnssec"] ?? false;
    dnsServer.supportDoH = map["supportDoH"] ?? false;
    dnsServer.supportDoT = map["supportDoT"] ?? false;
    dnsServer.supportDoQ = map["supportDoQ"] ?? false;
    dnsServer.supportDnsCrypt = map["supportDnsCrypt"] ?? false;

    return dnsServer;
  }

  factory DnsServer.fromJson(Map<String, dynamic> json) =>
      _$DnsServerFromJson(json);

  Map<String, dynamic> toJson() => _$DnsServerToJson(this);
}
