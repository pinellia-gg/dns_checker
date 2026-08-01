import 'package:dns_checker/common/ConfigConstants.dart';
import 'package:dns_checker/common/ConfigManager.dart';
import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsServer.dart';
import 'package:dns_checker/entity/SingleTestResult.dart';
import 'package:dns_checker/ext/DnsResolverExt.dart';
import 'package:dns_checker/native/dns_hickory_ffi.dart';
import 'package:dns_checker/repository/DnsDataReposifoty.dart';
import 'package:dns_checker/util/Logger.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';
import 'package:flutter/cupertino.dart';

import '../entity/DnsResolverTestResult.dart';

class DnsProvider extends ChangeNotifier {
  static const String tag = "DnsProvider";

  final _dnsRep = DnsDataRepository();

  bool isTesting = false;

  String _domain = "";

  String get domain => _domain;

  int _timeout = 3000;

  int get timeout => _timeout;

  int _threadCount = 3;

  int get threadCount => _threadCount;

  int _testCount = 3;

  int get testCount => _testCount;

  bool _testTcp = false;

  bool get testTcp => _testTcp;

  bool _testUdp = false;

  bool get testUdp => _testUdp;

  bool _testDoH = false;

  bool get testDoH => _testDoH;

  bool _filterNoLog = false;

  bool get filterNoLog => _filterNoLog;

  bool _noContentFilter = false;

  bool get noContentFilter => _noContentFilter;

  List<DnsResolverVo> dnsResolverVos = List.empty(growable: true);

  // List<DnsResolver> filteredResolvers = List.empty(growable: true);

  List<DnsResolverVo> filteredResolverVos = <DnsResolverVo>[];

  ///停止请求标志
  bool _requestStop = false;

  DnsProvider() {
    _loadSavedConfig();
  }

  void _loadSavedConfig() {
    _domain = ConfigManager().domain;
    _testCount = ConfigManager().testCount;
    _timeout = ConfigManager().singleProtocolTimeout;
    _threadCount = ConfigManager().threadCount;

    _testTcp = ConfigManager().testTcp;
    _testUdp = ConfigManager().testUdp;
    _testDoH = ConfigManager().testDoh;

    _filterNoLog = ConfigManager().filterNoLog;
    _noContentFilter = ConfigManager().noContentFilter;
  }

  Future<void> startTest() async {
    _checkTestItems();
    _notifyTestStarted();

    _clearOldData();

    _requestStop = false;

    final dataReady = await _checkAndDownloadDnsData();
    if (!dataReady) {
      Logger.eLog(tag, "data set not ready");
      _notifyTestFinished();
      return;
    }
    Logger.iLog(
      tag,
      "test started , total servers: ${filteredResolverVos.length}, thread:$_threadCount, timeout:$_timeout, " +
          "domain:$_domain, tcp:$_testTcp, udp:$_testUdp, doh:$_testDoH, noLog:$_filterNoLog, noFilter:$_noContentFilter",
    );
    // await _startTestItems();

    await _testByServer();

    _notifyTestFinished();
  }

  void _clearOldData() {
    for (final resolverVo in filteredResolverVos) {
      resolverVo.result = DnsResolverTestResult();
    }
  }

  ///根据协议挨个协议测试
  Future<void> _startTestItems() async {
    if (_testTcp) {
      await _testServersProtocol(DnsProtocol.tcp);
    }

    if (_testUdp) {
      await _testServersProtocol(DnsProtocol.udp);
    }

    if (_testDoH) {
      await _testServersProtocol(DnsProtocol.doh);
    }

    return;
  }

