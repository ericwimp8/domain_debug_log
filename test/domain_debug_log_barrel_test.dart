import 'dart:async';

import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

typedef _ValueCase = ({String name, Object value, Matcher matcher});

void main() {
  group('domain_debug_log barrel exports', () {
    test('exposes public concrete, enum, and config types', () {
      final cases = <_ValueCase>[
        (
          name: 'ConsoleLogSink',
          value: ConsoleLogSink(),
          matcher: isA<ConsoleLogSink>(),
        ),
        (
          name: 'DeveloperLogSink',
          value: DeveloperLogSink(),
          matcher: isA<DeveloperLogSink>(),
        ),
        (
          name: 'DomainLogEntry',
          value: const DomainLogEntry(
            domain: LogDomain.navigation,
            message: 'entry',
          ),
          matcher: isA<DomainLogEntry>(),
        ),
        (
          name: 'LogConfig',
          value: const LogConfig(enabled: true),
          matcher: isA<LogConfig>(),
        ),
        (
          name: 'LogRecordFormatter',
          value: const LogRecordFormatter(),
          matcher: isA<LogRecordFormatter>(),
        ),
        (
          name: 'LogStyle',
          value: const LogStyle(
            foreground: LogAnsiColor.brightGreen,
            bold: true,
          ),
          matcher: isA<LogStyle>(),
        ),
        (
          name: 'LogColorConfig',
          value: const LogColorConfig(),
          matcher: isA<LogColorConfig>(),
        ),
        (
          name: 'LogColorMode enum',
          value: LogColorMode.auto,
          matcher: isA<LogColorMode>(),
        ),
        (
          name: 'LogAnsiColor enum',
          value: LogAnsiColor.brightBlue,
          matcher: isA<LogAnsiColor>(),
        ),
        (
          name: 'LogDomain enum',
          value: LogDomain.network,
          matcher: isA<LogDomain>(),
        ),
        (
          name: 'LogLevel enum',
          value: LogLevel.warning,
          matcher: isA<LogLevel>(),
        ),
      ];

      for (final c in cases) {
        expect(c.value, c.matcher, reason: '${c.name} is exported by barrel');
      }
    });

    test('exposes public typedef and interface types', () {
      void logOutput(
        String message, {
        DateTime? time,
        int? sequenceNumber,
        int level = 0,
        String name = '',
        Zone? zone,
        Object? error,
        StackTrace? stackTrace,
      }) {}
      Map<String, Object?> lazyDataBuilder() => <String, Object?>{
        'from': 'builder',
      };
      final sink = _NoopSink();

      expect(logOutput, isA<DeveloperLogOutput>());
      expect(lazyDataBuilder, isA<LogDataBuilder>());
      expect(sink, isA<LogSink>());
    });

    test('exposes extension-backed members from enums', () {
      expect(LogDomain.database.label, 'DB');
      expect(LogDomain.database.loggerName, 'domain_debug_log.database');
      expect(LogLevel.error.label, 'ERROR');
      expect(LogLevel.error.loggingLevel, logging.Level.SEVERE);
    });

    test('exposes top-level API symbols', () {
      final mapped = logLevelFromLoggingLevel(logging.Level.WARNING);
      expect(mapped, LogLevel.warning);
      expect(DomainLog, isA<Type>());
      expect(domainDebugAssertionsEnabled, isA<bool>());
    });
  });
}

final class _NoopSink implements LogSink {
  @override
  void publish(logging.LogRecord record, LogConfig config) {}
}
