import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:dns_checker/common/ConfigConstants.dart';
import 'package:dns_checker/common/ConfigManager.dart';
import 'package:dns_checker/entity/DnsCheckOptions.dart';
import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsServer.dart';
import 'package:dns_checker/entity/SingleTestResult.dart';
import 'package:dns_checker/entity/SnackBarMessage.dart';
import 'package:dns_checker/ext/DnsResolverExt.dart';
import 'package:dns_checker/ext/ListExt.dart';
import 'package:dns_checker/native/dns_hickory_ffi.dart';
import 'package:dns_checker/repository/DnsDataRepository.dart';
import 'package:dns_checker/util/Logger.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';
import 'package:flutter/cupertino.dart';

import '../entity/DnsResolverTestResult.dart';
import '../l10n/app_localizations.dart' show lookupAppLocalizations;

class DnsProvider extends ChangeNotifier {
  static const String tag = "DnsProvider";

  final _dnsRep = DnsDataRepository();

  bool isTesting = false;

  DnsCheckOptions _dnsCheckOptions = DnsCheckOptions();

  DnsCheckOptions get dnsCheckOptions => _dnsCheckOptions;

  final List<DnsResolverVo> _dnsResolverVos = List.empty(growable: true);

  List<DnsResolverVo> filteredResolverVos = <DnsResolverVo>[];

  final _messageController = StreamController<SnackBarMessage>.broadcast();

  Stream<SnackBarMessage> get messageController => _messageController.stream;

  ///停止请求标志
  bool _requestStop = false;

  final l10n = lookupAppLocalizations(PlatformDispatcher.instance.locale);

  var _dataReady = false;

  var _onlyShowAvailable = false;

  bool get onlyShowAvailable => _onlyShowAvailable;

  var _totalTestSize = 0;

  int get totalTestSize => _totalTestSize;

  //for test progress
  final _testedVoSet = <DnsResolverVo>{};

  int get testVoSize => _testedVoSet.length;

  String _searchKey = "";

  var _tableVersion = 0;

  int get tableVersion => _tableVersion;

  bool? get allSelectState {
    if (filteredResolverVos.isEmpty) return false;

    if (filteredResolverVos.every((vo) => vo.isSelected)) {
      return true;
    }

    if (filteredResolverVos.any((vo) => vo.isSelected)) {
      return null;
    }

    return false;
  }

  Timer? _tableRefreshTimer;

  DnsProvider() {
    _loadSavedConfig();
    prepareData();
  }

  Future<void> prepareData() async {
    if (!await _dnsRep.isResolverFilesExist()) {
      //first run
      final copyRet = await _dnsRep.copyAssetsToLocal();

      if (copyRet) {
        await _loadResolversFromLocal();
        _dataReady = true;
        unawaited(_checkAndDownloadDnsData());
      } else {
        if (await _checkAndDownloadDnsData()) {
          await _loadResolversFromLocal();
          _dataReady = true;
        }
      }
    } else {
      await _loadResolversFromLocal();
      _dataReady = true;
      unawaited(_checkAndDownloadDnsData());
    }
  }

  void _loadSavedConfig() {
    _dnsCheckOptions = ConfigManager().getDnsCheckOptions();
  }

  bool _validateTestOptions() {
    if (_dnsCheckOptions.domain.isEmpty) {
      _sendSnackBarMsg(l10n.test_domain_must_not_be_empty, level: SnackBarMsgLevel.WARNING);
      return false;
    }

    if (_dnsCheckOptions.timeoutMs <= 0) {
      _sendSnackBarMsg(l10n.timeout_must_be_greater_than_zero, level: SnackBarMsgLevel.WARNING);
      return false;
    }

    if (_dnsCheckOptions.threadCount <= 0) {
      _sendSnackBarMsg(l10n.invalid_thread_count, level: SnackBarMsgLevel.WARNING);
      return false;
    }

    if (_dnsCheckOptions.testCount <= 0) {
      _sendSnackBarMsg(l10n.invalid_test_count, level: SnackBarMsgLevel.WARNING);
      return false;
    }

    return true;
  }

