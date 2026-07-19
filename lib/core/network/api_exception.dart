class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.errors,
  });

  final String code;
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  @override
  String toString() => 'ApiException($code): $message';
}
