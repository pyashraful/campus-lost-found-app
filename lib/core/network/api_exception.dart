/// An error returned by the backend (`{"error": {"code", "message"}}`) or a
/// failure to reach it at all.
class ApiException implements Exception {
  final int? statusCode;
  final String code;
  final String message;

  const ApiException({
    this.statusCode,
    this.code = 'ERROR',
    required this.message,
  });

  bool get isUnauthorized => statusCode == 401;

  bool get isNetwork => statusCode == null;

  @override
  String toString() => message;
}