  Future<void> startTest() async {
    if (!_validateTestOptions()) {
      return;
    }

    _checkTestItems();
    _notifyTestStarted();

    _requestStop = false;

    if (!_dataReady) {
      Logger.eLog(tag, "data set not ready");
      _sendSnackBarMsg(l10n.failed_to_load_dns_server_list);
      _notifyTestFinished();
      return;
    }
    Logger.iLog(
      tag,
      " ==TEST START== , "
      "total servers: ${filteredResolverVos.length}, "
      "thread:${_dnsCheckOptions.threadCount},"
      "timeout:${_dnsCheckOptions.timeoutMs}, "
      "domain:${_dnsCheckOptions.domain},"
      "tcp:${_dnsCheckOptions.testTcp}, "
      "udp:${_dnsCheckOptions.testUdp},"
      " doh:${dnsCheckOptions.testDoH}, "
      "noLog:${_dnsCheckOptions.filterNoLog}, "
      "noFilter:${dnsCheckOptions.noContentFilter}",
    );
    // await _startTestItems();

    await _testByServer();

    _notifyTestFinished();
  }

  Future<void> startSingleTest(DnsResolverVo vo) async {
    if (!_validateTestOptions()) {
      return;
    }

    _checkTestItems();
    _notifyTestStarted();

    _clearRecordForVo(vo);
    _notifyDataTableChanged();

    _requestStop = false;

    Logger.iLog(
      tag,
      " ==TEST SINGLE START== , "
      "server name: ${vo.resolver.name}, "
      "thread:${_dnsCheckOptions.threadCount},"
      "timeout:${_dnsCheckOptions.timeoutMs}, "
      "domain:${_dnsCheckOptions.domain},"
      "tcp:${_dnsCheckOptions.testTcp}, "
      "udp:${_dnsCheckOptions.testUdp},"
      " doh:${dnsCheckOptions.testDoH}, "
      "noLog:${_dnsCheckOptions.filterNoLog}, "
      "noFilter:${dnsCheckOptions.noContentFilter}",
    );
    // await _startTestItems();

    await _testSingleServer(vo);

    _notifyTestFinished();
  }

  void _clearRecordForVo(DnsResolverVo vo) {
    vo.result = DnsResolverTestResult();
  }

  void _clearSelectFilteredServerHistoryResult() {
    for (final resolverVo in filteredResolverVos) {
      if (!resolverVo.isSelected) continue;

      resolverVo.result = DnsResolverTestResult();
    }
  }

