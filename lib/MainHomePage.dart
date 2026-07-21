import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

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

  var _useEncrypt = false;

  var _filterNoLog = false;

  var _useDnssec = false;

  var _isTestStarted = false;

  var _testCount = 3;
  var _testThreads = 3;

  var _useTcp = false;
  var _useUDP = false;
  var _useDoh = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: null, body: _buildBody());
  }

  Widget _buildBody() {
    Column c = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildConfigRow(),
        SizedBox(height: 1),
        _buildTestItemsRow(),
        SizedBox(height: 1),
        _buildFilterRow(),
      ],
    );

    return Container(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Card(child: c)],
      ),
    );
  }

  Widget _buildConfigRow() {
    var configRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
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

    Row domainRow = Row(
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
              // Adjust padding
              counterText: "",
            ),
          ),
        ),
      ],
    );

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
              children: [configRow, SizedBox(height: 16), domainRow],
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
          onChanged: (it) {
            setState(() {
              _useTcp = it == true;
            });
          },
        ),

        SizedBox(width: 12),

        Text("UDP:"),
        SizedBox(width: 4),
        Checkbox(
          value: _useUDP,
          onChanged: (it) {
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
          onChanged: (it) {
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

        Text("DoH:"),
        SizedBox(width: 4),
        Checkbox(
          value: _filterNoLog,
          onChanged: (it) {
            setState(() {
              _filterNoLog = it == true;
            });
          },
        ),
      ],
    );

    return Container(padding: EdgeInsets.all(8), child: filterRow);
  }
}
