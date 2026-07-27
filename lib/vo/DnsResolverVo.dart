
import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/entity/DnsResolverTestResult.dart';

class DnsResolverVo {
  DnsResolver resolver;

  DnsResolverTestResult result = DnsResolverTestResult();

  DnsResolverVo(this.resolver) {

  }
}
