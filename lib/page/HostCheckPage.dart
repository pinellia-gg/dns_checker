import 'dart:async';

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

  late StreamSubscription<SnackBarMessage> _messageSub;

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
      if (context.mounted) {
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
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dnsProvider = context.watch<DnsProvider>();
    _isTestStarted = dnsProvider.isTesting;

    return Scaffold(appBar: null, body: _buildBody());
  }

  Widget _buildBody() {
    final dnsProvider = context.watch<DnsProvider>();
    final l10n = AppLocalizations.of(context)!;

    Column c = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildConfigRow(),
        SizedBox(height: 1),
        _buildTestItemsRow(),
        SizedBox(height: 1),
        _buildFilterRow(),
        SizedBox(height: 1),
        Align(
          alignment: Alignment.centerLeft,
          child: Selector<DnsProvider, bool>(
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
                    return Text(
                      dnsProvider.isTesting
                          ? l10n.stopTesting
                          : l10n.startTesting,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(3),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Container(padding: EdgeInsets.all(8), child: c),
          ),

          SizedBox(height: 10),

          Expanded(child: Card(child: _buildDnsTable())),
        ],
      ),
    );
  }

  void loadSettings() {
    final dnsProvider = context.read<DnsProvider>();
    _domainEditCtrl.text = dnsProvider.dnsCheckOptions.domain;
    _threadCountCtrl.text = "${dnsProvider.dnsCheckOptions.threadCount}";
    _checkCountCtrl.text = "${dnsProvider.dnsCheckOptions.testCount}";
    _timeoutEditCtrl.text = "${dnsProvider.dnsCheckOptions.timeoutMs}";
  }

  Widget _buildDnsTable() {
    final dnsProvider = context.watch<DnsProvider>();
    final dnsResolverVos = dnsProvider.filteredResolverVos;
    final l10n = AppLocalizations.of(context)!;

    final titleRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 400,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text(l10n.name, style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        Container(
          width: 250,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("TCP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        Container(
          width: 250,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("UDP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Container(
          width: 250,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: const Text(
            "DoH",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );

    /*    final listView = ListView.builder(
      itemCount: dnsResolverVos.length,
      itemBuilder: (context, index) {
        final resolverVo = dnsResolverVos[index];
        return _buildServerItem(index, resolverVo);
      },
    );*/

    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.totalServers(dnsResolverVos.length)),
          SizedBox(height: 12),
          titleRow,
          Expanded(
            child: Consumer<DnsProvider>(
              builder: (context, dnsProvider, child) {
                final voList = dnsProvider.filteredResolverVos;
                return ListView.builder(
                  itemCount: voList.length,
                  itemBuilder: (context, index) {
                    final resolverVo = voList[index];
                    return _buildServerItem(index, resolverVo);
                  },
                );
              },
            ),
          ),
        ],
      ),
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

  Widget _buildLatencyResult({
    required int min,
    required int max,
    required int average,
    required double lostRate,
  }) {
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
          Text(
            _latencyToText(min),
            style: const TextStyle(color: Colors.green),
          ),
          const Text(" / "),
          Text(
            _latencyToText(max),
            style: const TextStyle(color: Colors.orange),
          ),
          const Text(" / "),
          Text(
            _latencyToText(average),
            style: const TextStyle(color: Colors.blue),
          ),
          const Text(" / "),
          Text(
            "${(lostRate * 100).toInt()}%",
            style: TextStyle(color: lostColor),
          ),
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
                "www.google.com",
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
              // Adjust padding
              counterText: "",
            ),
          ),
        ),
        SizedBox(width: 20),
      ],
    );

    // Row domainRow = Row(
    //   mainAxisSize: MainAxisSize.min,
    //   crossAxisAlignment: CrossAxisAlignment.center,
    //   children: [
    //
    //   ],
    // );

    return Container(
      padding: EdgeInsets.all(4),
      // color: Colors.blue,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Text(
              l10n.testConfiguration,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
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
        SizedBox(width: 38),

        Text("TCP:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) =>
              dnsProvider.dnsCheckOptions.testTcp,
          builder: (context, testTcp, child) {
            return Checkbox(
              value: testTcp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(
                          testTcp: it == true,
                        ),
                      );
                    },
            );
          },
        ),

        SizedBox(width: 12),

        Text("UDP:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) =>
              dnsProvider.dnsCheckOptions.testUdp,
          builder: (context, testUdp, child) {
            return Checkbox(
              value: testUdp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(
                          testUdp: it == true,
                        ),
                      );
                    },
            );
          },
        ),

        SizedBox(width: 12),

        Text("DoH:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) =>
              dnsProvider.dnsCheckOptions.testDoH,
          builder: (context, testDoH, child) {
            return Checkbox(
              value: testDoH,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(
                          testDoH: it == true,
                        ),
                      );
                    },
            );
          },
        ),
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
        Text(l10n.filter, style: TextStyle(fontWeight: FontWeight.bold)),

        SizedBox(width: 32),

        Text(l10n.noLogging),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) =>
              dnsProvider.dnsCheckOptions.filterNoLog,
          builder: (context, noLog, child) {
            return Checkbox(
              value: noLog,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(
                          filterNoLog: it == true,
                        ),
                      );
                    },
            );
          },
        ),
        SizedBox(width: 16),
        Text(l10n.noContentFiltering),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) =>
              dnsProvider.dnsCheckOptions.noContentFilter,
          builder: (context, noContentFilter, child) {
            return Checkbox(
              value: noContentFilter,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateTestOptions(
                        dnsProvider.dnsCheckOptions.copyWith(
                          noContentFilter: it == true,
                        ),
                      );
                    },
            );
          },
        ),
      ],
    );

    return Container(padding: EdgeInsets.all(4), child: filterRow);
  }

  void _addObservers() {
    final dnsProvider = context.read<DnsProvider>();
    _domainEditCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(
          domain: _domainEditCtrl.text.trim(),
        ),
      );
    });

    _threadCountCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(
          threadCount: _threadCountCtrl.text.trim().toInt(3),
        ),
      );
    });

    _timeoutEditCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(
          timeoutMs: _timeoutEditCtrl.text.trim().toInt(3000),
        ),
      );
    });

    _checkCountCtrl.addListener(() {
      dnsProvider.updateTestOptions(
        dnsProvider.dnsCheckOptions.copyWith(
          testCount: _checkCountCtrl.text.trim().toInt(3),
        ),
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
                Text(
                  l10n.ipAddress,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(ipSet.join(" , ")),
              ],
            ),

            if (hostSet.isNotEmpty) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.hostname,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SelectableText(hostSet.join(" , ")),
                ],
              ),
            ],

            if (port != null) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.port,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(port.toString()),
                ],
              ),
            ],

            if (supportDoh) ...[
              SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "DoH:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SelectableText("https://${hostSet.first}/dns-query"),
                ],
              ),
            ],

            SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.noLogging,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (noLog) Text(l10n.yes) else Text(l10n.no),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.contentFiltering,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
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
