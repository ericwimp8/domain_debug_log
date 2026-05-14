import 'package:logging/logging.dart';

import 'log_config.dart';

/// Publishes log records to a specific output.
abstract interface class LogSink {
  /// Publishes a single log record with the given configuration.
  void publish(LogRecord record, LogConfig config);
}
