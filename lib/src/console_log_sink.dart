import 'package:logging/logging.dart';

import 'log_config.dart';
import 'log_record_formatter.dart';
import 'log_sink.dart';

/// A log sink that writes formatted records to `print`.
final class ConsoleLogSink implements LogSink {
  ConsoleLogSink({
    LogRecordFormatter? formatter,
    void Function(String line)? output,
  }) : formatter = formatter ?? const LogRecordFormatter(),
       _output = output ?? print;

  final LogRecordFormatter formatter;
  final void Function(String line) _output;

  @override
  void publish(LogRecord record, LogConfig config) {
    _output(formatter.format(record, config));
  }
}
