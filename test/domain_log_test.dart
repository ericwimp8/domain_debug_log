import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

typedef _FilterCase = ({
  String name,
  LogConfig config,
  LogDomain domain,
  LogLevel level,
  bool expectedPublished,
  bool expectedLazyDataInvoked,
});

typedef _HelperCase = ({
  String name,
  void Function(String message, {Object? error, StackTrace? stackTrace}) log,
  LogDomain expectedDomain,
  logging.Level expectedLevel,
  String? expectedCustomChannel,
});

void main() {
  setUp(DomainLog.reset);
  tearDown(DomainLog.reset);

  group('DomainLog.configure', () {
    test('sets logger levels from enabled domains and min level', () {
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.navigation, LogDomain.errors},
        minLevel: LogLevel.warning,
      );

      DomainLog.configure(config);

      expect(logging.hierarchicalLoggingEnabled, isTrue);
      for (final domain in LogDomain.values) {
        final logger = logging.Logger(domain.loggerName);
        final expectedLevel = config.enabledDomains.contains(domain)
            ? config.minLevel.loggingLevel
            : logging.Level.OFF;
        expect(
          logger.level,
          expectedLevel,
          reason: 'Unexpected logger level for $domain',
        );
      }
    });

    test('replaces sink list on reconfigure', () {
      final firstSink = _CaptureSink();
      final secondSink = _CaptureSink();
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.navigation},
      );

      DomainLog.configure(config, sinks: [firstSink]);
      DomainLog.navigation('first');
      DomainLog.configure(config, sinks: [secondSink]);
      DomainLog.navigation('second');

      expect(firstSink.calls, hasLength(1));
      expect(_entry(firstSink.calls.single).message, 'first');
      expect(secondSink.calls, hasLength(1));
      expect(_entry(secondSink.calls.single).message, 'second');
    });
  });

  group('DomainLog.reset', () {
    test('restores logger levels and disables publishing', () {
      final sink = _CaptureSink();
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.navigation},
      );

      DomainLog.configure(config, sinks: [sink]);
      DomainLog.navigation('before reset');
      DomainLog.reset();
      DomainLog.navigation('after reset');

      expect(sink.calls, hasLength(1));
      expect(_entry(sink.calls.single).message, 'before reset');
      expect(logging.hierarchicalLoggingEnabled, isTrue);
      for (final domain in LogDomain.values) {
        expect(logging.Logger(domain.loggerName).level, logging.defaultLevel);
      }
    });
  });

  group('DomainLog.log filtering', () {
    final cases = <_FilterCase>[
      (
        name: 'does not publish when config is disabled',
        config: LogConfig(
          enabled: false,
          enabledDomains: {LogDomain.navigation},
          minLevel: LogLevel.debug,
        ),
        domain: LogDomain.navigation,
        level: LogLevel.error,
        expectedPublished: false,
        expectedLazyDataInvoked: false,
      ),
      (
        name: 'does not publish when domain is not enabled',
        config: LogConfig(
          enabled: true,
          enabledDomains: {LogDomain.network},
          minLevel: LogLevel.debug,
        ),
        domain: LogDomain.navigation,
        level: LogLevel.error,
        expectedPublished: false,
        expectedLazyDataInvoked: false,
      ),
      (
        name: 'does not publish when level is below min level',
        config: LogConfig(
          enabled: true,
          enabledDomains: {LogDomain.navigation},
          minLevel: LogLevel.error,
        ),
        domain: LogDomain.navigation,
        level: LogLevel.warning,
        expectedPublished: false,
        expectedLazyDataInvoked: false,
      ),
      (
        name: 'does not publish when level is off',
        config: LogConfig(
          enabled: true,
          enabledDomains: {LogDomain.navigation},
          minLevel: LogLevel.debug,
        ),
        domain: LogDomain.navigation,
        level: LogLevel.off,
        expectedPublished: false,
        expectedLazyDataInvoked: false,
      ),
      (
        name: 'publishes when enabled domain meets min level',
        config: LogConfig(
          enabled: true,
          enabledDomains: {LogDomain.navigation},
          minLevel: LogLevel.warning,
        ),
        domain: LogDomain.navigation,
        level: LogLevel.warning,
        expectedPublished: true,
        expectedLazyDataInvoked: true,
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        final sink = _CaptureSink();
        var lazyInvoked = false;
        DomainLog.configure(c.config, sinks: [sink]);

        DomainLog.log(
          c.domain,
          'event',
          level: c.level,
          data: const {'eager': 1},
          lazyData: () {
            lazyInvoked = true;
            return const {'lazy': 2};
          },
        );

        expect(sink.calls.isNotEmpty, c.expectedPublished);
        expect(lazyInvoked, c.expectedLazyDataInvoked);
      });
    }
  });

  group('DomainLog.log payload', () {
    test('merges eager and lazy data with lazy keys overriding duplicates', () {
      final sink = _CaptureSink();
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.navigation},
      );

      DomainLog.configure(config, sinks: [sink]);
      DomainLog.navigation(
        'merged',
        data: const {'eager': 'value', 'shared': 'eager'},
        lazyData: () => const {'lazy': 'value', 'shared': 'lazy'},
      );

      expect(sink.calls, hasLength(1));
      final entry = _entry(sink.calls.single);
      expect(entry.data, const {
        'eager': 'value',
        'shared': 'lazy',
        'lazy': 'value',
      });
    });

    test('uses lazy data only when eager data is empty', () {
      final sink = _CaptureSink();
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.navigation},
      );

      DomainLog.configure(config, sinks: [sink]);
      DomainLog.navigation('lazy only', lazyData: () => const {'lazy': true});

      expect(sink.calls, hasLength(1));
      expect(_entry(sink.calls.single).data, const {'lazy': true});
    });

    test('forwards custom channel, error, stack trace, and active config', () {
      final sink = _CaptureSink();
      const config = LogConfig(
        enabled: true,
        enabledDomains: {LogDomain.custom},
      );
      final error = StateError('publish failed');
      final stackTrace = StackTrace.fromString('stack-line');

      DomainLog.configure(config, sinks: [sink]);
      DomainLog.custom(
        'payments',
        'checkout failed',
        error: error,
        stackTrace: stackTrace,
      );

      expect(sink.calls, hasLength(1));
      final call = sink.calls.single;
      final entry = _entry(call);
      expect(entry.domain, LogDomain.custom);
      expect(entry.customChannel, 'payments');
      expect(call.record.error, same(error));
      expect(call.record.stackTrace, same(stackTrace));
      expect(identical(call.config, config), isTrue);
    });
  });

  group('DomainLog helper methods', () {
    final stackTrace = StackTrace.fromString('helper-stack');
    final error = ArgumentError('bad input');
    final cases = <_HelperCase>[
      (
        name: 'navigation defaults to debug domain logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.navigation(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.navigation,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: null,
      ),
      (
        name: 'database defaults to debug domain logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.database(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.database,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: null,
      ),
      (
        name: 'state defaults to debug domain logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.state(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.state,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: null,
      ),
      (
        name: 'network defaults to debug domain logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.network(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.network,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: null,
      ),
      (
        name: 'lifecycle defaults to debug domain logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.lifecycle(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.lifecycle,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: null,
      ),
      (
        name: 'errors defaults to error level logs',
        log: (message, {error, stackTrace}) =>
            DomainLog.errors(message, error: error, stackTrace: stackTrace),
        expectedDomain: LogDomain.errors,
        expectedLevel: logging.Level.SEVERE,
        expectedCustomChannel: null,
      ),
      (
        name: 'custom uses custom domain and custom channel',
        log: (message, {error, stackTrace}) => DomainLog.custom(
          'billing',
          message,
          error: error,
          stackTrace: stackTrace,
        ),
        expectedDomain: LogDomain.custom,
        expectedLevel: logging.Level.FINE,
        expectedCustomChannel: 'billing',
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        final sink = _CaptureSink();
        const config = LogConfig(enabled: true);
        DomainLog.configure(config, sinks: [sink]);

        c.log('helper event', error: error, stackTrace: stackTrace);

        expect(sink.calls, hasLength(1));
        final call = sink.calls.single;
        final entry = _entry(call);
        expect(entry.domain, c.expectedDomain);
        expect(entry.message, 'helper event');
        expect(entry.customChannel, c.expectedCustomChannel);
        expect(call.record.level, c.expectedLevel);
        expect(call.record.error, same(error));
        expect(call.record.stackTrace, same(stackTrace));
      });
    }
  });
}

DomainLogEntry _entry(_PublishedCall call) =>
    call.record.object! as DomainLogEntry;

typedef _PublishedCall = ({logging.LogRecord record, LogConfig config});

final class _CaptureSink implements LogSink {
  final calls = <_PublishedCall>[];

  @override
  void publish(logging.LogRecord record, LogConfig config) {
    calls.add((record: record, config: config));
  }
}