  ///根据服务器，依次测试
  Future<void> _testByServer() async {
    final testTasks = <_TestTask>[];
    var testServerSize = 0;

    if (!_haveAnySelectInFilteredList()) _selectAllFilteredList();

    _clearSelectFilteredServerHistoryResult();
    _notifyDataTableChanged();

    for (final resolverVo in filteredResolverVos) {
      if (!resolverVo.isSelected) continue;

      if (_dnsCheckOptions.testTcp) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.tcp));
          }
        }
      }

      if (_dnsCheckOptions.testUdp) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.udp));
          }
        }
      }

      if (_dnsCheckOptions.testDoH) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.doh));
          }
        }
      }

      testServerSize++;
    }

    if (testTasks.isEmpty) {
      _sendSnackBarMsg(l10n.no_available_test_target_change_filter, level: SnackBarMsgLevel.WARNING);
      return;
    }

    _totalTestSize = testServerSize;
    _testedVoSet.clear();

    var nextTaskIndex = 0;
    final workerCount = _dnsCheckOptions.threadCount.clamp(1, testTasks.length);

    Future<void> worker() async {
      while (!_requestStop && nextTaskIndex < testTasks.length) {
        // Dart 的事件循环会在 await 前同步执行这段代码，因此不会有两个 worker
        // 取到同一个任务。
        final task = testTasks[nextTaskIndex++];
        await _executeTestTask(task);
        _onTestResultChanged();
      }
    }

    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  Future<void> _testSingleServer(DnsResolverVo vo) async {
    final testTasks = <_TestTask>[];

    if (_dnsCheckOptions.testTcp) {
      for (final dnsServer in vo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
          testTasks.insert(testTasks.length, _TestTask(vo, dnsServer, DnsProtocol.tcp));
        }
      }
    }

    if (_dnsCheckOptions.testUdp) {
      for (final dnsServer in vo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
          testTasks.insert(testTasks.length, _TestTask(vo, dnsServer, DnsProtocol.udp));
        }
      }
    }

    if (_dnsCheckOptions.testDoH) {
      for (final dnsServer in vo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
          testTasks.insert(testTasks.length, _TestTask(vo, dnsServer, DnsProtocol.doh));
        }
      }
    }

    if (testTasks.isEmpty) return;

    _totalTestSize = 1;
    _testedVoSet.clear();

    var nextTaskIndex = 0;
    final workerCount = _dnsCheckOptions.threadCount.clamp(1, testTasks.length);

    Future<void> worker() async {
      while (!_requestStop && nextTaskIndex < testTasks.length) {
        // Dart 的事件循环会在 await 前同步执行这段代码，因此不会有两个 worker
        // 取到同一个任务。
        final task = testTasks[nextTaskIndex++];
        await _executeTestTask(task);
        _onTestResultChanged();
      }
    }

    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  /// 支持TCP、UDP、DOH
  Future<void> _testServersProtocol(DnsProtocol protocol) async {
    final testTasks = <_TestTask>[];

    for (final resolverVo in filteredResolverVos) {
      for (final dnsServer in resolverVo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _dnsCheckOptions.testCount; attempt++) {
          testTasks.add(_TestTask(resolverVo, dnsServer, protocol));
        }
      }
    }

    if (testTasks.isEmpty) return;

    var nextTaskIndex = 0;
    final workerCount = _dnsCheckOptions.threadCount.clamp(1, testTasks.length);

    Future<void> worker() async {
      while (!_requestStop && nextTaskIndex < testTasks.length) {
        // Dart 的事件循环会在 await 前同步执行这段代码，因此不会有两个 worker
        // 取到同一个任务。
        final task = testTasks[nextTaskIndex++];
        await _executeTestTask(task);
        _onTestResultChanged();
      }
    }

    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  Future<void> _executeTestTask(_TestTask task) async {
    _testedVoSet.add(task.resolverVo);

    final result = await _dnsRep.testDns(
      task.protocol,
      task.dnsServer.serverIp,
      task.dnsServer.hostname,
      _dnsCheckOptions.domain,
      serverPort: task.dnsServer.serverPort,
      timeoutMs: _dnsCheckOptions.timeoutMs,
      dnssec: false,
    );

    // 已经发出的请求无法被 Future 取消；停止后忽略它们返回的结果。
    if (_requestStop) return;

    final List<int> list;
    if (task.protocol == DnsProtocol.tcp) {
      list = task.resolverVo.result.tcpTestResult.list;
    } else if (task.protocol == DnsProtocol.udp) {
      list = task.resolverVo.result.udpTestResult.list;
    } else {
      list = task.resolverVo.result.dohTestResult.list;
    }

    if (result == null) {
      list.add(SingleTestResult.VALUE_TIMEOUT);
    } else {
      list.add(result.latencyMs);
    }

    Logger.dLog(
      tag,
      "${task.resolverVo.resolver.name} host:${task.dnsServer.hostname} "
      "ip:${task.dnsServer.address} ${task.protocol} latency:${result?.latencyMs}",
    );
  }

  Future<bool> _checkAndDownloadDnsData() async {
    final lastDownTime = ConfigManager().readInt(ConfigConstants.KEY_LAST_DOWNLOAD_TIME, defaultValue: 0);
    final timeDiff = DateTime.now().millisecondsSinceEpoch - lastDownTime;
    var isSuccess = true;

    if (timeDiff > Duration(days: 1).inMilliseconds) {
      _sendSnackBarMsg(l10n.updating_dns_server_list);
      isSuccess = await _dnsRep.downloadFilesFromMultiSource();

      if (isSuccess) {
        ConfigManager().save(ConfigConstants.KEY_LAST_DOWNLOAD_TIME, DateTime.now().millisecondsSinceEpoch);
        _sendSnackBarMsg(l10n.update_dns_server_list_success, level: SnackBarMsgLevel.SUCCESS);
      } else {
        _sendSnackBarMsg(l10n.update_dns_server_list_failed, level: SnackBarMsgLevel.ERROR);
      }
    }

    return isSuccess;
  }

  Future<void> _loadResolversFromLocal() async {
    String content = await _dnsRep.readPublicResolversString();

    _parseContent(content);
  }

  void _checkTestItems() {
    if (_dnsCheckOptions.testTcp == false && _dnsCheckOptions.testUdp == false && _dnsCheckOptions.testDoH == false) {
      _dnsCheckOptions.testTcp = _dnsCheckOptions.testUdp = _dnsCheckOptions.testDoH = true;
    }
  }

  void _parseContent(String content) {
    List<String> lines = content.split("\n");
    List<DnsResolver> resolvers = List.empty(growable: true);

    // DnsServer? server;
    DnsResolver? dnsResolver;

    for (var line in lines) {
      if (line.isEmpty) continue;

      if (line.startsWith("##")) {
        //new resolver
        if (dnsResolver != null) {
          resolvers.add(dnsResolver);
          dnsResolver = null;
        }

        final serverName = line.replaceAll(RegExp("##"), "").trim();
        dnsResolver = DnsResolver(serverName);
      } else if (line.startsWith(RegExp("sdns"))) {
        dnsResolver?.sdns.add(line.trim());
        final server = DnsServer().parseFromStamp(line.trim());
        dnsResolver?.dnsServers.add(server);
      } else {
        dnsResolver?.description += line.trim();
      }
    }

    if (dnsResolver != null) {
      resolvers.add(dnsResolver);
    }

    notifyServerDataChanged(resolvers);
  }

  void notifyServerDataChanged(List<DnsResolver> resolvers) {
    _dnsResolverVos.clear();
    _dnsResolverVos.addAll(
      resolvers.map((it) {
        return it.toDnsResolverVo();
      }),
    );

    _updateFilterResult();
    _notifyDataTableChanged();
  }

  void _updateFilterResult() {
    final list = <DnsResolverVo>{};
    for (final resolverVo in _dnsResolverVos) {
      if (!_isServerSatisfyFilter(resolverVo)) continue;

      if (_onlyShowAvailable) {
        if (!_isServerAvailable(resolverVo)) continue;
      }

      if (_searchKey.isNotEmpty && !resolverVo.resolver.name.contains(_searchKey)) continue;

      list.add(resolverVo);
    }

    filteredResolverVos = List.unmodifiable(list);
    filteredResolverVos.forIndex((index, vo) {
      vo.index = index + 1;
    });
  }

  bool _isServerAvailable(DnsResolverVo vo) {
    final tcpAva = vo.result.tcpTestResult.count > 0 && vo.result.tcpTestResult.lostRate() < 1.0;
    final udpAva = vo.result.udpTestResult.count > 0 && vo.result.udpTestResult.lostRate() < 1.0;
    final dohAva = vo.result.dohTestResult.count > 0 && vo.result.dohTestResult.lostRate() < 1.0;

    final ava;
    if (!tcpAva && !udpAva && !dohAva) {
      ava = false;
    } else {
      ava = true;
    }

    return ava;
  }

  bool _isServerSatisfyFilter(DnsResolverVo vo) {
    var match = true;

    if (_dnsCheckOptions.filterNoLog && vo.resolver.dnsServers.any((d) => d.noLog == false)) {
      match = false;
      return match;
    }

    if (_dnsCheckOptions.noContentFilter && vo.resolver.dnsServers.any((d) => d.noFilter == false)) {
      match = false;
      return match;
    }

    if (!_dnsCheckOptions.supportIPv4 && vo.resolver.dnsServers.any((d) => d.isIpv4 == true)) {
      match = false;
      return match;
    }

    if (!_dnsCheckOptions.supportIPv6 && vo.resolver.dnsServers.any((d) => d.isIpv4 == false)) {
      match = false;

      return match;
    }

    return match;
  }

  void updateSelected(DnsResolverVo vo, bool selected) {
    if (vo.isSelected == selected) return;

    vo.isSelected = selected;

    _notifyDataTableChanged();
  }

  /// update all visible server item select status
  void updateAllSelected(bool selected) {
    for (DnsResolverVo vo in filteredResolverVos) {
      vo.isSelected = selected;
    }

    _notifyDataTableChanged();
  }

  void _notifyTestStarted() {
    isTesting = true;
    notifyListeners();
  }

  void _notifyTestFinished() {
    isTesting = false;
    _tableRefreshTimer?.cancel();
    _tableRefreshTimer = null;

    if (_onlyShowAvailable) {
      _updateFilterResult();
    }

    _notifyDataTableChanged();
  }

  void updateTestOptions(DnsCheckOptions options) {
    final filterChanged =
        (_dnsCheckOptions.filterNoLog != options.filterNoLog) ||
        (_dnsCheckOptions.noContentFilter != options.noContentFilter) ||
        (_dnsCheckOptions.supportIPv4 != options.supportIPv4) ||
        (_dnsCheckOptions.supportIPv6 != options.supportIPv6);

    _dnsCheckOptions = options;

    ConfigManager().updateDnsCheckOptions(_dnsCheckOptions);

    if (filterChanged) {
      _resetSelect();
      _updateFilterResult();
      _notifyDataTableChanged();
    } else {
      notifyListeners();
    }
  }

  void _resetSelect() {
    for (DnsResolverVo vo in _dnsResolverVos) {
      vo.isSelected = false;
    }
  }

  bool _haveAnySelectInFilteredList() {
    return filteredResolverVos.any((vo) => vo.isSelected);
  }

  void _selectAllFilteredList() {
    for (final vo in filteredResolverVos) {
      vo.isSelected = true;
    }
  }

  void changeOnlyShowAvailable(bool newValue) {
    if (newValue == _onlyShowAvailable) return;
    _onlyShowAvailable = newValue;

    _updateFilterResult();
    _notifyDataTableChanged();
  }

  void stopTest() {
    Logger.iLog(tag, "==STOP TEST==");
    _requestStop = true;
  }

  void _sendSnackBarMsg(String content, {SnackBarMsgLevel level = SnackBarMsgLevel.TIP}) {
    _messageController.add(SnackBarMessage(content, level: level));
  }

  void updateSearchKey(String newKey) {
    if (_searchKey == newKey) return;

    _searchKey = newKey;

    _updateFilterResult();
    _notifyDataTableChanged();
  }

  void _onTestResultChanged() {
    _scheduleTableRefresh();
  }

  void _notifyDataTableChanged() {
    _tableVersion++;
    notifyListeners();
  }

  void _scheduleTableRefresh() {
    if (_tableRefreshTimer?.isActive ?? false) return;

    _tableRefreshTimer = Timer(const Duration(milliseconds: 200), () {
      if (_onlyShowAvailable) {
        _updateFilterResult();
      }

      _notifyDataTableChanged();
    });
  }

  @override
  void dispose() {
    _messageController.close();
    _tableRefreshTimer?.cancel();
    super.dispose();
  }
}

class _TestTask {
  const _TestTask(this.resolverVo, this.dnsServer, this.protocol);

  final DnsProtocol protocol;
  final DnsResolverVo resolverVo;
  final DnsServer dnsServer;
}
