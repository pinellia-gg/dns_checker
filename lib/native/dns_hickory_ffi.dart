import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

/// Transports currently implemented by the bundled Hickory native library.
enum DnsProtocol { udp, tcp, doh, dot, doq }

class DnsProbeRequest {
  const DnsProbeRequest({
    required this.protocol,
    required this.serverIp,
    this.serverPort,
    this.serverName,
    this.dohPath,
    this.queryName = 'example.com.',
    this.recordType = 'A',
    this.timeoutMs = 3000,
    this.dnssecValidate = false,
  });

  final DnsProtocol protocol;
  final String serverIp;
  final int? serverPort;
  final String? serverName;
  final String? dohPath;
  final String queryName;
  final String recordType;
  final int timeoutMs;
  final bool dnssecValidate;

  Map<String, Object?> toJson() => {
    'protocol': protocol.name,
    'server_ip': serverIp,
    'server_port': serverPort,
    'server_name': serverName,
    'doh_path': dohPath,
    'query_name': queryName,
    'record_type': recordType,
    'timeout_ms': timeoutMs,
    'dnssec_validate': dnssecValidate,
  };
}

class DnsProbeResult {
  const DnsProbeResult({
    required this.protocol,
    required this.serverIp,
    required this.serverPort,
    required this.serverName,
    required this.queryName,
    required this.recordType,
    required this.responseCode,
    required this.latencyMs,
    required this.answers,
    required this.authorityCount,
    required this.additionalCount,
    required this.dnssecValidationEnabled,
  });

  factory DnsProbeResult.fromJson(Map<String, Object?> json) => DnsProbeResult(
    protocol: DnsProtocol.values.byName(json['protocol']! as String),
    serverIp: json['server_ip']! as String,
    serverPort: json['server_port']! as int,
    serverName: json['server_name'] as String?,
    queryName: json['query_name']! as String,
    recordType: json['record_type']! as String,
    responseCode: json['response_code']! as String,
    latencyMs: json['latency_ms']! as int,
    answers: List<String>.from(json['answers']! as List<Object?>),
    authorityCount: json['authority_count']! as int,
    additionalCount: json['additional_count']! as int,
    dnssecValidationEnabled: json['dnssec_validation_enabled']! as bool,
  );

  final DnsProtocol protocol;
  final String serverIp;
  final int serverPort;
  final String? serverName;
  final String queryName;
  final String recordType;
  final String responseCode;
  final int latencyMs;
  final List<String> answers;
  final int authorityCount;
  final int additionalCount;
  final bool dnssecValidationEnabled;
}

class DnsNativeException implements Exception {
  const DnsNativeException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'DnsNativeException($code): $message';
}

/// Thin, JSON-based desktop FFI bridge for `dns_checker_core`.
///
/// `probe` runs in a background isolate, so DNS I/O and the synchronous native
/// FFI call never block Flutter's UI isolate. It supports desktop only.
class HickoryDnsBridge {
  HickoryDnsBridge({String? libraryPath})
    : libraryPath = libraryPath ?? _defaultLibraryPath();

  final String libraryPath;

  Future<DnsProbeResult> probe(DnsProbeRequest request) {
    return Isolate.run(() => _probeInWorker(libraryPath, jsonEncode(request)));
  }

  static String _defaultLibraryPath() {
    if (Platform.isWindows) return 'dns_checker_core.dll';
    if (Platform.isMacOS) return 'libdns_checker_core.dylib';
    if (Platform.isLinux) return 'libdns_checker_core.so';
    throw UnsupportedError('HickoryDnsBridge supports Flutter desktop only.');
  }
}

typedef _ProbeNative = Pointer<Utf8> Function(Pointer<Utf8> request);
typedef _ProbeDart = Pointer<Utf8> Function(Pointer<Utf8> request);
typedef _FreeNative = Void Function(Pointer<Utf8> value);
typedef _FreeDart = void Function(Pointer<Utf8> value);

DnsProbeResult _probeInWorker(String libraryPath, String requestJson) {
  final library = DynamicLibrary.open(libraryPath);
  final probe = library.lookupFunction<_ProbeNative, _ProbeDart>(
    'dns_checker_probe_json',
  );
  final free = library.lookupFunction<_FreeNative, _FreeDart>(
    'dns_checker_string_free',
  );

  final requestPointer = requestJson.toNativeUtf8();
  Pointer<Utf8>? responsePointer;
  try {
    responsePointer = probe(requestPointer);
    if (responsePointer == nullptr) {
      throw const DnsNativeException(
        'null_response',
        'Native library returned null.',
      );
    }
    final envelope =
        jsonDecode(responsePointer.toDartString()) as Map<String, Object?>;
    if (envelope['ok'] != true) {
      final error = envelope['error']! as Map<String, Object?>;
      throw DnsNativeException(
        error['code']! as String,
        error['message']! as String,
      );
    }
    return DnsProbeResult.fromJson(envelope['result']! as Map<String, Object?>);
  } finally {
    calloc.free(requestPointer);
    if (responsePointer != null && responsePointer != nullptr) {
      free(responsePointer);
    }
  }
}
