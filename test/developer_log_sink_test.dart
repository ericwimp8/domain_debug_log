import 'dart:async';

import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

typedef _PublishedCall = ({
  String message,
  DateTime? time,
  int? sequenceNumber,
  int level,
  String name,
  Zone? zone,
  Object? error,
  StackTrace? stackTrace,
});

typedef _LoggerNameCase = ({
  String name,
  bool includeLoggerName,
  Object? object,
  String loggerName,
  String expectedLoggerName,
});

void main() {
  group('DeveloperLogSink.publish', () {
    test('forwards formatted message and metadata to output', () {
      final spy = _OutputSpy();
      final sink = DeveloperLogSink(output: spy.call, includeLoggerName: true);
      final stackTrace = StackTrace.fromString('stack-line');
      final error = StateError('boom');
      final record = _record(
        level: logging.Level.WARNING,
        loggerName: LogDomain.network.loggerName,
        object: const DomainLogEntry(
          domain: LogDomain.network,
          message: 'request',
          data: {'retry': 1},
        ),
        error: error,
        stackTrace: stackTrace,
        zone: Zone.current,
      );

      sink.publish(record, const LogConfig(colorMode: LogColorMode.never));

      expect(spy.calls, hasLength(1));
      final call = spy.calls.single;
      expect(
        call.message,
        '[NET] [WARN] request retry=1 error=Bad state: boom',
      );
      expect(call.time, record.time);
      expect(call.sequenceNumber, record.sequenceNumber);
      expect(call.level, record.level.value);
      expect(call.name, record.loggerName);
      expect(call.zone, record.zone);
      expect(call.error, record.error);
      expect(call.stackTrace, record.stackTrace);
    });

    test(
      'excludes stack trace from formatted message and keeps stackTrace metadata',
      () {
        final spy = _OutputSpy();
        final sink = DeveloperLogSink(output: spy.call);
        final stackTrace = StackTrace.fromString('stack-line-1\nstack-line-2');
        final record = _record(
          level: logging.Level.SEVERE,
          loggerName: LogDomain.errors.loggerName,
          object: const DomainLogEntry(
            domain: LogDomain.errors,
            message: 'failed',
          ),
          stackTrace: stackTrace,
        );

        sink.publish(
          record,
          const LogConfig(
            colorMode: LogColorMode.never,
            includeStackTrace: true,
          ),
        );

        expect(spy.calls, hasLength(1));
        final call = spy.calls.single;
        expect(call.message, '[ERROR] [ERROR] failed');
        expect(call.message.contains('stack-line-1'), isFalse);
        expect(call.stackTrace, stackTrace);
      },
    );

    test('handles includeLoggerName and custom channel names', () {
      final cases = <_LoggerNameCase>[
        (
          name: 'omits logger name when includeLoggerName is false',
          includeLoggerName: false,
          object: const DomainLogEntry(
            domain: LogDomain.custom,
            message: 'checkout',
            customChannel: 'payments',
          ),
          loggerName: LogDomain.custom.loggerName,
          expectedLoggerName: '',
        ),
        (
          name: 'uses logger name when includeLoggerName is true',
          includeLoggerName: true,
          object: const DomainLogEntry(
            domain: LogDomain.navigation,
            message: 'opened',
          ),
          loggerName: LogDomain.navigation.loggerName,
          expectedLoggerName: LogDomain.navigation.loggerName,
        ),
        (
          name: 'appends custom channel when includeLoggerName is true',
          includeLoggerName: true,
          object: const DomainLogEntry(
            domain: LogDomain.custom,
            message: 'checkout',
            customChannel: 'payments',
          ),
          loggerName: LogDomain.custom.loggerName,
          expectedLoggerName: '${LogDomain.custom.loggerName}.payments',
        ),
        (
          name: 'uses logger name for non DomainLogEntry objects',
          includeLoggerName: true,
          object: 'plain-object',
          loggerName: LogDomain.state.loggerName,
          expectedLoggerName: LogDomain.state.loggerName,
        ),
      ];

      for (final c in cases) {
        final spy = _OutputSpy();
        final sink = DeveloperLogSink(
          output: spy.call,
          includeLoggerName: c.includeLoggerName,
        );
        final record = _record(
          level: logging.Level.INFO,
          loggerName: c.loggerName,
          object: c.object,
        );

        sink.publish(record, const LogConfig(colorMode: LogColorMode.never));

        expect(spy.calls, hasLength(1), reason: c.name);
        expect(spy.calls.single.name, c.expectedLoggerName, reason: c.name);
      }
    });

    test('respects preserveAnsiColor when formatting output', () {
      final cases = <({bool preserveAnsiColor, String expectedMessage})>[
        (preserveAnsiColor: false, expectedMessage: '[NAV] event'),
        (
          preserveAnsiColor: true,
          expectedMessage: '\x1B[92m[NAV] event\x1B[0m',
        ),
      ];

      for (final c in cases) {
        final spy = _OutputSpy();
        final sink = DeveloperLogSink(
          output: spy.call,
          preserveAnsiColor: c.preserveAnsiColor,
        );
        final record = _record(
          level: logging.Level.FINE,
          loggerName: LogDomain.navigation.loggerName,
          object: const DomainLogEntry(
            domain: LogDomain.navigation,
            message: 'event',
          ),
        );

        sink.publish(
          record,
          const LogConfig(
            colorMode: LogColorMode.always,
            colors: LogColorConfig(
              domainStyles: {
                LogDomain.navigation: LogStyle(
                  foreground: LogAnsiColor.brightGreen,
                ),
              },
            ),
          ),
        );

        expect(spy.calls, hasLength(1));
        expect(spy.calls.single.message, c.expectedMessage);
      }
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
  Zone? zone,
}) {
  return logging.LogRecord(
    level,
    message,
    loggerName,
    error,
    stackTrace,
    zone,
    object,
  );
}

final class _OutputSpy {
  final calls = <_PublishedCall>[];

  void call(
    String message, {
    DateTime? time,
    int? sequenceNumber,
    int level = 0,
    String name = '',
    Zone? zone,
    Object? error,
    StackTrace? stackTrace,
  }) {
    calls.add((
      message: message,
      time: time,
      sequenceNumber: sequenceNumber,
      level: level,
      name: name,
      zone: zone,
      error: error,
      stackTrace: stackTrace,
    ));
  }
}
