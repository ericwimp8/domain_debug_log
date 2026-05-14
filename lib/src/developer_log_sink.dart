import 'dart:async';
import 'dart:developer' as developer;

import 'package:logging/logging.dart';

import 'domain_log_entry.dart';
import 'log_color.dart';
import 'log_config.dart';
import 'log_record_formatter.dart';
import 'log_sink.dart';

/// Signature for `dart:developer.log`-style output callbacks.
typedef DeveloperLogOutput =
    void Function(
      String message, {
      DateTime? time,
      int? sequenceNumber,
      int level,
      String name,
      Zone? zone,
      Object? error,
      StackTrace? stackTrace,
    });

/// A log sink that writes formatted records to `dart:developer.log`.
final class DeveloperLogSink implements LogSink {
  DeveloperLogSink({
    LogRecordFormatter? formatter,
    DeveloperLogOutput? output,
    this.preserveAnsiColor = false,
    this.includeLoggerName = false,
  }) : formatter = formatter ?? const LogRecordFormatter(),
       _output = output ?? developer.log;

  final LogRecordFormatter formatter;

  /// Keeps ANSI color codes in the formatted output.
  final bool preserveAnsiColor;

  /// Adds the logger name to the `name` passed to `dart:developer.log`.
  final bool includeLoggerName;
  final DeveloperLogOutput _output;

  @override
  void publish(LogRecord record, LogConfig config) {
    final entry = record.object is DomainLogEntry
        ? record.object! as DomainLogEntry
        : null;
    final logConfig = _developerLogConfig(config);

    _output(
      formatter.format(record, logConfig),
      time: record.time,
      sequenceNumber: record.sequenceNumber,
      level: record.level.value,
      name: includeLoggerName ? _loggerName(record, entry) : '',
      zone: record.zone,
      error: record.error,
      stackTrace: record.stackTrace,
    );
  }

  LogConfig _developerLogConfig(LogConfig config) {
    return LogConfig(
      enabled: config.enabled,
      enabledDomains: config.enabledDomains,
      minLevel: config.minLevel,
      colorMode: preserveAnsiColor ? config.colorMode : LogColorMode.never,
      colors: config.colors,
      includeTimestamp: config.includeTimestamp,
      includeStackTrace: false,
    );
  }

  String _loggerName(LogRecord record, DomainLogEntry? entry) {
    if (entry?.customChannel case final customChannel?) {
      return '${record.loggerName}.$customChannel';
    }
    return record.loggerName;
  }
}
