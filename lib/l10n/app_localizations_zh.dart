// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'DNS 检测器';

  @override
  String get startTesting => '开始测试';

  @override
  String get stopTesting => '停止测试';

  @override
  String get name => '名称';

  @override
  String totalServers(int count) {
    return '总数量：$count';
  }

  @override
  String latencyTooltip(Object min, Object max, Object average, int loss) {
    return '最小延迟：$min ms\n最大延迟：$max ms\n平均延迟：$average ms\n丢包率：$loss%';
  }

  @override
  String get testDomain => '检测域名：';

  @override
  String get perProtocolTimeout => '单协议超时：';

  @override
  String get testThreadCount => '测试线程数：';

  @override
  String get checkCount => '检查次数：';

  @override
  String get testConfiguration => '检测配置：';

  @override
  String get testItems => '测试项：';

  @override
  String get filter => '过滤';

  @override
  String get filter_colon => '过滤:';

  @override
  String get noLogging => '无日志';

  @override
  String get noLogging_colon => '无日志:';

  @override
  String get noContentFiltering => '无内容过滤';

  @override
  String get contentFiltering => '内容过滤：';

  @override
  String get dnsServerInformation => 'DNS 服务器信息';

  @override
  String get ipAddress => 'IP：';

  @override
  String get hostname => '主机名：';

  @override
  String get port => '端口号：';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get enabled => '有';

  @override
  String get none => '无';

  @override
  String get close => '关闭';

  @override
  String get ip_optimization => 'IP 优选';

  @override
  String get failed_to_load_dns_server_list => '获取DNS服务器列表失败';

  @override
  String get server_list => '服务器列表';

  @override
  String get dns_server_list => 'DNS 服务器列表';

  @override
  String total_num(Object total_count) {
    return '共计: $total_count';
  }

  @override
  String get operation => '操作';

  @override
  String get test => '测试';

  @override
  String get only_show_available => '仅可用';

  @override
  String testing_num_num(Object cur, Object total) {
    return '$cur/$total 正在测试...';
  }

  @override
  String get network_type => '网络类型';

  @override
  String get network_type_colon => '网络类型:';

  @override
  String get search => '搜索';

  @override
  String get no_available_test_target_change_filter => '无可用服务器，请修改过滤选项。';

  @override
  String get invalid_test_count => '测试次数必须大于0.';

  @override
  String get updating_dns_server_list => '正在更新DNS服务器列表...';

  @override
  String get update_dns_server_list_success => '更新DNS服务器列表成功';

  @override
  String get update_dns_server_list_failed => '更新DNS服务器列表失败';

  @override
  String get invalid_thread_count => '测试线程数必须大于0.';

  @override
  String get timeout_must_be_greater_than_zero => '超时时间必须大于0.';

  @override
  String get test_domain_must_not_be_empty => '测试域名不能为空.';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get appTitle => 'DNS 检测器';

  @override
  String get startTesting => '开始测试';

  @override
  String get stopTesting => '停止测试';

  @override
  String get name => '名称';

  @override
  String totalServers(int count) {
    return '总数量：$count';
  }

  @override
  String latencyTooltip(Object min, Object max, Object average, int loss) {
    return '最小延迟：$min ms\n最大延迟：$max ms\n平均延迟：$average ms\n丢包率：$loss%';
  }

  @override
  String get testDomain => '检测域名：';

  @override
  String get perProtocolTimeout => '单协议超时：';

  @override
  String get testThreadCount => '测试线程数：';

  @override
  String get checkCount => '检查次数：';

  @override
  String get testConfiguration => '检测配置：';

  @override
  String get testItems => '测试项：';

  @override
  String get filter => '过滤';

  @override
  String get noLogging => '无日志';

  @override
  String get noLogging_colon => '无日志:';

  @override
  String get noContentFiltering => '无内容过滤';

  @override
  String get contentFiltering => '内容过滤：';

  @override
  String get dnsServerInformation => 'DNS 服务器信息';

  @override
  String get ipAddress => 'IP：';

  @override
  String get hostname => '主机名：';

  @override
  String get port => '端口号：';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get enabled => '有';

  @override
  String get none => '无';

  @override
  String get close => '关闭';

  @override
  String get failed_to_load_dns_server_list => '获取DNS服务器列表失败';

  @override
  String get server_list => '服务器列表';

  @override
  String get dns_server_list => 'DNS 服务器列表';

  @override
  String total_num(Object total_count) {
    return '共计: $total_count';
  }

  @override
  String get operation => '操作';

  @override
  String get test => '测试';

  @override
  String get only_show_available => '仅可用';

  @override
  String testing_num_num(Object cur, Object total) {
    return '$cur/$total 正在测试...';
  }

  @override
  String get network_type => '网络类型';

  @override
  String get network_type_colon => '网络类型:';

  @override
  String get search => '搜索';

  @override
  String get no_available_test_target_change_filter => '无可用服务器，请修改过滤选项。';

  @override
  String get invalid_test_count => '测试次数必须大于0.';

  @override
  String get updating_dns_server_list => '正在更新DNS服务器列表...';

  @override
  String get update_dns_server_list_success => '更新DNS服务器列表成功';

  @override
  String get update_dns_server_list_failed => '更新DNS服务器列表失败';

  @override
  String get invalid_thread_count => '测试线程数必须大于0.';

  @override
  String get timeout_must_be_greater_than_zero => '超时时间必须大于0.';

  @override
  String get test_domain_must_not_be_empty => '测试域名不能为空.';
}
