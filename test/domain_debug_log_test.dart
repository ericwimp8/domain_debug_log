import 'dart:async';

import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';

void main() {
  late RecordingSink sink;

  setUp(() {
    sink = RecordingSink();
    DomainLog.reset();
  });

  tearDown(DomainLog.reset);

  group('configuration filtering', () {
    test('does not publish when globally disabled', () {
      DomainLog.configure(const LogConfig(enabled: false), sinks: [sink]);

      DomainLog.navigation('route pushed');

      expect(sink.records, isEmpty);
    });

    test('publishes enabled domains only', () {
      DomainLog.configure(
        const LogConfig(enabled: true, enabledDomains: {LogDomain.navigation}),
        sinks: [sink],
      );

      DomainLog.navigation('route pushed');
      DomainLog.database('query completed');

      expect(sink.records, hasLength(1));
      expect(sink.entries.single.domain, LogDomain.navigation);
      expect(sink.entries.single.message, 'route pushed');
    });

    test('filters records below the minimum level', () {
      DomainLog.configure(
        const LogConfig(enabled: true, minLevel: LogLevel.warning),
        sinks: [sink],
      );

      DomainLog.network('request started', level: LogLevel.info);
      DomainLog.network('request failed', level: LogLevel.error);

      expect(sink.records, hasLength(1));
      expect(sink.records.single.level, Level.SEVERE);
      expect(sink.entries.single.message, 'request failed');
    });
  });

  group('record contents', () {
    test('keeps lazy data lazy until the domain is enabled', () {
      var calls = 0;

      DomainLog.configure(
        const LogConfig(enabled: true, enabledDomains: {LogDomain.navigation}),
        sinks: [sink],
      );

      DomainLog.database(
        'query completed',
        lazyData: () {
          calls += 1;
          return {'rows': 12};
        },
      );
      DomainLog.navigation(
        'route pushed',
        lazyData: () {
          calls += 1;
          return {'route': '/dashboard'};
        },
      );

      expect(calls, 1);
      expect(sink.entries.single.data, {'route': '/dashboard'});
    });

    test('merges eager and lazy data', () {
      DomainLog.configure(const LogConfig(enabled: true), sinks: [sink]);

      DomainLog.state(
        'filter changed',
        data: {'feature': 'bookings'},
        lazyData: () => {'filter': 'today'},
      );

      expect(sink.entries.single.data, {
        'feature': 'bookings',
        'filter': 'today',
      });
    });

    test('uses error level by default for the errors domain', () {
      DomainLog.configure(const LogConfig(enabled: true), sinks: [sink]);

      final error = StateError('offline');
      DomainLog.errors('save failed', error: error);

      expect(sink.records.single.level, Level.SEVERE);
      expect(sink.records.single.error, same(error));
      expect(sink.entries.single.domain, LogDomain.errors);
    });

    test('stores custom channel labels', () {
      DomainLog.configure(const LogConfig(enabled: true), sinks: [sink]);

      DomainLog.custom('sync', 'worker started');

      expect(sink.entries.single.domain, LogDomain.custom);
      expect(sink.entries.single.customChannel, 'sync');
    });
  });

  group('formatting', () {
    test('developer log sink forwards structured record metadata', () {
      final events = <DeveloperLogEvent>[];
      final error = StateError('offline');
      final stackTrace = StackTrace.current;

      DomainLog.configure(
        const LogConfig(
          enabled: true,
          colorMode: LogColorMode.always,
          includeTimestamp: false,
        ),
        sinks: [
          DeveloperLogSink(
            output:
                (
                  message, {
                  time,
                  sequenceNumber,
                  level = 0,
                  name = '',
                  zone,
                  error,
                  stackTrace,
                }) {
                  events.add(
                    DeveloperLogEvent(
                      message: message,
                      time: time,
                      sequenceNumber: sequenceNumber,
                      level: level,
                      name: name,
                      zone: zone,
                      error: error,
                      stackTrace: stackTrace,
                    ),
                  );
                },
          ),
        ],
      );

      DomainLog.custom(
        'sync',
        'save failed',
        error: error,
        stackTrace: stackTrace,
      );

      expect(events, hasLength(1));
      expect(
        events.single.message,
        '[CUSTOM:sync] save failed error=Bad state: offline',
      );
      expect(events.single.message, isNot(contains('\x1B[')));
      expect(events.single.time, isNotNull);
      expect(events.single.sequenceNumber, isNotNull);
      expect(events.single.level, Level.FINE.value);
      expect(events.single.name, isEmpty);
      expect(events.single.error, same(error));
      expect(events.single.stackTrace, same(stackTrace));
    });

    test('developer log sink can keep the structured logger name', () {
      final events = <DeveloperLogEvent>[];

      DomainLog.configure(
        const LogConfig(enabled: true),
        sinks: [
          DeveloperLogSink(
            includeLoggerName: true,
            output:
                (
                  message, {
                  time,
                  sequenceNumber,
                  level = 0,
                  name = '',
                  zone,
                  error,
                  stackTrace,
                }) {
                  events.add(
                    DeveloperLogEvent(
                      message: message,
                      time: time,
                      sequenceNumber: sequenceNumber,
                      level: level,
                      name: name,
                      zone: zone,
                      error: error,
                      stackTrace: stackTrace,
                    ),
                  );
                },
          ),
        ],
      );

      DomainLog.custom('sync', 'worker started');

      expect(events.single.name, 'domain_debug_log.custom.sync');
    });

    test('developer log sink can preserve ANSI color', () {
      final events = <DeveloperLogEvent>[];

      DomainLog.configure(
        const LogConfig(enabled: true, colorMode: LogColorMode.always),
        sinks: [
          DeveloperLogSink(
            preserveAnsiColor: true,
            output:
                (
                  message, {
                  time,
                  sequenceNumber,
                  level = 0,
                  name = '',
                  zone,
                  error,
                  stackTrace,
                }) {
                  events.add(
                    DeveloperLogEvent(
                      message: message,
                      time: time,
                      sequenceNumber: sequenceNumber,
                      level: level,
                      name: name,
                      zone: zone,
                      error: error,
                      stackTrace: stackTrace,
                    ),
                  );
                },
          ),
        ],
      );

      DomainLog.state('ready');

      expect(events.single.message, startsWith('\x1B['));
      expect(events.single.message, contains('[STATE] ready'));
      expect(events.single.message, endsWith('\x1B[0m'));
    });

    test('applies ANSI color when color mode is always', () {
      final lines = <String>[];

      DomainLog.configure(
        const LogConfig(
          enabled: true,
          colorMode: LogColorMode.always,
          includeTimestamp: false,
        ),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.navigation('route pushed');

      expect(lines.single, startsWith('\x1B['));
      expect(lines.single, contains('[NAV] route pushed'));
      expect(lines.single, endsWith('\x1B[0m'));
    });

    test('omits ANSI color when color mode is never', () {
      final lines = <String>[];

      DomainLog.configure(
        const LogConfig(
          enabled: true,
          colorMode: LogColorMode.never,
          includeTimestamp: false,
        ),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.custom('sync', 'worker started', data: {'attempt': 1});

      expect(lines.single, '[CUSTOM:sync] worker started attempt=1');
    });

    test('includes non-debug levels when they add signal', () {
      final lines = <String>[];

      DomainLog.configure(
        const LogConfig(enabled: true, colorMode: LogColorMode.never),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.database('fallback selected', level: LogLevel.warning);

      expect(lines.single, '[DB] [WARN] fallback selected');
    });

    test('omits timestamps by default and includes them when configured', () {
      final lines = <String>[];

      DomainLog.configure(
        const LogConfig(enabled: true, colorMode: LogColorMode.never),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.state('ready');

      expect(lines.single, '[STATE] ready');

      lines.clear();
      DomainLog.configure(
        const LogConfig(
          enabled: true,
          colorMode: LogColorMode.never,
          includeTimestamp: true,
        ),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.state('ready');

      expect(lines.single, matches(r'^\d{4}-\d{2}-\d{2}T.* \[STATE\] ready$'));
    });

    test('uses configured domain colors', () {
      final lines = <String>[];

      DomainLog.configure(
        const LogConfig(
          enabled: true,
          colorMode: LogColorMode.always,
          includeTimestamp: false,
          colors: LogColorConfig(
            domainStyles: {
              LogDomain.database: LogStyle(
                foreground: LogAnsiColor.red,
                bold: true,
              ),
            },
          ),
        ),
        sinks: [ConsoleLogSink(output: lines.add)],
      );

      DomainLog.database('query completed');

      expect(lines.single, startsWith('\x1B[1;31m'));
    });
  });
}

final class RecordingSink implements LogSink {
  final records = <LogRecord>[];

  List<DomainLogEntry> get entries {
    return records.map((record) => record.object as DomainLogEntry).toList();
  }

  @override
  void publish(LogRecord record, LogConfig config) {
    records.add(record);
  }
}

final class DeveloperLogEvent {
  const DeveloperLogEvent({
    required this.message,
    required this.time,
    required this.sequenceNumber,
    required this.level,
    required this.name,
    required this.zone,
    required this.error,
    required this.stackTrace,
  });

  final String message;
  final DateTime? time;
  final int? sequenceNumber;
  final int level;
  final String name;
  final Zone? zone;
  final Object? error;
  final StackTrace? stackTrace;
}
