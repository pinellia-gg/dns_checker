import 'dart:convert';
import 'dart:typed_data';

/// Parses DNS Stamps (<https://dnscrypt.info/stamps-specifications/>).
///
/// [parse] returns a map with the common keys `protocol`, `protocolId`,
/// `address`, `dnssec`, `noLog`, and `noFilter`. Protocol-specific keys such
/// as `hostname`, `path`, `publicKey`, `providerName`, `hashes`, and
/// `bootstrapAddresses` are included when the stamp contains them.
class DnsStampUtil {
  DnsStampUtil._();

  static const _scheme = 'sdns://';

  static const _plainDns = 0x00;
  static const _dnsCrypt = 0x01;
  static const _doh = 0x02;
  static const _dot = 0x03;
  static const _doq = 0x04;
  static const _odohTarget = 0x05;
  static const _dnsCryptRelay = 0x81;
  static const _odohRelay = 0x85;

  /// Decodes [stamp] and returns its connection information.
  ///
  /// Throws [FormatException] when [stamp] is not a complete, supported DNS
  /// Stamp. No network access is made by this method.
  static Map<String, dynamic> parse(String stamp) {
    final normalizedStamp = stamp.trim();
    if (!normalizedStamp.toLowerCase().startsWith(_scheme)) {
      throw const FormatException('DNS Stamp must start with "sdns://".');
    }

    final encodedPayload = normalizedStamp.substring(_scheme.length);
    if (encodedPayload.isEmpty) {
      throw const FormatException('DNS Stamp payload is missing.');
    }

    final Uint8List payload;
    try {
      payload = base64Url.decode(base64Url.normalize(encodedPayload));
    } on FormatException catch (error) {
      throw FormatException('Invalid DNS Stamp base64url payload: $error');
    }

    if (payload.isEmpty) {
      throw const FormatException('DNS Stamp payload is empty.');
    }

    final reader = _DnsStampReader(payload);
    final protocolId = reader.readByte('protocol identifier');

    return switch (protocolId) {
      _plainDns => _parsePlainDns(reader, normalizedStamp, protocolId),
      _dnsCrypt => _parseDnsCrypt(reader, normalizedStamp, protocolId),
      _doh => _parseDoh(reader, normalizedStamp, protocolId),
      _dot => _parseDotOrDoq(reader, normalizedStamp, protocolId, 'DoT'),
      _doq => _parseDotOrDoq(reader, normalizedStamp, protocolId, 'DoQ'),
      _odohTarget => _parseOdohTarget(reader, normalizedStamp, protocolId),
      _dnsCryptRelay => _parseDnsCryptRelay(
        reader,
        normalizedStamp,
        protocolId,
      ),
      _odohRelay => _parseOdohRelay(reader, normalizedStamp, protocolId),
      _ => throw FormatException(
        'Unsupported DNS Stamp protocol identifier: 0x${protocolId.toRadixString(16).padLeft(2, '0')}.',
      ),
    };
  }

