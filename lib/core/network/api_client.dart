import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'api_exception.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Satu-satunya pintu ke MyQuran API V3.
class ApiClient {
  final Dio dio;

  ApiClient({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            ),
          );

  /// Mengembalikan isi field `data`. Semua kegagalan menjadi [ApiException].
  Future<T> getData<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final Object? body;

    try {
      final response = await dio.get<Object?>(
        path,
        queryParameters: queryParameters,
      );
      body = response.data;
    } on DioException catch (error) {
      final errorBody = error.response?.data;
      final message = errorBody is Map ? errorBody['message'] : null;
      throw ApiException(
        message?.toString() ?? 'Tidak dapat terhubung ke server MyQuran.',
      );
    }

    if (body is! Map) {
      throw const ApiException('Format respons API tidak valid.');
    }

    if (body['status'] != true) {
      throw ApiException(
        body['message']?.toString() ?? 'Permintaan ke API gagal.',
      );
    }

    final data = body['data'];
    if (data is! T) {
      throw const ApiException('Data dari API tidak sesuai format.');
    }

    return data;
  }
}
