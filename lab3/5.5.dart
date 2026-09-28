class Logger {
  /// Prints [message] to the console.
  ///
  /// Use [logInfo] instead of this method.
  @deprecated
  void log(String message) {
    print(message);
  }

  /// Prints [message] prefixed with "INFO:".
  void logInfo(String message) {
    print('INFO: $message');
  }
}

class ConsoleLogger extends Logger {
  /// Overrides [logInfo] to add a timestamp.
  @override
  void logInfo(String message) {
    print('${DateTime.now()} INFO: $message');
  }
}

void main() {
  final logger = ConsoleLogger();
  logger.logInfo('Application started');
}
