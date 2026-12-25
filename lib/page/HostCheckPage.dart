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

  var _isTestStarted = false;

  var _onlyShowAvailable = false;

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
    final dnsProvider = context.watch<DnsProvider>();
    _isTestStarted = dnsProvider.isTesting;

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
    final dnsProvider = context.watch<DnsProvider>();
    final l10n = AppLocalizations.of(context)!;
    final isTesting = context.select<DnsProvider, bool>((provider) => provider.isTesting);
    final totalTestServerSize = context.select<DnsProvider, int>((dnsProvider) => dnsProvider.totalTestSize);
    final testedSize = context.select<DnsProvider, int>((dnsProvider) => dnsProvider.testVoSize);

    return Row(
      children: [
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.isTesting,
          builder: (context, isTesting, child) {
            return ElevatedButton(
              onPressed: () {
                if (!isTesting) {
                  dnsProvider.startTest();
                } else {
                  dnsProvider.stopTest();
                }
              },
              child: Consumer<DnsProvider>(
                builder: (context, dnsProvider, child) {
                  return Text(dnsProvider.isTesting ? l10n.stopTesting : l10n.startTesting);
                },
              ),
            );
          },
        ),
        SizedBox(width: 10),

        Text(isTesting ? l10n.testing_num_num(testedSize, totalTestServerSize) : ""),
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
              const Spacer(flex: 1),
              Checkbox(
                value: _onlyShowAvailable,
                onChanged: (newValue) {
                  _onlyShowAvailable = newValue ?? false;
                  dnsProvider.changeOnlyShowAvailable(_onlyShowAvailable);
                },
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
    final dnsProvider = context.watch<DnsProvider>();
    final dnsResolverVos = dnsProvider.filteredResolverVos;
    final l10n = AppLocalizations.of(context)!;

    final table = DataTable(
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
      rows: <DataRow>[for (DnsResolverVo vo in dnsResolverVos) _buildDnsRow(vo)],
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

  Widget _buildServerItem(int index, DnsResolverVo resolverVo) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            _showServerInfoDialog(resolverVo);
          },
          child: Container(
            width: 400,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(0),
            ),
            child: Text(resolverVo.resolver.name),
          ),
        ),
        Container(
          width: 250,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: _buildLatencyResult(
            min: resolverVo.result.tcpTestResult.min,
            max: resolverVo.result.tcpTestResult.max,
            average: resolverVo.result.tcpTestResult.average,
            lostRate: resolverVo.result.tcpTestResult.packageLostRate,
          ),
        ),
        Container(
          width: 250,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: _buildLatencyResult(
            min: resolverVo.result.udpTestResult.min,
            max: resolverVo.result.udpTestResult.max,
            average: resolverVo.result.udpTestResult.average,
            lostRate: resolverVo.result.udpTestResult.packageLostRate,
          ),
        ),
        Container(
          width: 250,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: _buildLatencyResult(
            min: resolverVo.result.dohTestResult.min,
            max: resolverVo.result.dohTestResult.max,
            average: resolverVo.result.dohTestResult.average,
            lostRate: resolverVo.result.dohTestResult.packageLostRate,
          ),
        ),
      ],
    );

    /*    return Container(
      padding: EdgeInsets.all(0),
      color: (index % 2 != 0) ? Color(0x80dddddd) : Colors.white,
      child: row,
    );*/

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.all(0),
        color: (index % 2 != 0) ? Color(0x80dddddd) : Colors.white,
        child: row,
      ),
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
    var configRow = Row(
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
            enabled: !_isTestStarted,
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
            enabled: !_isTestStarted,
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
            enabled: !_isTestStarted,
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
            enabled: !_isTestStarted,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                configRow,
                // SizedBox(height: 16),
                // domainRow
              ],
            ),

            /*          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 16),
            ],
          ),*/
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
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.dnsCheckOptions.testTcp,
          builder: (context, testTcp, child) {
            return Checkbox(
              value: testTcp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(testTcp: it == true),
                      );
                    },
            );
          },
        ),
        Text("TCP"),

        SizedBox(width: 12),

        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.dnsCheckOptions.testUdp,
          builder: (context, testUdp, child) {
            return Checkbox(
              value: testUdp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(testUdp: it == true),
                      );
                    },
            );
          },
        ),
        Text("UDP"),

        SizedBox(width: 12),

        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.dnsCheckOptions.testDoH,
          builder: (context, testDoH, child) {
            return Checkbox(
              value: testDoH,
              onChanged: _isTestStarted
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
    final dnsProvider = context.watch<DnsProvider>();
    final supportIPv4 = dnsProvider.dnsCheckOptions.supportIPv4;
    final supportIPv6 = dnsProvider.dnsCheckOptions.supportIPv6;
    final isTestStarted = dnsProvider.isTesting;

    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.filter_colon, style: TextStyle(fontWeight: FontWeight.bold)),
        //zero log
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.dnsCheckOptions.filterNoLog,
          builder: (context, noLog, child) {
            return Checkbox(
              value: noLog,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(filterNoLog: it == true),
                      );
                    },
            );
          },
        ),
        Text(l10n.noLogging),

        SizedBox(width: 8),
        //content filter
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.dnsCheckOptions.noContentFilter,
          builder: (context, noContentFilter, child) {
            return Checkbox(
              value: noContentFilter,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(noContentFilter: it == true),
                      );
                    },
            );
          },
        ),
        Text(l10n.noContentFiltering),
        SizedBox(width: 15),

        SizedBox(height: 12, width: 2, child: VerticalDivider(width: 1, thickness: 1)),
        SizedBox(width: 15),
        Text(l10n.network_type_colon, style: TextStyle(fontWeight: FontWeight.bold)),
        Checkbox(
          value: supportIPv4,
          onChanged: isTestStarted
              ? null
              : (newValue) {
                  if (newValue == true) {
                    dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv4: true));
                  } else if (supportIPv6 == true) {
                    dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv4: false));
                  }
                },
        ),
        Text("IPv4"),
        SizedBox(width: 8),
        Checkbox(
          value: supportIPv6,
          onChanged: isTestStarted
              ? null
              : (newValue) {
                  if (newValue == true) {
                    dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv6: true));
                  } else if (supportIPv4 == true) {
                    dnsProvider.updateTestOptions(dnsProvider.dnsCheckOptions.copyWith(supportIPv6: false));
                  }
                },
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
