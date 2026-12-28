/// Kegagalan API dengan pesan yang aman ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}
