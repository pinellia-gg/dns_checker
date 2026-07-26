import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/provider/DnsProvider.dart';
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
  TextEditingController _threadCountCtrl = TextEditingController();

  //检查次数
  TextEditingController _checkCountCtrl = TextEditingController();

  //域名
  TextEditingController _domainEditCtrl = TextEditingController();

  //超时时间
  TextEditingController _timeoutEditCtrl = TextEditingController();

  var _filterNoLog = false;

  var _isTestStarted = false;

  var _noContentFilter = false;

  var _useTcp = true;
  var _useUDP = true;
  var _useDoh = true;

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

  Widget _buildDnsTable() {
    final dnsProvider = context.watch<DnsProvider>();
    final dnsResolvers = dnsProvider.filteredResolvers;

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
          width: 100,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("TCP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        Container(
          width: 100,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("UDP", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Container(
          width: 100,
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
      itemCount: dnsResolvers.length,
      itemBuilder: (context, index) {
        final resolver = dnsResolvers[index];
        return _buildServerItem(index, resolver);
      },
    );

    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("总数量：${dnsResolvers.length}"),
          SizedBox(height: 12),
          titleRow,
          Expanded(child: listView),
        ],
      ),
    );
  }

  Widget _buildServerItem(int index, DnsResolver resolver) {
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
          child: Text(resolver.name),
        ),
        Container(
          width: 100,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("---"),
        ),
        Container(
          width: 100,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("---"),
        ),
        Container(
          width: 100,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(0),
          ),
          child: Text("---"),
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
    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("测试项：", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(width: 38),

        Text("TCP:"),
        SizedBox(width: 4),
        Checkbox(
          value: _useTcp,
          onChanged: !_isTestStarted
              ? (it) {
                  setState(() {
                    _useTcp = it == true;
                  });
                }
              : null,
        ),

        SizedBox(width: 12),

        Text("UDP:"),
        SizedBox(width: 4),
        Checkbox(
          value: _useUDP,
          onChanged: _isTestStarted
              ? null
              : (it) {
                  setState(() {
                    _useUDP = it == true;
                  });
                },
        ),

        SizedBox(width: 12),

        Text("DoH:"),
        SizedBox(width: 4),
        Checkbox(
          value: _useDoh,
          onChanged: _isTestStarted
              ? null
              : (it) {
                  setState(() {
                    _useDoh = it == true;
                  });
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
        Checkbox(
          value: _filterNoLog,
          onChanged: _isTestStarted
              ? null
              : (it) {
                  setState(() {
                    _filterNoLog = it == true;
                    context.read<DnsProvider>().updateFilter(filterNoLog: it == true);
                  });
                },
        ),
        SizedBox(width: 16),
        Text("NoFilter:"),
        SizedBox(width: 4),
        Checkbox(
          value: _noContentFilter,
          onChanged: _isTestStarted
              ? null
              : (it) {
                  setState(() {
                    _noContentFilter = it == true;
                    context.read<DnsProvider>().updateFilter(noContentFilter: it == true);
                  });
                },
        ),
      ],
    );

    return Container(padding: EdgeInsets.all(4), child: filterRow);
  }

  int _checkItemsCount() {
    var count = 0;
    if (_useTcp) count++;
    if (_useUDP) count++;
    if (_useDoh) count++;

    return count;
  }
}
