import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'api_exception.dart';

/// Data Al-Qur'an.
final salimaApiProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: ApiConfig.salimaBaseUrl, successKey: 'success'),
);

/// Jadwal salat.
final myQuranApiProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: ApiConfig.myQuranBaseUrl, successKey: 'status'),
);

/// Klien untuk API berformat `{<successKey>: true, "data": ...}`.
class ApiClient {
  final Dio dio;

  /// Field bernilai true pada respons yang berhasil.
  final String successKey;

  ApiClient({required String baseUrl, required this.successKey, Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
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
        message?.toString() ?? 'Tidak dapat terhubung ke server.',
      );
    }

    if (body is! Map) {
      throw const ApiException('Format respons API tidak valid.');
    }

    if (body[successKey] != true) {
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
