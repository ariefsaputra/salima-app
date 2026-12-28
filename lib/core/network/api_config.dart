class ApiConfig {
  ApiConfig._();

  /// salima-web-api: sumber semua data Al-Qur'an.
  ///
  /// Atur saat build: `--dart-define=SALIMA_API_URL=https://.../api/v1`.
  /// Nilai bawaan cocok untuk `php artisan serve` di komputer yang sama.
  static const String salimaBaseUrl = String.fromEnvironment(
    'SALIMA_API_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  /// MyQuran: hanya untuk daftar kota dan jadwal salat.
  static const String myQuranBaseUrl = 'https://api.myquran.com/v3';

  static const Duration connectTimeout = Duration(seconds: 15);

  static const Duration receiveTimeout = Duration(seconds: 15);
}
