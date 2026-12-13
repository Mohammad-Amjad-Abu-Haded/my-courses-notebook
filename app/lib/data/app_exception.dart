class AppException implements Exception {
  const AppException(this.message);

  final String message;
}

String errorMessage(Object error) {
  return error is AppException ? error.message : 'Something went wrong, please try again';
}
