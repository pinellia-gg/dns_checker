import 'dart:convert';

import 'package:dns_checker/util/DnsStampUtil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the supplied DNS-over-HTTPS stamp', () {
    final server = DnsStampUtil.parse(
      'sdns://AgcAAAAAAAAAEFsyMDAxOjhiMDo6MjAyMl0ADWRucy5hYS5uZXQudWsKL2Rucy1xdWVyeQ',
    );

    expect(server['protocolId'], 0x02);
    expect(server['protocol'], 'DoH');
    expect(server['address'], '[2001:8b0::2022]');
    expect(server['serverIp'], '2001:8b0::2022');
    expect(server['serverPort'], isNull);
    expect(server['isIpv4'], false);
    expect(server['hostname'], 'dns.aa.net.uk');
    expect(server['path'], '/dns-query');
    expect(server['endpoint'], 'https://dns.aa.net.uk/dns-query');
    expect((server['hashes'] as List<dynamic>).length, 0);
    expect(server['dnssec'], true);
    expect(server['noLog'], true);
    expect(server['noFilter'], true);
    expect(server['supportDoH'], true);
  });

  test('parses DNSCrypt public-key and provider-name fields', () {
    final server = DnsStampUtil.parse(
      'sdns://AQMAAAAAAAAAETk0LjE0MC4xNC4xNDo1NDQzINErR_JS3PLCu_iZEIbq95zkSV2LFsigxDIuUso_OQhzIjIuZG5zY3J5cHQuZGVmYXVsdC5uczEuYWRndWFyZC5jb20',
    );

    expect(server['protocol'], 'DNSCrypt');
    expect(server['address'], '94.140.14.14:5443');
    expect(server['serverIp'], '94.140.14.14');
    expect(server['serverPort'], 5443);
    expect(server['providerName'], '2.dnscrypt.default.ns1.adguard.com');
    expect((server['publicKey'] as String).length, 64);
    expect(server['dnssec'], true);
    expect(server['noLog'], true);
    expect(server['noFilter'], false);
    expect(server['supportDnsCrypt'], true);
  });

  test('identifies IPv4 addresses, including an explicit port', () {
    final server = DnsStampUtil.parse(
      'sdns://AgcAAAAAAAAADTIxNy4xNjkuMjAuMjIADWRucy5hYS5uZXQudWsKL2Rucy1xdWVyeQ',
    );

    expect(server['address'], '217.169.20.22');
    expect(server['serverIp'], '217.169.20.22');
    expect(server['serverPort'], isNull);
    expect(server['isIpv4'], true);
  });

  test('splits the custom port from a bracketed IPv6 endpoint', () {
    const address = '[2001:db8::53]:5353';
    final addressBytes = utf8.encode(address);
    final stamp =
        'sdns://${base64Url.encode([0x00, ...List<int>.filled(8, 0), addressBytes.length, ...addressBytes]).replaceAll('=', '')}';

    final server = DnsStampUtil.parse(stamp);

    expect(server['address'], address);
    expect(server['serverIp'], '2001:db8::53');
    expect(server['serverPort'], 5353);
    expect(server['isIpv4'], false);
  });

  test('rejects malformed stamps', () {
    _expectFormatException(() => DnsStampUtil.parse('sdns://not valid base64'));
    _expectFormatException(
      () => DnsStampUtil.parse('https://dns.example/dns-query'),
    );
  });
}

void _expectFormatException(void Function() callback) {
  var threwFormatException = false;
  try {
    callback();
  } on FormatException {
    threwFormatException = true;
  }
  expect(threwFormatException, true);
}
