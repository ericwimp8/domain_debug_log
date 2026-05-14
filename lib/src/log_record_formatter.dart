import 'package:logging/logging.dart';

import 'domain_log_entry.dart';
import 'log_config.dart';
import 'log_domain.dart';
import 'log_level.dart';

/// Formats `LogRecord` values for domain log output.
final class LogRecordFormatter {
  const LogRecordFormatter();

  /// Formats a `LogRecord` with the provided `LogConfig`.
  String format(LogRecord record, LogConfig config) {
    final entry = switch (record.object) {
      final DomainLogEntry entry => entry,
      final Object object => DomainLogEntry(
        domain: _domainFromLoggerName(record.loggerName),
        message: object.toString(),
      ),
      null => DomainLogEntry(
        domain: _domainFromLoggerName(record.loggerName),
        message: record.message,
      ),
    };
    final level = logLevelFromLoggingLevel(record.level);
    final prefix = _prefix(record, entry, level, config);
    final data = _formatData(entry.data);
    final error = record.error == null ? '' : ' error=${record.error}';
    final stackTrace = record.stackTrace == null || !config.includeStackTrace
        ? ''
        : '\n${record.stackTrace}';
    final line = '$prefix ${entry.message}$data$error$stackTrace';

    return config.colors
        .styleFor(entry.domain)
        .apply(line, colorEnabled: config.colorEnabled);
  }

  String _prefix(
    LogRecord record,
    DomainLogEntry entry,
    LogLevel level,
    LogConfig config,
  ) {
    final timestamp = config.includeTimestamp
        ? '${record.time.toIso8601String()} '
        : '';
    final custom = entry.customChannel == null ? '' : ':${entry.customChannel}';
    final levelLabel = level == LogLevel.debug ? '' : ' [${level.label}]';

    return '$timestamp[${entry.domain.label}$custom]$levelLabel';
  }

  String _formatData(Map<String, Object?> data) {
    if (data.isEmpty) {
      return '';
    }

    final entries = data.entries.map((entry) => '${entry.key}=${entry.value}');
    return ' ${entries.join(' ')}';
  }

  LogDomain _domainFromLoggerName(String name) {
    for (final domain in LogDomain.values) {
      if (name == domain.loggerName ||
          name.startsWith('${domain.loggerName}.')) {
        return domain;
      }
    }

    return LogDomain.custom;
  }
}
