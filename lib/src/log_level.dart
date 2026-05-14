import 'package:logging/logging.dart' as logging;

/// Log levels used by the domain debug log package.
enum LogLevel { debug, info, warning, error, critical, off }

/// Maps [LogLevel] values to `package:logging` levels and labels.
extension LogLevelAdapter on LogLevel {
  /// The matching `package:logging` level.
  logging.Level get loggingLevel {
    switch (this) {
      case LogLevel.debug:
        return logging.Level.FINE;
      case LogLevel.info:
        return logging.Level.INFO;
      case LogLevel.warning:
        return logging.Level.WARNING;
      case LogLevel.error:
        return logging.Level.SEVERE;
      case LogLevel.critical:
        return logging.Level.SHOUT;
      case LogLevel.off:
        return logging.Level.OFF;
    }
  }

  /// The uppercase label used for display.
  String get label {
    switch (this) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARN';
      case LogLevel.error:
        return 'ERROR';
      case LogLevel.critical:
        return 'CRITICAL';
      case LogLevel.off:
        return 'OFF';
    }
  }
}

/// Returns the closest [LogLevel] for a `package:logging` level.
LogLevel logLevelFromLoggingLevel(logging.Level level) {
  if (level >= logging.Level.SHOUT) {
    return LogLevel.critical;
  }
  if (level >= logging.Level.SEVERE) {
    return LogLevel.error;
  }
  if (level >= logging.Level.WARNING) {
    return LogLevel.warning;
  }
  if (level >= logging.Level.INFO) {
    return LogLevel.info;
  }
  return LogLevel.debug;
}
