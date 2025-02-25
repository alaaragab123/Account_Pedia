class ServerException implements Exception {
  final String errorMessageModel;
  final int? statusCode;
  ServerException({
    required this.errorMessageModel,
    required this.statusCode,
  });
}
