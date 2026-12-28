import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:salima/core/network/api_client.dart';
import 'package:salima/core/network/api_config.dart';

typedef Handler = ({int status, Object? body}) Function(Uri uri);

/// ApiClient tanpa jaringan. [handler] boleh melempar untuk meniru offline.
class FakeApi implements HttpClientAdapter {
  Handler handler;
  final List<Uri> requests = [];

  FakeApi(this.handler);

  ApiClient get client {
    final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
    dio.httpClientAdapter = this;
    return ApiClient(dio: dio);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    final result = handler(options.uri);
    return ResponseBody.fromString(
      jsonEncode(result.body),
      result.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

({int status, Object? body}) ok(Object? data) =>
    (status: 200, body: {'status': true, 'data': data});

Map<String, dynamic> scheduleData(
  String date, {
  String city = 'KOTA KEDIRI',
  String province = 'JAWA TIMUR',
  String? subuh = '03:53',
}) => {
  'kabko': city,
  'prov': province,
  'jadwal': {
    date: {
      'subuh': ?subuh,
      'dzuhur': '11:37',
      'ashar': '15:03',
      'maghrib': '17:54',
      'isya': '19:10',
    },
  },
};
