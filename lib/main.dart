import 'package:dns_checker/MainApp.dart';
import 'package:dns_checker/provider/DnsProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: ((context) => DnsProvider()))],
      child: MainApp(),
    ),
  );
}
