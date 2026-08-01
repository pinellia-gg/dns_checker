// ignore_for_file: avoid_print

import 'package:dns_checker/native/dns_hickory_ffi.dart';

Future<void> main() async {
  final bridge = HickoryDnsBridge();
  final result = await bridge.probe(
    const DnsProbeRequest(
      protocol: DnsProtocol.dot,
      serverIp: '1.1.1.1',
      serverName: 'one.one.one.one',
      queryName: 'example.com.',
      dnssecValidate: true,
    ),
  );

  print(
    '${result.protocol.name}: ${result.responseCode} in ${result.latencyMs} ms',
  );
  print(result.answers.join('\n'));
}
