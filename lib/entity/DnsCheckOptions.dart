import 'package:json_annotation/json_annotation.dart';

part 'DnsCheckOptions.g.dart';

@JsonSerializable()
class DnsCheckOptions {
  static const String defaultDomain = "www.google.com";

  String domain = defaultDomain;

  int timeoutMs = 3000;

  int threadCount = 3;

  int testCount = 3;

  bool testTcp = true;

  bool testUdp = true;

  bool testDoH = true;

  bool filterNoLog = false;

  bool noContentFilter = false;

  bool supportIPv4 = true;

  bool supportIPv6 = true;

  DnsCheckOptions();

  DnsCheckOptions copyWith({
    String? domain,
    int? timeoutMs,
    int? threadCount,
    int? testCount,
    bool? testTcp,
    bool? testUdp,
    bool? testDoH,
    bool? filterNoLog,
    bool? noContentFilter,
    bool? supportIPv4,
    bool? supportIPv6,
  }) {
    final option = DnsCheckOptions();
    option
      ..domain = domain ?? this.domain
      ..timeoutMs = timeoutMs ?? this.timeoutMs
      ..threadCount = threadCount ?? this.threadCount
      ..testCount = testCount ?? this.testCount
      ..testTcp = testTcp ?? this.testTcp
      ..testUdp = testUdp ?? this.testUdp
      ..testDoH = testDoH ?? this.testDoH
      ..filterNoLog = filterNoLog ?? this.filterNoLog
      ..noContentFilter = noContentFilter ?? this.noContentFilter
      ..supportIPv4 = supportIPv4 ?? this.supportIPv4
      ..supportIPv6 = supportIPv6 ?? this.supportIPv6;
    return option;
  }

  factory DnsCheckOptions.fromJson(Map<String, dynamic> json) {
    final options = _$DnsCheckOptionsFromJson(json);
    if (options.domain.trim().isEmpty) {
      options.domain = defaultDomain;
    }
    if (!options.testTcp && !options.testUdp && !options.testDoH) {
      options.testTcp = options.testUdp = options.testDoH = true;
    }
    return options;
  }

  Map<String, dynamic> toJson() => _$DnsCheckOptionsToJson(this);
}
