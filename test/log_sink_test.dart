import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

typedef _PublishedCall = ({logging.LogRecord record, LogConfig config});

void main() {
  group('LogSink contract', () {
    test('publish passes LogRecord and LogConfig to implementation', () {
      final sink = _CaptureSink();
      final record = logging.LogRecord(
        logging.Level.WARNING,
        'contract event',
        LogDomain.navigation.loggerName,
      );
      const config = LogConfig(
        enabled: false,
        enabledDomains: {LogDomain.navigation},
        minLevel: LogLevel.error,
        includeTimestamp: true,
      );

      sink.publish(record, config);

      expect(sink.calls, hasLength(1));
      expect(sink.calls.single.record, same(record));
      expect(sink.calls.single.config, same(config));
    });

    test('publish works via a LogSink-typed reference', () {
      final captureSink = _CaptureSink();
      final sink = captureSink as LogSink;
      final record = logging.LogRecord(
        logging.Level.INFO,
        'interface call',
        LogDomain.network.loggerName,
      );
      const config = LogConfig(enabled: true);

      sink.publish(record, config);

      expect(captureSink.calls, hasLength(1));
      expect(captureSink.calls.single.record, same(record));
      expect(captureSink.calls.single.config, same(config));
    });
  });
}

final class _CaptureSink implements LogSink {
  final calls = <_PublishedCall>[];

  @override
  void publish(logging.LogRecord record, LogConfig config) {
    calls.add((record: record, config: config));
  }
}
