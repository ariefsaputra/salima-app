import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:salima/core/network/api_client.dart';

typedef Handler = ({int status, Object? body}) Function(Uri uri);

/// ApiClient tanpa jaringan. [handler] boleh melempar untuk meniru offline.
class FakeApi implements HttpClientAdapter {
  Handler handler;
  final List<Uri> requests = [];

  FakeApi(this.handler);

  ApiClient get salima => _client('https://salima.test/api/v1', 'success');
  ApiClient get myQuran => _client('https://myquran.test/v3', 'status');

  ApiClient _client(String baseUrl, String successKey) {
    final dio = Dio(BaseOptions(baseUrl: baseUrl));
    dio.httpClientAdapter = this;
    return ApiClient(baseUrl: baseUrl, successKey: successKey, dio: dio);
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

({int status, Object? body}) myQuranOk(Object? data) =>
    (status: 200, body: {'status': true, 'data': data});

({int status, Object? body}) salimaOk(Object? data) =>
    (status: 200, body: {'success': true, 'data': data});

Map<String, dynamic> verseData(int number, {String? translation}) => {
  'verse_number': number,
  // Sengaja tidak berurutan.
  'words': [
    {'position': 2, 'char_type_name': 'end', 'text_qpc_hafs': '١'},
    {'position': 1, 'char_type_name': 'word', 'text_qpc_hafs': 'الٓمٓ'},
  ],
  'translations': [
    {'resource_id': 33, 'text': translation ?? 'Arti ayat $number'},
  ],
};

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
