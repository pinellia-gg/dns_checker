import 'package:dns_checker/ext/StringExt.dart';
import 'package:dns_checker/provider/DnsProvider.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:provider/provider.dart';

class MainHomePage extends StatefulWidget {
  @Preview(name: "home")
  const MainHomePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MainHomeState();
  }
}

class _MainHomeState extends State<MainHomePage> {
  //检查线程数
  final TextEditingController _threadCountCtrl = TextEditingController();

  //检查次数
  final TextEditingController _checkCountCtrl = TextEditingController();

  //域名
  final TextEditingController _domainEditCtrl = TextEditingController();

  //超时时间
  final TextEditingController _timeoutEditCtrl = TextEditingController();

  var _isTestStarted = false;


  @override
  void initState() {
    super.initState();
    _addObservers();
  }

  @override
  Widget build(BuildContext context) {
    final dnsProvider = context.watch<DnsProvider>();
    _isTestStarted = dnsProvider.isTesting;

    return Scaffold(appBar: null, body: _buildBody());
  }

  Widget _buildBody() {
    final dnsProvider = context.watch<DnsProvider>();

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
          child: ElevatedButton(
            onPressed: () {
              // context.read<DnsProvider>().startTest();
              dnsProvider.startTest();
            },
            child: Consumer<DnsProvider>(
              builder: (context, dnsProvider, child) {
                return Text(dnsProvider.isTesting ? "停止测试" : "开始测试");
              },
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(3),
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

  void loadSettings() {}

  Widget _buildDnsTable() {
    final dnsProvider = context.watch<DnsProvider>();
    final dnsResolverVos = dnsProvider.filteredResolverVos;

    final titleRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 350,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("Name", style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        Container(
          width: 150,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("TCP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        Container(
          width: 150,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("UDP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Container(
          width: 150,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("DOH", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );

    final listView = ListView.builder(
      itemCount: dnsResolverVos.length,
      itemBuilder: (context, index) {
        final resolverVo = dnsResolverVos[index];
        return _buildServerItem(index, resolverVo);
      },
    );

    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("总数量：${dnsResolverVos.length}"),
          SizedBox(height: 12),
          titleRow,
          Expanded(child: listView),
        ],
      ),
    );
  }

  Widget _buildServerItem(int index, DnsResolverVo resolverVo) {
    // resolver.dnsServers[0].
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 350,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text(resolverVo.resolver.name),
        ),
        Container(
          width: 150,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text(
            "${resolverVo.result.tcpTestResult.min} / ${resolverVo.result.tcpTestResult.max} / ${resolverVo.result.tcpTestResult.average} / ${(resolverVo.result.tcpTestResult.packageLostRate * 100).toInt()}%",
          ),
        ),
        Container(
          width: 150,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text(
            "${resolverVo.result.udpTestResult.min} / ${resolverVo.result.tcpTestResult.max} / ${resolverVo.result.tcpTestResult.average} / ${(resolverVo.result.tcpTestResult.packageLostRate * 100).toInt()}%",
          ),
        ),
        Container(
          width: 150,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text(
            "${resolverVo.result.dohTestResult.min} / ${resolverVo.result.tcpTestResult.max} / ${resolverVo.result.tcpTestResult.average} / ${(resolverVo.result.tcpTestResult.packageLostRate * 100).toInt()}%",
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(0),
      color: (index % 2 != 0) ? Color(0x80dddddd) : Colors.white,
      child: row,
    );
  }

  Widget _buildConfigRow() {
    var configRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("检测域名:"),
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
              contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
              // Adjust padding
              counterText: "",
            ),
          ),
        ),

        SizedBox(width: 32),
        Text("单协议超时:"),
        SizedBox(width: 16),
        SizedBox(
          width: 100,
          child: TextField(
            controller: _timeoutEditCtrl,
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

        Text("测试线程数:"),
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

        Text("检查次数:"),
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
            Text("检测配置:", style: TextStyle(fontWeight: FontWeight.bold)),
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

    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("测试项：", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(width: 38),

        Text("TCP:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.testTcp,
          builder: (context, testTcp, child) {
            return Checkbox(
              value: testTcp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateConfig(testTcp: it == true);
                    },
            );
          },
        ),

        SizedBox(width: 12),

        Text("UDP:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.testUdp,
          builder: (context, testUdp, child) {
            return Checkbox(
              value: testUdp,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateConfig(testUdp: it == true);
                    },
            );
          },
        ),

        SizedBox(width: 12),

        Text("DoH:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.testDoH,
          builder: (context, testDoH, child) {
            return Checkbox(
              value: testDoH,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      dnsProvider.updateConfig(testDoH: it == true);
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
    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("过滤", style: TextStyle(fontWeight: FontWeight.bold)),

        SizedBox(width: 32),

        Text("NoLog:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.filterNoLog,
          builder: (context, noLog, child) {
            return Checkbox(
              value: noLog,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateConfig(noLog: it == true);
                    },
            );
          },
        ),
        SizedBox(width: 16),
        Text("NoFilter:"),
        SizedBox(width: 4),
        Selector<DnsProvider, bool>(
          selector: (context, dnsProvider) => dnsProvider.noContentFilter,
          builder: (context, noContentFilter, child) {
            return Checkbox(
              value: noContentFilter,
              onChanged: _isTestStarted
                  ? null
                  : (it) {
                      // dnsProvider.updateConfig(testUdp: it == true);
                      context.read<DnsProvider>().updateConfig(noFilter: it == true);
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
      dnsProvider.updateConfig(domain: _domainEditCtrl.text.trim());
    });

    _threadCountCtrl.addListener(() {
      dnsProvider.updateConfig(threadCount: _threadCountCtrl.text.toInt(3));
    });

    _timeoutEditCtrl.addListener(() {
      dnsProvider.updateConfig(timeout: _timeoutEditCtrl.text.toInt(3));
    });

    _checkCountCtrl.addListener(() {
      dnsProvider.updateConfig(testCount: _checkCountCtrl.text.toInt(3));
    });
  }
}
