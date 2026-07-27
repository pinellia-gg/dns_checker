import 'package:dns_checker/common/ConfigManager.dart';
import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsServer.dart';
import 'package:dns_checker/ext/DnsResolverExt.dart';
import 'package:dns_checker/repository/DnsDataReposifoty.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';
import 'package:flutter/cupertino.dart';

class DnsProvider extends ChangeNotifier {
  final _dnsRep = DnsDataRepository();

  bool isTesting = false;

  String _domain = "";

  String get domain => _domain;

  int _timeout = 3;

  int get timeout => _timeout;

  int _threadCount = 3;

  int get threadCount => _threadCount;

  int _testCount = 3;

  int get testCount => _testCount;

  bool _testTcp = false;

  bool get testTcp => _testTcp;

  bool _testUdp = false;

  bool get testUdp => _testUdp;

  bool _testDoH = false;

  bool get testDoH => _testDoH;

  bool _filterNoLog = false;

  bool get filterNoLog => _filterNoLog;

  bool _noContentFilter = false;

  bool get noContentFilter => _noContentFilter;

  List<DnsResolverVo> dnsResolverVos = List.empty(growable: true);

  // List<DnsResolver> filteredResolvers = List.empty(growable: true);

  List<DnsResolverVo> filteredResolverVos = <DnsResolverVo>[];

  DnsProvider() {
    _loadSavedConfig();
  }

  void _loadSavedConfig() {
    _domain = ConfigManager().domain;
    _testCount = ConfigManager().testCount;
    _timeout = ConfigManager().singleProtocolTimeout;
    _threadCount = ConfigManager().threadCount;

    _testTcp = ConfigManager().testTcp;
    _testUdp = ConfigManager().testUdp;
    _testDoH = ConfigManager().testDoh;

    _filterNoLog = ConfigManager().filterNoLog;
    _noContentFilter = ConfigManager().noContentFilter;
  }

  Future<void> startTest() async {
    _checkTestItems();
    _notifyTestStarted();

    bool isSuccess = await _dnsRep.downloadFiles();

    if (!isSuccess) {
      _notifyTestFinished();
      return;
    }

    String content = await _dnsRep.readPublicResolversString();

    if (content.isEmpty) {
      _notifyTestFinished();
      return;
    }

    _parseContent(content);

    _notifyTestFinished();
  }

  void _checkTestItems() {
    if (_testTcp || _testUdp || _testDoH == false) {
      _testTcp = _testUdp = _testDoH = true;
    }
    notifyListeners();
  }

  void _parseContent(String content) {
    List<String> lines = content.split("\n");
    List<DnsResolver> resolvers = List.empty(growable: true);

    // DnsServer? server;
    DnsResolver? dnsResolver;

    for (var line in lines) {
      if (line.isEmpty) continue;

      if (line.startsWith("##")) {
        //new resolver
        if (dnsResolver != null) {
          resolvers.add(dnsResolver);
          dnsResolver = null;
        }

        final serverName = line.replaceAll(RegExp("##"), "").trim();
        dnsResolver = DnsResolver(serverName);
      } else if (line.startsWith(RegExp("sdns"))) {
        dnsResolver?.sdns.add(line.trim());
        final server = DnsServer().parseFromStamp(line.trim());
        dnsResolver?.dnsServers.add(server);
      } else {
        dnsResolver?.description += line.trim();
      }
    }

    notifyServerDataChanged(resolvers);
  }

  void notifyServerDataChanged(List<DnsResolver> resolvers) {
    dnsResolverVos.clear();
    dnsResolverVos.addAll(
      resolvers.map((it) {
        return it.toDnsResolverVo();
      }),
    );

    _updateFilterResult();
    notifyListeners();
  }

  void _updateFilterResult() {
    final list = <DnsResolverVo>{};
    for (final resolverVo in dnsResolverVos) {
      if (_filterNoLog == true &&
          resolverVo.resolver.dnsServers.any((it) {
            return it.noLog == false;
          })) {
        continue;
      }

      if (_noContentFilter == true &&
          resolverVo.resolver.dnsServers.any((it) {
            return it.noFilter == false;
          })) {
        continue;
      }

      list.add(resolverVo);
    }

    filteredResolverVos.clear();
    filteredResolverVos.addAll(list);
  }

  void _notifyTestStarted() {
    isTesting = true;
    notifyListeners();
  }

  void _notifyTestFinished() {
    isTesting = false;
    notifyListeners();
  }

  void updateFilter({bool? filterNoLog, bool? noContentFilter}) {
    _filterNoLog = filterNoLog ?? _filterNoLog;
    _noContentFilter = noContentFilter ?? _noContentFilter;

    _updateFilterResult();
    notifyListeners();
  }

  void updateTestItem({bool? testTcp, bool? testUdp, bool? testDoH}) {
    _testTcp = testTcp ?? _testTcp;
    _testUdp = testUdp ?? _testUdp;
    _testDoH = testDoH ?? _testDoH;

    notifyListeners();
  }

  void updateConfig({
    String? domain,
    int? timeout,
    int? threadCount,
    int? testCount,
    bool? testTcp,
    bool? testUdp,
    bool? testDoH,
    bool? noLog,
    bool? noFilter,
  }) {
    _domain = domain ?? "www.google.com";
    _timeout = timeout ?? 3;
    _threadCount = threadCount ?? 3;
    _testCount = testCount ?? 3;
    _testTcp = testTcp ?? _testTcp;
    _testUdp = testUdp ?? _testUdp;
    _testDoH = testDoH ?? _testDoH;
    _filterNoLog = noLog ?? _filterNoLog;
    _noContentFilter = noFilter ?? _noContentFilter;
    _updateFilterResult();
    notifyListeners();


    ConfigManager().updateConfig(
      domain: domain,
      timeout: timeout,
      threadCount: threadCount,
      testCount: testCount,
      testTcp: testTcp,
      testUdp: testUdp,
      testDoH: testDoH,
      noLog: noLog,
      noFilter: noFilter,
    );
  }
}
