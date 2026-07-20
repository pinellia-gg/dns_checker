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
  var _testCount = 3;
  var _testThreads = 3;

  TextEditingController _threadCountCtrl = TextEditingController();
  TextEditingController _checkCountCtrl = TextEditingController();

  var _useEncrypt = false;

  var _filterNoLog = false;

  var _useDnssec = false;

  var _isTestStarted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: null, body: _buildBody());
  }

  Widget _buildBody() {
    Column c = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_buildConfigRow(), SizedBox(height: 1), _buildFilterRow()],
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
        Text("检查配置", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(width: 16),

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

    return Container(
      padding: EdgeInsets.all(4),
      // color: Colors.blue,
      child: configRow,
    );
  }

  Widget _buildFilterRow() {
    var filterRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("过滤选项：", style: TextStyle(fontWeight: FontWeight.bold)),
        Text("DNSCrypt/DNSCrypt relay/DOH:"),
        SizedBox(width: 12),
        Checkbox(
          value: _useEncrypt,
          onChanged: (it) {
            setState(() {
              _useEncrypt = it == true;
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
}
