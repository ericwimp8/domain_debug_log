import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

void main() {
  group('LogLevelAdapter.loggingLevel', () {
    final cases = <({LogLevel level, logging.Level expected})>[
      (level: LogLevel.debug, expected: logging.Level.FINE),
      (level: LogLevel.info, expected: logging.Level.INFO),
      (level: LogLevel.warning, expected: logging.Level.WARNING),
      (level: LogLevel.error, expected: logging.Level.SEVERE),
      (level: LogLevel.critical, expected: logging.Level.SHOUT),
      (level: LogLevel.off, expected: logging.Level.OFF),
    ];

    for (final c in cases) {
      test('${c.level} maps to ${c.expected.name}', () {
        expect(c.level.loggingLevel, c.expected);
      });
    }
  });

  group('LogLevelAdapter.label', () {
    final cases = <({LogLevel level, String expected})>[
      (level: LogLevel.debug, expected: 'DEBUG'),
      (level: LogLevel.info, expected: 'INFO'),
      (level: LogLevel.warning, expected: 'WARN'),
      (level: LogLevel.error, expected: 'ERROR'),
      (level: LogLevel.critical, expected: 'CRITICAL'),
      (level: LogLevel.off, expected: 'OFF'),
    ];

    for (final c in cases) {
      test('${c.level} label is ${c.expected}', () {
        expect(c.level.label, c.expected);
      });
    }
  });

  group('logLevelFromLoggingLevel', () {
    final cases = <({logging.Level level, LogLevel expected})>[
      (level: logging.Level.OFF, expected: LogLevel.critical),
      (level: logging.Level.SHOUT, expected: LogLevel.critical),
      (level: logging.Level.SEVERE, expected: LogLevel.error),
      (level: logging.Level.WARNING, expected: LogLevel.warning),
      (level: logging.Level.INFO, expected: LogLevel.info),
      (
        level: const logging.Level('INFO_MINUS_ONE', 799),
        expected: LogLevel.debug,
      ),
      (level: logging.Level.FINE, expected: LogLevel.debug),
      (level: logging.Level.ALL, expected: LogLevel.debug),
    ];

    for (final c in cases) {
      test('${c.level.name} resolves to ${c.expected}', () {
        expect(logLevelFromLoggingLevel(c.level), c.expected);
      });
    }
  });
}
