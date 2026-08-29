/// Typed failures so calling code can branch on *what* went wrong instead
/// of pattern-matching exception messages.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

class ConnectionFailure extends Failure {
  const ConnectionFailure([
    super.message = 'Unable to reach the live pricing feed.',
  ]);
}

class NoInternetFailure extends Failure {
  const NoInternetFailure([super.message = 'No internet connection.']);
}

class MalformedPayloadFailure extends Failure {
  const MalformedPayloadFailure([
    super.message = 'Received an unreadable price update.',
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Unable to read cached prices.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}
