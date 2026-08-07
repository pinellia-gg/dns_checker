import 'package:dns_checker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildLocalizedApp(Locale locale) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Text(AppLocalizations.of(context)!.startTesting),
      ),
    );
  }

  testWidgets('shows English translations for an English locale', (
    tester,
  ) async {
    await tester.pumpWidget(buildLocalizedApp(const Locale('en')));

    expect(find.text('Start test'), findsOneWidget);
  });

  testWidgets('shows Simplified Chinese translations for the China locale', (
    tester,
  ) async {
    await tester.pumpWidget(buildLocalizedApp(const Locale('zh', 'CN')));

    expect(find.text('开始测试'), findsOneWidget);
  });
}