  ///根据服务器，依次测试
  Future<void> _testByServer() async {
    final testTasks = <_TestTask>[];

    for (final resolverVo in filteredResolverVos) {
      if (_testTcp) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.tcp));
          }
        }
      }

      if (_testUdp) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.udp));
          }
        }
      }

      if (_testDoH) {
        for (final dnsServer in resolverVo.resolver.dnsServers) {
          for (var attempt = 0; attempt < _testCount; attempt++) {
            testTasks.insert(testTasks.length, _TestTask(resolverVo, dnsServer, DnsProtocol.doh));
          }
        }
      }
    }

    /*      for (final dnsServer in resolverVo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _testCount; attempt++) {
          if (_testTcp) {
            testTasks.add(_TestTask(resolverVo, dnsServer, DnsProtocol.tcp));
          }

          if (_testUdp) {
            testTasks.add(_TestTask(resolverVo, dnsServer, DnsProtocol.udp));
          }

          if (_testDoH) {
            testTasks.add(_TestTask(resolverVo, dnsServer, DnsProtocol.doh));
          }
        }
      }
    }*/

    if (testTasks.isEmpty) return;

    var nextTaskIndex = 0;
    final workerCount = _threadCount.clamp(1, testTasks.length);

    Future<void> worker() async {
      while (!_requestStop && nextTaskIndex < testTasks.length) {
        // Dart 的事件循环会在 await 前同步执行这段代码，因此不会有两个 worker
        // 取到同一个任务。
        final task = testTasks[nextTaskIndex++];
        await _executeTestTask(task);
        notifyListeners();
      }
    }

    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  /// 支持TCP、UDP、DOH
  Future<void> _testServersProtocol(DnsProtocol protocol) async {
    final testTasks = <_TestTask>[];

    for (final resolverVo in filteredResolverVos) {
      for (final dnsServer in resolverVo.resolver.dnsServers) {
        for (var attempt = 0; attempt < _testCount; attempt++) {
          testTasks.add(_TestTask(resolverVo, dnsServer, protocol));
        }
      }
    }

    if (testTasks.isEmpty) return;

    var nextTaskIndex = 0;
    final workerCount = _threadCount.clamp(1, testTasks.length);

    Future<void> worker() async {
      while (!_requestStop && nextTaskIndex < testTasks.length) {
        // Dart 的事件循环会在 await 前同步执行这段代码，因此不会有两个 worker
        // 取到同一个任务。
        final task = testTasks[nextTaskIndex++];
        await _executeTestTask(task);
        notifyListeners();
      }
    }

    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  Future<void> _executeTestTask(_TestTask task) async {
    // var host = "";
    // if (task.dnsServer.hostname.isEmpty) {
    //   host = task.dnsServer.address;
    // } else {
    //   host = task.dnsServer.hostname;
    // }

    final result = await _dnsRep.testDns(
      task.protocol,
      task.dnsServer.serverIp,
      task.dnsServer.hostname,
      _domain,
      serverPort: task.dnsServer.serverPort,
      timeoutMs: _timeout,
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
      isSuccess = await _dnsRep.downloadFiles();

      if (isSuccess) {
        ConfigManager().save(ConfigConstants.KEY_LAST_DOWNLOAD_TIME, DateTime.now().millisecondsSinceEpoch);
      }
    }

    if (isSuccess) {
      String content = await _dnsRep.readPublicResolversString();

      _parseContent(content);
    }

    return isSuccess;
  }

  void _checkTestItems() {
    if (_testTcp && _testUdp && _testDoH == false) {
      _testTcp = _testUdp = _testDoH = true;
    }
    notifyListeners();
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

    notifyServerDataChanged(resolvers);
  }

  void notifyServerDataChanged(List<DnsResolver> resolvers) {
    dnsResolverVos.clear();
    dnsResolverVos.addAll(
      resolvers.map((it) {
        return it.toDnsResolverVo();
      }),
    );

    _updateFilterResult();
    notifyListeners();
  }

  void _updateFilterResult() {
    final list = <DnsResolverVo>{};
    for (final resolverVo in dnsResolverVos) {
      if (_filterNoLog == true &&
          resolverVo.resolver.dnsServers.any((it) {
            return it.noLog == false;
          })) {
        continue;
      }

      if (_noContentFilter == true &&
          resolverVo.resolver.dnsServers.any((it) {
            return it.noFilter == false;
          })) {
        continue;
      }

      list.add(resolverVo);
    }

    filteredResolverVos.clear();
    filteredResolverVos.addAll(list);
  }

  void _notifyTestStarted() {
    isTesting = true;
    notifyListeners();
  }

  void _notifyTestFinished() {
    isTesting = false;
    notifyListeners();
  }

  void updateFilter({bool? filterNoLog, bool? noContentFilter}) {
    _filterNoLog = filterNoLog ?? _filterNoLog;
    _noContentFilter = noContentFilter ?? _noContentFilter;

    _updateFilterResult();
    notifyListeners();
  }

  void updateTestItem({bool? testTcp, bool? testUdp, bool? testDoH}) {
    _testTcp = testTcp ?? _testTcp;
    _testUdp = testUdp ?? _testUdp;
    _testDoH = testDoH ?? _testDoH;

    notifyListeners();
  }

  void updateConfig({
    String? domain,
    int? timeout,
    int? threadCount,
    int? testCount,
    bool? testTcp,
    bool? testUdp,
    bool? testDoH,
    bool? noLog,
    bool? noFilter,
  }) {
    _domain = domain ?? _domain;
    _timeout = timeout ?? _timeout;
    _threadCount = threadCount ?? _threadCount;
    _testCount = testCount ?? _testCount;
    _testTcp = testTcp ?? _testTcp;
    _testUdp = testUdp ?? _testUdp;
    _testDoH = testDoH ?? _testDoH;
    _filterNoLog = noLog ?? _filterNoLog;
    _noContentFilter = noFilter ?? _noContentFilter;
    _updateFilterResult();
    notifyListeners();

    ConfigManager().updateConfig(
      domain: _domain,
      timeout: _timeout,
      threadCount: _threadCount,
      testCount: _testCount,
      testTcp: _testTcp,
      testUdp: _testUdp,
      testDoH: _testDoH,
      noLog: _filterNoLog,
      noFilter: _noContentFilter,
    );
  }

  void stopTest() {
    Logger.iLog(tag, "==STOP TEST==");
    _requestStop = true;
  }
}

class _TestTask {
  const _TestTask(this.resolverVo, this.dnsServer, this.protocol);

  final DnsProtocol protocol;
  final DnsResolverVo resolverVo;
  final DnsServer dnsServer;
}