  static Map<String, dynamic> _parsePlainDns(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final result = _newResult(stamp, protocolId, 'Plain DNS', reader);
    final address = reader.readLpString('address');
    result['address'] = address;
    result['isIpv4'] = _isIpv4Address(address);
    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _parseDnsCrypt(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final result = _newResult(stamp, protocolId, 'DNSCrypt', reader);
    final address = reader.readLpString('address');
    result['address'] = address;
    result['isIpv4'] = _isIpv4Address(address);

    final publicKey = reader.readLpBytes('DNSCrypt public key');
    if (publicKey.length != 32) {
      throw FormatException(
        'DNSCrypt public key must be 32 bytes, got ${publicKey.length}.',
      );
    }
    result['publicKey'] = _toHex(publicKey);
    result['providerName'] = reader.readLpString('DNSCrypt provider name');

    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _parseDoh(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final result = _newResult(stamp, protocolId, 'DoH', reader);
    _readDohFields(reader, result);
    result['endpoint'] = _dohEndpoint(
      result['hostname'] as String,
      result['path'] as String,
    );
    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _parseDotOrDoq(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
    String protocol,
  ) {
    final result = _newResult(stamp, protocolId, protocol, reader);
    final address = reader.readLpString('address');
    result['address'] = address;
    result['isIpv4'] = _isIpv4Address(address);
    result['hashes'] = _readCertificateHashes(reader);
    result['hostname'] = reader.readLpString('hostname');
    if (!reader.isDone) {
      result['bootstrapAddresses'] = reader.readVlpStrings('bootstrap address');
    }
    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _parseOdohTarget(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final result = _newResult(stamp, protocolId, 'ODoH Target', reader);
    result['hostname'] = reader.readLpString('hostname');
    result['path'] = reader.readLpString('path');
    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _parseDnsCryptRelay(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final address = reader.readLpString('relay address');
    _finish(reader);
    return <String, dynamic>{
      'stamp': stamp,
      'protocolId': protocolId,
      'protocol': 'DNSCrypt Relay',
      'address': address,
      'isIpv4': _isIpv4Address(address),
    };
  }

  static Map<String, dynamic> _parseOdohRelay(
    _DnsStampReader reader,
    String stamp,
    int protocolId,
  ) {
    final result = _newResult(stamp, protocolId, 'ODoH Relay', reader);
    _readDohFields(reader, result);
    _finish(reader);
    return result;
  }

  static Map<String, dynamic> _newResult(
    String stamp,
    int protocolId,
    String protocol,
    _DnsStampReader reader,
  ) {
    final properties = reader.readProperties();
    return <String, dynamic>{
      'stamp': stamp,
      'protocolId': protocolId,
      'protocol': protocol,
      'dnssec': properties.dnssec,
      'noLog': properties.noLog,
      'noFilter': properties.noFilter,
      'supportDoH': protocol == 'DoH',
      'supportDoT': protocol == 'DoT',
      'supportDoQ': protocol == 'DoQ',
      'supportDnsCrypt': protocol == 'DNSCrypt',
    };
  }

  static void _readDohFields(
    _DnsStampReader reader,
    Map<String, dynamic> result,
  ) {
    final address = reader.readLpString('address');
    result['address'] = address;
    result['isIpv4'] = _isIpv4Address(address);
    result['hashes'] = _readCertificateHashes(reader);
    result['hostname'] = reader.readLpString('hostname');
    result['path'] = reader.readLpString('path');
    if (!reader.isDone) {
      result['bootstrapAddresses'] = reader.readVlpStrings('bootstrap address');
    }
  }

  static List<String> _readCertificateHashes(_DnsStampReader reader) {
    final hashes = reader.readVlpBytes('certificate hash');
    for (final hash in hashes) {
      if (hash.length != 32) {
        throw FormatException(
          'Certificate hashes must be 32 bytes, got ${hash.length}.',
        );
      }
    }
    return hashes.map(_toHex).toList(growable: false);
  }

  static String _dohEndpoint(String hostname, String path) {
    if (hostname.isEmpty || path.isEmpty) return '';
    return 'https://$hostname$path';
  }

  static bool? _isIpv4Address(String address) {
    if (address.isEmpty) return null;

    final match = RegExp(
      r'^(\d{1,3}(?:\.\d{1,3}){3})(?::\d+)?$',
    ).firstMatch(address);
    if (match == null) return false;

    return match.group(1)!.split('.').every((part) => int.parse(part) <= 255);
  }

  static String _toHex(Uint8List bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static void _finish(_DnsStampReader reader) {
    if (!reader.isDone) {
      throw FormatException(
        'Unexpected trailing data at byte ${reader.offset} of the DNS Stamp.',
      );
    }
  }
}

class _DnsStampProperties {
  const _DnsStampProperties(this.dnssec, this.noLog, this.noFilter);

  final bool dnssec;
  final bool noLog;
  final bool noFilter;
}

class _DnsStampReader {
  _DnsStampReader(this._bytes);

  final Uint8List _bytes;
  int _offset = 0;

  int get offset => _offset;
  bool get isDone => _offset == _bytes.length;

  int readByte(String field) {
    if (isDone) {
      throw FormatException('DNS Stamp ended while reading $field.');
    }
    return _bytes[_offset++];
  }

  Uint8List readBytes(int length, String field) {
    if (length > _bytes.length - _offset) {
      throw FormatException('DNS Stamp ended while reading $field.');
    }
    final bytes = Uint8List.sublistView(_bytes, _offset, _offset + length);
    _offset += length;
    return bytes;
  }

  Uint8List readLpBytes(String field) {
    final length = readByte('$field length');
    return readBytes(length, field);
  }

  String readLpString(String field) {
    final bytes = readLpBytes(field);
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw FormatException('$field is not valid UTF-8.');
    }
  }

  List<Uint8List> readVlpBytes(String field) {
    final values = <Uint8List>[];

    while (true) {
      final prefix = readByte('$field length');
      final hasMore = prefix & 0x80 != 0;
      final length = prefix & 0x7f;

      if (length == 0 && !hasMore) {
        if (values.isNotEmpty) {
          throw FormatException('$field contains an empty trailing element.');
        }
        return values;
      }
      if (length == 0) {
        throw FormatException('$field contains an empty element.');
      }

      values.add(readBytes(length, field));
      if (!hasMore) return values;
    }
  }

  List<String> readVlpStrings(String field) {
    return readVlpBytes(field)
        .map((bytes) {
          try {
            return utf8.decode(bytes);
          } on FormatException {
            throw FormatException('$field is not valid UTF-8.');
          }
        })
        .toList(growable: false);
  }

  _DnsStampProperties readProperties() {
    final properties = readBytes(8, 'properties');
    return _DnsStampProperties(
      properties[0] & 0x01 != 0,
      properties[0] & 0x02 != 0,
      properties[0] & 0x04 != 0,
    );
  }
}
