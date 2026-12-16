import 'package:dns_checker/page/HostCheckPage.dart';
// import 'package:dns_checker/page/ResolveOptimizePage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MainNavigationView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _MainNavigationState();
  }
}

class _MainNavigationState extends State<MainNavigationView> {
  int _selectedIndex = 0;

  var _pages = [HostCheckPage(),
    // ResolveOptimizePage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,

      body: SafeArea(
        child: Row(
          children: <Widget>[
            NavigationRail(
              destinations: const <NavigationRailDestination>[
                NavigationRailDestination(
                  icon: const Image(image: AssetImage("assets/icons/dns-checker-icon.png" ), width: 24,height: 24,),
                  label: Text("HOST检测"),
                ),
                // NavigationRailDestination(
                //   icon: const Image(image: AssetImage("assets/icons/dns-checker-icon.png"), width: 12,height: 12),
                //   label: Text("解析优选"),
                // ),
              ],
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
            ),

            VerticalDivider(width: 1, thickness: 1),
            Expanded(child: _pages[_selectedIndex]),
          ],
        ),
      ),
    );
  }
}
