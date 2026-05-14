import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

typedef _Case = ({
  String name,
  logging.LogRecord record,
  LogConfig config,
  String Function(logging.LogRecord record) expectedLine,
});

void main() {
  group('ConsoleLogSink.publish', () {
    final cases = <_Case>[
      (
        name: 'publishes formatted DomainLogEntry output',
        record: _record(
          level: logging.Level.INFO,
          loggerName: LogDomain.navigation.loggerName,
          object: const DomainLogEntry(
            domain: LogDomain.navigation,
            message: 'opened screen',
          ),
        ),
        config: const LogConfig(colorMode: LogColorMode.never),
        expectedLine: (_) => '[NAV] [INFO] opened screen',
      ),
      (
        name: 'applies timestamp formatting from config',
        record: _record(
          level: logging.Level.FINE,
          loggerName: LogDomain.database.loggerName,
          message: 'fallback message',
        ),
        config: const LogConfig(
          colorMode: LogColorMode.never,
          includeTimestamp: true,
        ),
        expectedLine: (record) =>
            '${record.time.toIso8601String()} [DB] fallback message',
      ),
      (
        name: 'includes error and stack trace formatting from config',
        record: _record(
          level: logging.Level.SEVERE,
          loggerName: LogDomain.errors.loggerName,
          object: const DomainLogEntry(
            domain: LogDomain.errors,
            message: 'failed request',
            data: {'status': 500},
          ),
          error: StateError('bad'),
          stackTrace: StackTrace.fromString('stack-line'),
        ),
        config: const LogConfig(
          colorMode: LogColorMode.never,
          includeStackTrace: true,
        ),
        expectedLine: (_) =>
            '[ERROR] [ERROR] failed request status=500 error=Bad state: bad\nstack-line',
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        final publishedLines = <String>[];
        final sink = ConsoleLogSink(output: publishedLines.add);

        sink.publish(c.record, c.config);

        expect(publishedLines, <String>[c.expectedLine(c.record)]);
      });
    }
  });
}

logging.LogRecord _record({
  logging.Level level = logging.Level.INFO,
  String message = 'message',
  String loggerName = '',
  Object? object,
  Object? error,
  StackTrace? stackTrace,
}) {
  return logging.LogRecord(
    level,
    message,
    loggerName,
    error,
    stackTrace,
    null,
    object,
  );
}
