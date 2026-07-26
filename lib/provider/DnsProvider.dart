import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsServer.dart';
import 'package:dns_checker/repository/DnsDataReposifoty.dart';
import 'package:flutter/cupertino.dart';

class DnsProvider extends ChangeNotifier {
  final _dnsRep = DnsDataRepository();

  bool isTesting = false;

  bool _testTcp = false;

  bool _testUdp = false;

  bool _testDoH = false;

  bool _filterNoLog = false;

  bool _noContentFilter = false;

  List<DnsResolver> dnsResolvers = List.empty(growable: true);

  List<DnsResolver> filteredResolvers = List.empty(growable: true);

  Future<void> startTest() async {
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
    dnsResolvers.clear();
    dnsResolvers.addAll(resolvers);

    _updateFilterResult();
    notifyListeners();
  }

  void _updateFilterResult() {

    final list = <DnsResolver>{};
    for (final resolver in dnsResolvers) {
      if (_filterNoLog == true &&
          resolver.dnsServers.any((it) {
            return it.noLog == false;
          })) {
        continue;
      }

      if (_noContentFilter == true &&
          resolver.dnsServers.any((it) {
            return it.noFilter == false;
          })) {
        continue;
      }

      list.add(resolver);
    }

    filteredResolvers.clear();
    filteredResolvers.addAll(list);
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
  }

  void updateTestItem({bool testTcp = false, bool testUdp = false, bool testDoh = false}) {
    _testTcp = testTcp;
    _testUdp = testUdp;
    _testDoH = testDoh;
  }
}
