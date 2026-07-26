import 'package:dio/dio.dart';

extension ResponseExt on Response {
  bool isCodeSuccess() {
    final code = statusCode;
    return code != null && code >= 200 && code <= 299;
  }

  bool isCodeError() {
    final code = statusCode;
    return code != null && code >= 400 && code <= 499;
  }

  bool isCodeServerError() {
    final code = statusCode;
    return code != null && code >= 500 && code <= 599;
  }

}
