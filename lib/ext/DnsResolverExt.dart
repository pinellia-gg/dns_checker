

import 'package:dns_checker/entity/DnsResolver.dart';
import 'package:dns_checker/vo/DnsResolverVo.dart';

extension DnsResolverExt on DnsResolver {

  DnsResolverVo toDnsResolverVo() {
    final vo = DnsResolverVo(this);

    return vo;
  }
}