import 'package:dns_checker/MainNavigationView.dart';
import 'package:dns_checker/page/HostCheckPage.dart';
import 'package:dns_checker/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MainApp extends StatelessWidget {
  /// Overrides the system language only in debug builds.
  ///
  /// Example: `flutter run -d windows --dart-define=APP_LOCALE=zh_CN`
  static const _debugLocaleName = String.fromEnvironment('APP_LOCALE');

  const MainApp({super.key});

  Locale? get _debugLocaleOverride {
    if (!kDebugMode) return null;

    return switch (_debugLocaleName) {
      'en' => const Locale('en'),
      'zh' => const Locale('zh'),
      'zh_CN' => const Locale('zh', 'CN'),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: super.key,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _debugLocaleOverride,
      theme: ThemeData(fontFamily: "Microsoft YaHei UI"),
      home: MainNavigationView(),
    );
  }
}
