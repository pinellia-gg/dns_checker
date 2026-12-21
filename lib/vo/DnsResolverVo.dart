
import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsResolverTestResult.dart';

class DnsResolverVo {

  int index = 0;

  bool isSelected = false;

  DnsResolver resolver;

  DnsResolverTestResult result = DnsResolverTestResult();

  DnsResolverVo(this.resolver) {

  }
}
