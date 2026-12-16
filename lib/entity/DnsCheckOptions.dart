import 'package:json_annotation/json_annotation.dart';

part 'DnsCheckOptions.g.dart';

@JsonSerializable()
class DnsCheckOptions {
  String domain = "";

  int timeoutMs = 3000;

  int threadCount = 3;

  int testCount = 3;

  bool testTcp = false;

  bool testUdp = false;

  bool testDoH = false;

  bool filterNoLog = false;

  bool noContentFilter = false;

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
  }) {
    final option = DnsCheckOptions();
    option
      ..domain = domain ?? ""
      ..timeoutMs = timeoutMs ?? 3000
      ..threadCount = threadCount ?? 3
      ..testCount = testCount ?? 3
      ..testTcp = testTcp ?? false
      ..testUdp = testUdp ?? false
      ..testDoH = testDoH ?? false
      ..filterNoLog = filterNoLog ?? false
      ..noContentFilter = noContentFilter ?? false;
    return option;
  }

  factory DnsCheckOptions.fromJson(Map<String, dynamic> json) =>
      _$DnsCheckOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$DnsCheckOptionsToJson(this);
}
