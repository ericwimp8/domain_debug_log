import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

void main() {
  group('LogRecordFormatter.format', () {
    const formatter = LogRecordFormatter();

    test('formats DomainLogEntry with channel, data, error, and stack trace', () {
      final entry = DomainLogEntry(
        domain: LogDomain.network,
        message: 'request failed',
        data: const {'method': 'GET', 'status': 500},
        customChannel: 'http',
      );
      final record = _record(
        level: logging.Level.WARNING,
        loggerName: LogDomain.navigation.loggerName,
        object: entry,
        error: StateError('bad'),
        stackTrace: StackTrace.fromString('stack-line-1\nstack-line-2'),
      );
      const config = LogConfig(
        colorMode: LogColorMode.never,
        includeStackTrace: true,
      );

      final output = formatter.format(record, config);

      expect(
        output,
        '[NET:http] [WARN] request failed method=GET status=500 error=Bad state: bad\nstack-line-1\nstack-line-2',
      );
    });

    test('omits stack trace when includeStackTrace is false', () {
      final record = _record(
        level: logging.Level.SEVERE,
        loggerName: LogDomain.errors.loggerName,
        object: const DomainLogEntry(
          domain: LogDomain.errors,
          message: 'failed',
        ),
        stackTrace: StackTrace.fromString('stack-line'),
      );
      const config = LogConfig(
        colorMode: LogColorMode.never,
        includeStackTrace: false,
      );

      final output = formatter.format(record, config);

      expect(output, '[ERROR] [ERROR] failed');
    });

    test('includes timestamp when includeTimestamp is true', () {
      final record = _record(
        level: logging.Level.INFO,
        loggerName: LogDomain.navigation.loggerName,
        object: const DomainLogEntry(
          domain: LogDomain.navigation,
          message: 'navigated',
        ),
      );
      const config = LogConfig(
        colorMode: LogColorMode.never,
        includeTimestamp: true,
      );

      final output = formatter.format(record, config);

      expect(output, '${record.time.toIso8601String()} [NAV] [INFO] navigated');
    });

    test('uses DomainLogEntry object instead of logger-name inference', () {
      final record = _record(
        level: logging.Level.FINE,
        loggerName: 'unmatched.logger',
        message: 'ignored',
        object: const DomainLogEntry(
          domain: LogDomain.lifecycle,
          message: 'started',
        ),
      );
      const config = LogConfig(colorMode: LogColorMode.never);

      final output = formatter.format(record, config);

      expect(output, '[LIFE] started');
    });

    test('uses object.toString for non-DomainLogEntry objects', () {
      final record = _record(
        level: logging.Level.FINE,
        loggerName: LogDomain.database.loggerName,
        message: 'ignored',
        object: const _CustomObject('payload-value'),
      );
      const config = LogConfig(colorMode: LogColorMode.never);

      final output = formatter.format(record, config);

      expect(output, '[DB] payload-value');
    });

    test('uses record.message when record.object is null', () {
      final record = _record(
        level: logging.Level.FINE,
        loggerName: 'unknown.logger',
        message: 'message-from-record',
      );
      const config = LogConfig(colorMode: LogColorMode.never);

      final output = formatter.format(record, config);

      expect(output, '[CUSTOM] message-from-record');
    });

    test('infers fallback domain from exact and nested logger names', () {
      final cases =
          <({String loggerName, String expectedPrefix, String objectValue})>[
            (
              loggerName: LogDomain.database.loggerName,
              expectedPrefix: '[DB]',
              objectValue: 'db-entry',
            ),
            (
              loggerName: '${LogDomain.state.loggerName}.provider',
              expectedPrefix: '[STATE]',
              objectValue: 'state-entry',
            ),
            (
              loggerName: 'another.logger.namespace',
              expectedPrefix: '[CUSTOM]',
              objectValue: 'custom-entry',
            ),
          ];
      const config = LogConfig(colorMode: LogColorMode.never);

      for (final c in cases) {
        final record = _record(
          level: logging.Level.FINE,
          loggerName: c.loggerName,
          object: _CustomObject(c.objectValue),
        );

        final output = formatter.format(record, config);

        expect(output, '${c.expectedPrefix} ${c.objectValue}');
      }
    });

    test('shows expected level labels and omits label for debug', () {
      final cases = <({logging.Level level, String expectedPrefix})>[
        (level: logging.Level.FINE, expectedPrefix: '[NAV]'),
        (level: logging.Level.INFO, expectedPrefix: '[NAV] [INFO]'),
        (level: logging.Level.WARNING, expectedPrefix: '[NAV] [WARN]'),
        (level: logging.Level.SEVERE, expectedPrefix: '[NAV] [ERROR]'),
        (level: logging.Level.SHOUT, expectedPrefix: '[NAV] [CRITICAL]'),
        (level: logging.Level.OFF, expectedPrefix: '[NAV] [CRITICAL]'),
      ];
      const config = LogConfig(colorMode: LogColorMode.never);

      for (final c in cases) {
        final record = _record(
          level: c.level,
          loggerName: LogDomain.navigation.loggerName,
          object: const DomainLogEntry(
            domain: LogDomain.navigation,
            message: 'event',
          ),
        );

        final output = formatter.format(record, config);

        expect(output, '${c.expectedPrefix} event');
      }
    });

    test('applies configured style when color output is enabled', () {
      final record = _record(
        level: logging.Level.FINE,
        loggerName: LogDomain.errors.loggerName,
        object: const DomainLogEntry(domain: LogDomain.errors, message: 'boom'),
      );
      const config = LogConfig(
        colorMode: LogColorMode.always,
        colors: LogColorConfig(
          domainStyles: {
            LogDomain.errors: LogStyle(
              foreground: LogAnsiColor.brightRed,
              bold: true,
            ),
          },
        ),
      );

      final output = formatter.format(record, config);

      expect(output, '\x1B[1;91m[ERROR] boom\x1B[0m');
    });

    test('does not apply ANSI codes when color output is disabled', () {
      final record = _record(
        level: logging.Level.FINE,
        loggerName: LogDomain.errors.loggerName,
        object: const DomainLogEntry(domain: LogDomain.errors, message: 'boom'),
      );
      const config = LogConfig(
        colorMode: LogColorMode.never,
        colors: LogColorConfig(
          domainStyles: {
            LogDomain.errors: LogStyle(
              foreground: LogAnsiColor.brightRed,
              bold: true,
            ),
          },
        ),
      );

      final output = formatter.format(record, config);

      expect(output, '[ERROR] boom');
    });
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

final class _CustomObject {
  const _CustomObject(this.value);

  final String value;

  @override
  String toString() => value;
}
