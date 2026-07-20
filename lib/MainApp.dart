import 'package:dns_checker/MainHomePage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      key: super.key,
      title: "DNS Checker",
      theme: ThemeData(
          fontFamily: "Microsoft YaHei UI"
      ),
      home: MainHomePage(),
    );
  }
}
