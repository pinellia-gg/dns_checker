import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh', 'CN'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DNS Checker'**
  String get appTitle;

  /// No description provided for @startTesting.
  ///
  /// In en, this message translates to:
  /// **'Start test'**
  String get startTesting;

  /// No description provided for @stopTesting.
  ///
  /// In en, this message translates to:
  /// **'Stop test'**
  String get stopTesting;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Number of DNS resolvers shown in the table.
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String totalServers(int count);

  /// Latency statistics shown when hovering over a test result.
  ///
  /// In en, this message translates to:
  /// **'Minimum latency: {min} ms\nMaximum latency: {max} ms\nAverage latency: {average} ms\nPacket loss: {loss}%'**
  String latencyTooltip(Object min, Object max, Object average, int loss);

  /// No description provided for @testDomain.
  ///
  /// In en, this message translates to:
  /// **'Test domain:'**
  String get testDomain;

  /// No description provided for @perProtocolTimeout.
  ///
  /// In en, this message translates to:
  /// **'Per-protocol timeout:'**
  String get perProtocolTimeout;

  /// No description provided for @testThreadCount.
  ///
  /// In en, this message translates to:
  /// **'Test threads:'**
  String get testThreadCount;

  /// No description provided for @checkCount.
  ///
  /// In en, this message translates to:
  /// **'Test attempts:'**
  String get checkCount;

  /// No description provided for @testConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Test configuration:'**
  String get testConfiguration;

  /// No description provided for @testItems.
  ///
  /// In en, this message translates to:
  /// **'Test items:'**
  String get testItems;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filter;

  /// No description provided for @filter_colon.
  ///
  /// In en, this message translates to:
  /// **'Filters:'**
  String get filter_colon;

  /// No description provided for @noLogging.
  ///
  /// In en, this message translates to:
  /// **'No logging'**
  String get noLogging;

  /// No description provided for @noLogging_colon.
  ///
  /// In en, this message translates to:
  /// **'No logging:'**
  String get noLogging_colon;

  /// No description provided for @noContentFiltering.
  ///
  /// In en, this message translates to:
  /// **'No content filtering'**
  String get noContentFiltering;

  /// No description provided for @contentFiltering.
  ///
  /// In en, this message translates to:
  /// **'Content filtering:'**
  String get contentFiltering;

  /// No description provided for @dnsServerInformation.
  ///
  /// In en, this message translates to:
  /// **'DNS server information'**
  String get dnsServerInformation;

  /// No description provided for @ipAddress.
  ///
  /// In en, this message translates to:
  /// **'IP:'**
  String get ipAddress;

  /// No description provided for @hostname.
  ///
  /// In en, this message translates to:
  /// **'Hostname:'**
  String get hostname;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port:'**
  String get port;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ip_optimization.
  ///
  /// In en, this message translates to:
  /// **'IP Optimization'**
  String get ip_optimization;

  /// No description provided for @failed_to_load_dns_server_list.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch dns server list.'**
  String get failed_to_load_dns_server_list;

  /// No description provided for @server_list.
  ///
  /// In en, this message translates to:
  /// **'Server List'**
  String get server_list;

  /// No description provided for @dns_server_list.
  ///
  /// In en, this message translates to:
  /// **'DNS Server List'**
  String get dns_server_list;

  /// total count
  ///
  /// In en, this message translates to:
  /// **'total: {total_count}'**
  String total_num(Object total_count);

  /// No description provided for @operation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get operation;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @only_show_available.
  ///
  /// In en, this message translates to:
  /// **'only available'**
  String get only_show_available;

  /// description current testing progress
  ///
  /// In en, this message translates to:
  /// **'{cur}/{total} Testing...'**
  String testing_num_num(Object cur, Object total);

  /// No description provided for @network_type.
  ///
  /// In en, this message translates to:
  /// **'Network Type'**
  String get network_type;

  /// No description provided for @network_type_colon.
  ///
  /// In en, this message translates to:
  /// **'Network Type:'**
  String get network_type_colon;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @no_available_test_target_change_filter.
  ///
  /// In en, this message translates to:
  /// **'No available test target, please change the filter.'**
  String get no_available_test_target_change_filter;

  /// No description provided for @invalid_test_count.
  ///
  /// In en, this message translates to:
  /// **'Test Count must be greater than zero.'**
  String get invalid_test_count;

  /// No description provided for @updating_dns_server_list.
  ///
  /// In en, this message translates to:
  /// **'Updating dns server list...'**
  String get updating_dns_server_list;

  /// No description provided for @update_dns_server_list_success.
  ///
  /// In en, this message translates to:
  /// **'Update dns server list success'**
  String get update_dns_server_list_success;

  /// No description provided for @update_dns_server_list_failed.
  ///
  /// In en, this message translates to:
  /// **'Updating dns server list failed'**
  String get update_dns_server_list_failed;

  /// No description provided for @invalid_thread_count.
  ///
  /// In en, this message translates to:
  /// **'Thread count must be greater than zero.'**
  String get invalid_thread_count;

  /// No description provided for @timeout_must_be_greater_than_zero.
  ///
  /// In en, this message translates to:
  /// **'Timeout must be greater than zero.'**
  String get timeout_must_be_greater_than_zero;

  /// No description provided for @test_domain_must_not_be_empty.
  ///
  /// In en, this message translates to:
  /// **'test domain must not be empty.'**
  String get test_domain_must_not_be_empty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
