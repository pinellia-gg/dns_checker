// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DNS Checker';

  @override
  String get startTesting => 'Start test';

  @override
  String get stopTesting => 'Stop test';

  @override
  String get name => 'Name';

  @override
  String totalServers(int count) {
    return 'Total: $count';
  }

  @override
  String latencyTooltip(Object min, Object max, Object average, int loss) {
    return 'Minimum latency: $min ms\nMaximum latency: $max ms\nAverage latency: $average ms\nPacket loss: $loss%';
  }

  @override
  String get testDomain => 'Test domain:';

  @override
  String get perProtocolTimeout => 'Per-protocol timeout:';

  @override
  String get testThreadCount => 'Test threads:';

  @override
  String get checkCount => 'Test attempts:';

  @override
  String get testConfiguration => 'Test configuration:';

  @override
  String get testItems => 'Test items:';

  @override
  String get filter => 'Filters';

  @override
  String get filter_colon => 'Filters:';

  @override
  String get noLogging => 'No logging';

  @override
  String get noLogging_colon => 'No logging:';

  @override
  String get noContentFiltering => 'No content filtering';

  @override
  String get contentFiltering => 'Content filtering:';

  @override
  String get dnsServerInformation => 'DNS server information';

  @override
  String get ipAddress => 'IP:';

  @override
  String get hostname => 'Hostname:';

  @override
  String get port => 'Port:';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get enabled => 'Enabled';

  @override
  String get none => 'None';

  @override
  String get close => 'Close';

  @override
  String get ip_optimization => 'IP Optimization';

  @override
  String get failed_to_load_dns_server_list =>
      'Failed to fetch dns server list.';

  @override
  String get server_list => 'Server List';

  @override
  String get dns_server_list => 'DNS Server List';

  @override
  String total_num(Object total_count) {
    return 'total: $total_count';
  }

  @override
  String get operation => 'Operation';

  @override
  String get test => 'Test';

  @override
  String get only_show_available => 'only available';

  @override
  String testing_num_num(Object cur, Object total) {
    return '$cur/$total Testing...';
  }

  @override
  String get network_type => 'Network Type';

  @override
  String get network_type_colon => 'Network Type:';

  @override
  String get search => 'Search';

  @override
  String get no_available_test_target_change_filter =>
      'No available test target, please change the filter.';

  @override
  String get invalid_test_count => 'Test Count must be greater than zero.';

  @override
  String get updating_dns_server_list => 'Updating dns server list...';

  @override
  String get update_dns_server_list_success => 'Update dns server list success';

  @override
  String get update_dns_server_list_failed => 'Updating dns server list failed';

  @override
  String get invalid_thread_count => 'Thread count must be greater than zero.';

  @override
  String get timeout_must_be_greater_than_zero =>
      'Timeout must be greater than zero.';

  @override
  String get test_domain_must_not_be_empty => 'test domain must not be empty.';
}
