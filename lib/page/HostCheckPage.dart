import 'package:dns_checker/entity/SnackBarMessage.dart';
import 'package:dns_checker/ext/StringExt.dart';
import 'package:dns_checker/l10n/app_localizations.dart';
import 'package:dns_checker/provider/DnsProvider.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:provider/provider.dart';

class HostCheckPage extends StatefulWidget {
  @Preview(name: "home")
  const HostCheckPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MainHomeState();
  }
}

class _MainHomeState extends State<HostCheckPage> {
  //检查线程数
  final TextEditingController _threadCountCtrl = TextEditingController();

  //检查次数
  final TextEditingController _checkCountCtrl = TextEditingController();

  //域名
  final TextEditingController _domainEditCtrl = TextEditingController();

  //超时时间
  final TextEditingController _timeoutEditCtrl = TextEditingController();

  var _isSearching = false;

  @override
  void initState() {
    super.initState();
    _subscribeMsg();
    loadSettings();
    _addObservers();
  }

  void _subscribeMsg() {
    final dnsProvider = context.read<DnsProvider>();
    dnsProvider.messageController.listen((msg) {
      if (!context.mounted) return;

      Color color = Colors.white;
      if (msg.msgLevel == SnackBarMsgLevel.WARNING) {
        color = Colors.yellow;
      } else if (msg.msgLevel == SnackBarMsgLevel.ERROR) {
        color = Colors.red;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg.content, style: TextStyle(color: color)),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('HostCheckPage build');

    return Scaffold(appBar: null, body: _buildBody());
  }

  Widget _buildBody() {
    return Container(
      padding: EdgeInsets.all(3),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Container(padding: EdgeInsets.all(8), child: _buildFuncArea()),
          ),

          SizedBox(height: 10),

          Expanded(child: Card(child: _buildDnsArea())),
        ],
      ),
    );
  }

  Widget _buildFuncArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildConfigRow(),
        SizedBox(height: 1),
        _buildTestItemsRow(),
        SizedBox(height: 1),
        _buildFilterRow(),
        SizedBox(height: 1),
        _buildFuncBtnRow(),
      ],
    );
  }

  Widget _buildFuncBtnRow() {
    final dnsProv = context.read<DnsProvider>();
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.isTesting,
          builder: (context, isTesting, child) {
            return ElevatedButton(
              onPressed: () {
                if (!isTesting) {
                  dnsProv.startTest();
                } else {
                  dnsProv.stopTest();
                }
              },
              child: Text(isTesting ? l10n.stopTesting : l10n.startTesting),
            );
          },
        ),
        SizedBox(width: 10),

        Selector<DnsProvider, ({bool isTesting, int testedSize, int totalTestServerSize})>(
          builder: (context, state, child) {
            return Text(state.isTesting ? l10n.testing_num_num(state.testedSize, state.totalTestServerSize) : "");
          },
          selector: (context, dnsProvider) => (
            isTesting: dnsProvider.isTesting,
            testedSize: dnsProvider.testVoSize,
            totalTestServerSize: dnsProvider.totalTestSize,
          ),
        ),
      ],
    );
  }

  Widget _buildDnsArea() {
    final l10n = AppLocalizations.of(context)!;
    final dnsProvider = context.read<DnsProvider>();

    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 20, height: 20),
              Text(l10n.dns_server_list, style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(width: 20),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.centerRight,
                child: _isSearching
                    ? SizedBox(
                        width: 250,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: l10n.search,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                            prefixIconConstraints: const BoxConstraints.tightFor(width: 36, height: 36),
                            suffixIconConstraints: const BoxConstraints.tightFor(width: 36, height: 36),
                            prefixIcon: const Icon(Icons.search, size: 18),
                            suffixIcon: IconButton(
                              iconSize: 18,
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                setState(() {
                                  _isSearching = false;
                                  dnsProvider.updateSearchKey("");
                                });
                              },
                              icon: const Icon(Icons.close),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          style: TextStyle(fontSize: 12),
                          onChanged: (searchKey) {
                            dnsProvider.updateSearchKey(searchKey);
                          },
                        ),
                      )
                    : IconButton(
                        onPressed: () {
                          setState(() {
                            _isSearching = true;
                          });
                        },
                        icon: const Icon(Icons.search),
                      ),
              ),

              const Spacer(flex: 1),
              Selector<DnsProvider, bool>(
                builder: (context, onlyShowAvailable, child) {
                  return Checkbox(
                    value: onlyShowAvailable,
                    onChanged: (newValue) {
                      dnsProvider.changeOnlyShowAvailable(newValue ?? false);
                    },
                  );
                },
                selector: (context, provider) => provider.onlyShowAvailable,
              ),

              Text(l10n.only_show_available),
              const SizedBox(width: 5),
              const SizedBox(width: 5, height: 15, child: VerticalDivider(width: 1, thickness: 1)),
              const SizedBox(width: 10),
              Selector<DnsProvider, int>(
                selector: (context, dnsProvider) => dnsProvider.filteredResolverVos.length,
                builder: (context, serverSize, child) {
                  return Text(l10n.total_num(serverSize));
                },
              ),
            ],
          ),
        ),

        SizedBox(height: 5),

        Expanded(child: _buildDnsTableV2()),
      ],
    );
  }

  void loadSettings() {
    final dnsProvider = context.read<DnsProvider>();
    _domainEditCtrl.text = dnsProvider.dnsCheckOptions.domain;
    _threadCountCtrl.text = "${dnsProvider.dnsCheckOptions.threadCount}";
    _checkCountCtrl.text = "${dnsProvider.dnsCheckOptions.testCount}";
    _timeoutEditCtrl.text = "${dnsProvider.dnsCheckOptions.timeoutMs}";
  }

  Widget _buildDnsTableV2() {
    final l10n = AppLocalizations.of(context)!;

    final table = Selector<DnsProvider, int>(
      builder: (context, tableVersion, child) {
        debugPrint('Dns Table build');

        final vos = context.read<DnsProvider>().filteredResolverVos;

        return DataTable(
          columns: <DataColumn>[
            // DataColumn(label: Text("")),
            DataColumn(
              label: Text("No.", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(l10n.name, style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text("TCP", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text("UDP", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text("DoH", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(l10n.operation, style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
          rows: <DataRow>[for (DnsResolverVo vo in vos) _buildDnsRow(vo)],
        );
      },
      selector: (context, dnsProvider) => dnsProvider.tableVersion,
    );

    final scs = SingleChildScrollView(child: table);

    return scs;
  }

  DataRow _buildDnsRow(DnsResolverVo vo) {
    final l10n = AppLocalizations.of(context)!;

    return DataRow(
      cells: <DataCell>[
        DataCell(Text("${vo.index}")),
        DataCell(
          GestureDetector(
            onTap: () {
              _showServerInfoDialog(vo);
            },
            child: Text(vo.resolver.name),
          ),
        ),
        DataCell(
          _buildLatencyResult(
            min: vo.result.tcpTestResult.min,
            max: vo.result.tcpTestResult.max,
            average: vo.result.tcpTestResult.average,
            lostRate: vo.result.tcpTestResult.packageLostRate,
          ),
        ),
        DataCell(
          _buildLatencyResult(
            min: vo.result.udpTestResult.min,
            max: vo.result.udpTestResult.max,
            average: vo.result.udpTestResult.average,
            lostRate: vo.result.udpTestResult.packageLostRate,
          ),
        ),
        DataCell(
          _buildLatencyResult(
            min: vo.result.dohTestResult.min,
            max: vo.result.dohTestResult.max,
            average: vo.result.dohTestResult.average,
            lostRate: vo.result.dohTestResult.packageLostRate,
          ),
        ),
        DataCell(
          Selector<DnsProvider, bool>(
            builder: (context, isTesting, child) => TextButton(
              onPressed: isTesting
                  ? null
                  : () {
                      context.read<DnsProvider>().startSingleTest(vo);
                    },
              child: Text(l10n.test),
            ),
            selector: (context, dnsProvider) => dnsProvider.isTesting,
          ),
        ),
      ],
      selected: vo.isSelected,
      onSelectChanged: (newValue) {
        context.read<DnsProvider>().updateSelected(vo, newValue ?? false);
      },
    );
  }

  Widget _buildLatencyResult({required int min, required int max, required int average, required double lostRate}) {
    final l10n = AppLocalizations.of(context)!;
    final Color lostColor;
    if (lostRate > 0) {
      lostColor = Colors.red;
    } else {
      lostColor = Colors.grey;
    }

    return Tooltip(
      message: l10n.latencyTooltip(
        _latencyToText(min),
        _latencyToText(max),
        _latencyToText(average),
        (lostRate * 100).toInt(),
      ),
      preferBelow: true,
      verticalOffset: 20,
      waitDuration: const Duration(milliseconds: 300),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(_latencyToText(min), style: const TextStyle(color: Colors.green)),
          const Text(" / "),
          Text(_latencyToText(max), style: const TextStyle(color: Colors.orange)),
          const Text(" / "),
          Text(_latencyToText(average), style: const TextStyle(color: Colors.blue)),
          const Text(" / "),
          Text("${(lostRate * 100).toInt()}%", style: TextStyle(color: lostColor)),
        ],
      ),
    );
  }

  Widget _buildConfigRow() {
    final l10n = AppLocalizations.of(context)!;

    final configRow = Selector<DnsProvider, bool>(
      builder: (context, isTesting, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(l10n.testDomain),
            SizedBox(width: 16),
            SizedBox(
              width: 200,
              child: TextField(
                controller: _domainEditCtrl,
                maxLength: 50,
                maxLines: 1,
                enabled: !isTesting,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: ShapedInputBorder(
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  hint: Text(
                    "www.google.com",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                  // Adjust padding
                  counterText: "",
                ),
              ),
            ),

            SizedBox(width: 32),
            Text(l10n.perProtocolTimeout),
            SizedBox(width: 16),
            SizedBox(
              width: 100,
              child: TextField(
                controller: _timeoutEditCtrl,
                maxLength: 6,
                maxLines: 1,
                enabled: !isTesting,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: ShapedInputBorder(
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  hint: Text(
                    "3000",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                  // Adjust padding
                  counterText: "",
                ),
              ),
            ),

            SizedBox(width: 20),

            Text(l10n.testThreadCount),
            SizedBox(width: 8),
            SizedBox(
              width: 50,
              child: TextField(
                controller: _threadCountCtrl,
                maxLength: 2,
                maxLines: 1,
                enabled: !isTesting,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: ShapedInputBorder(
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  hint: Text(
                    "3",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                  // Adjust padding
                  counterText: "",
                ),
              ),
            ),

            SizedBox(width: 30),

            Text(l10n.checkCount),
            SizedBox(width: 8),
            SizedBox(
              width: 50,
              child: TextField(
                controller: _checkCountCtrl,
                maxLength: 2,
                maxLines: 1,
                enabled: !isTesting,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: ShapedInputBorder(
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  hint: Text(
                    "3",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                  // Adjust padding
                  counterText: "",
                ),
              ),
            ),
            SizedBox(width: 20),
          ],
        );
      },
      selector: (context, dnsProvider) => dnsProvider.isTesting,
    );

    return Container(
      padding: EdgeInsets.all(4),
      // color: Colors.blue,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Text(l10n.testConfiguration, style: TextStyle(fontWeight: FontWeight.bold)),
            const VerticalDivider(
              width: 36, // 占用的总宽度
              thickness: 1, // 线宽
              color: Colors.grey,
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [configRow]),
          ],
        ),
      ),
    );
  }

  Widget _buildTestItemsRow() {
    final dnsProvider = context.read<DnsProvider>();
    final l10n = AppLocalizations.of(context)!;

    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.testItems, style: TextStyle(fontWeight: FontWeight.bold)),
        Selector<DnsProvider, ({bool isTestStarted, bool testTcp})>(
          selector: (context, dnsProvider) =>
              (isTestStarted: dnsProvider.isTesting, testTcp: dnsProvider.dnsCheckOptions.testTcp),
          builder: (context, state, child) {
            debugPrint('TCP Checkbox build');

            return Checkbox(
              value: state.testTcp,
              onChanged: state.isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(testTcp: it == true));
                    },
            );
          },
        ),
        Text("TCP"),

        SizedBox(width: 12),

        SizedBox(width: 4),
        Selector<DnsProvider, ({bool isTestStarted, bool testUdp})>(
          selector: (context, dnsProvider) =>
              (isTestStarted: dnsProvider.isTesting, testUdp: dnsProvider.dnsCheckOptions.testUdp),
          builder: (context, state, child) {
            debugPrint('UDP Checkbox build');

            return Checkbox(
              value: state.testUdp,
              onChanged: state.isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(testUdp: it == true));
                    },
            );
          },
        ),
        Text("UDP"),

        SizedBox(width: 12),

        SizedBox(width: 4),
        Selector<DnsProvider, ({bool isTestStarted, bool testDoH})>(
          selector: (context, dnsProvider) =>
              (isTestStarted: dnsProvider.isTesting, testDoH: dnsProvider.dnsCheckOptions.testDoH),
          builder: (context, state, child) {
            debugPrint('DOH Checkbox build');

            return Checkbox(
              value: state.testDoH,
              onChanged: state.isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(testDoH: it == true));
                    },
            );
          },
        ),
        Text("DoH"),
      ],
    );

    return Container(
      padding: EdgeInsets.all(4),
      // color: Colors.black,
      child: filterRow,
    );
  }

  Widget _buildFilterRow() {
    final l10n = AppLocalizations.of(context)!;
    final dnsProvider = context.read<DnsProvider>();

    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.filter_colon, style: TextStyle(fontWeight: FontWeight.bold)),
        //zero log
        Selector<DnsProvider, ({bool isTestStarted, bool filterNoLog})>(
          selector: (context, dnsProvider) =>
              (isTestStarted: dnsProvider.isTesting, filterNoLog: dnsProvider.dnsCheckOptions.filterNoLog),
          builder: (context, state, child) {
            return Checkbox(
              value: state.filterNoLog,
              onChanged: state.isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(filterNoLog: it == true));
                    },
            );
          },
        ),
        Text(l10n.noLogging),

        SizedBox(width: 8),
        //content filter
        Selector<DnsProvider, ({bool isTestStarted, bool noContentFilter})>(
          selector: (context, dnsProvider) =>
              (isTestStarted: dnsProvider.isTesting, noContentFilter: dnsProvider.dnsCheckOptions.noContentFilter),
          builder: (context, state, child) {
            return Checkbox(
              value: state.noContentFilter,
              onChanged: state.isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(noContentFilter: it == true));
                    },
            );
          },
        ),
        Text(l10n.noContentFiltering),
        SizedBox(width: 15),

        SizedBox(height: 12, width: 2, child: VerticalDivider(width: 1, thickness: 1)),
        SizedBox(width: 15),
        Text(l10n.network_type_colon, style: TextStyle(fontWeight: FontWeight.bold)),
        Selector<DnsProvider, ({bool isTestStarted, bool supportIPv4, bool supportIPv6})>(
          builder: (context, state, child) {
            return Checkbox(
              value: state.supportIPv4,
              onChanged: state.isTestStarted
                  ? null
                  : (newValue) {
                      if (newValue == true) {
                        dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv4: true));
                      } else if (state.supportIPv6 == true) {
                        dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv4: false));
                      }
                    },
            );
          },
          selector: (context, dnsProvider) => (
            isTestStarted: dnsProvider.isTesting,
            supportIPv4: dnsProvider.dnsCheckOptions.supportIPv4,
            supportIPv6: dnsProvider.dnsCheckOptions.supportIPv6,
          ),
        ),
        Text("IPv4"),
        SizedBox(width: 8),

        Selector<DnsProvider, ({bool isTestStarted, bool supportIPv4, bool supportIPv6})>(
          builder: (context, state, child) {
            return Checkbox(
              value: state.supportIPv6,
              onChanged: state.isTestStarted
                  ? null
                  : (newValue) {
                      if (newValue == true) {
                        dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv6: true));
                      } else if (state.supportIPv4 == true) {
                        dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv6: false));
                      }
                    },
            );
          },
          selector: (context, dnsProvider) => (
            isTestStarted: dnsProvider.isTesting,
            supportIPv4: dnsProvider.dnsCheckOptions.supportIPv4,
            supportIPv6: dnsProvider.dnsCheckOptions.supportIPv6,
          ),
        ),
        Text("IPv6"),
      ],
    );

    return Container(padding: EdgeInsets.all(4), child: filterRow);
  }

  void _addObservers() {
    final dnsProvider = context.read<DnsProvider>();
    _domainEditCtrl.addListener(() {
      dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(domain: _domainEditCtrl.text.trim()));
    });

    _threadCountCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(threadCount: _threadCountCtrl.text.trim().toInt(3)),
      );
    });

    _timeoutEditCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(timeoutMs: _timeoutEditCtrl.text.trim().toInt(3000)),
      );
    });

    _checkCountCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(testCount: _checkCountCtrl.text.trim().toInt(3)),
      );
    });
  }

  String _latencyToText(int latency) {
    if (latency <= 0) {
      return "-";
    }

    return "$latency";
  }

  void _showServerInfoDialog(DnsResolverVo vo) {
    final l10n = AppLocalizations.of(context)!;
    final ipSet = vo.resolver.dnsServers.map((s) => s.address).toSet();
    final hostSet = vo.resolver.dnsServers.map((s) => s.hostname).toSet();
    final port = vo.resolver.dnsServers.firstOrNull?.serverPort;
    bool supportDoh = vo.resolver.dnsServers.firstOrNull?.supportDoH ?? false;
    final noLog = vo.resolver.dnsServers.every((s) => s.noLog);
    final noContentFilter = vo.resolver.dnsServers.every((s) => s.noFilter);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(l10n.dnsServerInformation),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.ipAddress, style: TextStyle(fontWeight: FontWeight.bold)),
                SelectableText(ipSet.join(" , ")),
              ],
            ),

            if (hostSet.isNotEmpty) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.hostname, style: TextStyle(fontWeight: FontWeight.bold)),
                  SelectableText(hostSet.join(" , ")),
                ],
              ),
            ],

            if (port != null) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.port, style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(port.toString()),
                ],
              ),
            ],

            if (supportDoh) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("DoH:", style: TextStyle(fontWeight: FontWeight.bold)),
                  SelectableText("https://${hostSet.first}/dns-query"),
                ],
              ),
            ],

            SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.noLogging, style: TextStyle(fontWeight: FontWeight.bold)),
                if (noLog) Text(l10n.yes) else Text(l10n.no),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.contentFiltering, style: TextStyle(fontWeight: FontWeight.bold)),
                if (noContentFilter) Text(l10n.none) else Text(l10n.enabled),
              ],
            ),
            SizedBox(height: 50, width: 500),
          ],
        ),
        actions: [
          TextButton(
            child: Text(l10n.close),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
