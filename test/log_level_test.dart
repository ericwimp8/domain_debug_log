import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:logging/logging.dart' as logging;
import 'package:test/test.dart';

void main() {
  group('LogLevelAdapter.loggingLevel', () {
    final cases = <({String name, LogLevel level, logging.Level expected})>[
      (
        name: 'debug maps to FINE',
        level: LogLevel.debug,
        expected: logging.Level.FINE,
      ),
      (
        name: 'info maps to INFO',
        level: LogLevel.info,
        expected: logging.Level.INFO,
      ),
      (
        name: 'warning maps to WARNING',
        level: LogLevel.warning,
        expected: logging.Level.WARNING,
      ),
      (
        name: 'error maps to SEVERE',
        level: LogLevel.error,
        expected: logging.Level.SEVERE,
      ),
      (
        name: 'critical maps to SHOUT',
        level: LogLevel.critical,
        expected: logging.Level.SHOUT,
      ),
      (
        name: 'off maps to OFF',
        level: LogLevel.off,
        expected: logging.Level.OFF,
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        expect(c.level.loggingLevel, c.expected);
      });
    }
  });

  group('LogLevelAdapter.label', () {
    final cases = <({String name, LogLevel level, String expected})>[
      (name: 'debug label', level: LogLevel.debug, expected: 'DEBUG'),
      (name: 'info label', level: LogLevel.info, expected: 'INFO'),
      (name: 'warning label', level: LogLevel.warning, expected: 'WARN'),
      (name: 'error label', level: LogLevel.error, expected: 'ERROR'),
      (name: 'critical label', level: LogLevel.critical, expected: 'CRITICAL'),
      (name: 'off label', level: LogLevel.off, expected: 'OFF'),
    ];

    for (final c in cases) {
      test(c.name, () {
        expect(c.level.label, c.expected);
      });
    }
  });

  group('logLevelFromLoggingLevel', () {
    final cases = <({String name, logging.Level level, LogLevel expected})>[
      (
        name: 'shout maps to critical',
        level: logging.Level.SHOUT,
        expected: LogLevel.critical,
      ),
      (
        name: 'custom level above shout maps to critical',
        level: logging.Level('ABOVE_SHOUT', logging.Level.SHOUT.value + 1),
        expected: LogLevel.critical,
      ),
      (
        name: 'severe maps to error',
        level: logging.Level.SEVERE,
        expected: LogLevel.error,
      ),
      (
        name: 'custom level between severe and shout maps to error',
        level: logging.Level(
          'BETWEEN_SEVERE_SHOUT',
          logging.Level.SHOUT.value - 1,
        ),
        expected: LogLevel.error,
      ),
      (
        name: 'warning maps to warning',
        level: logging.Level.WARNING,
        expected: LogLevel.warning,
      ),
      (
        name: 'custom level between warning and severe maps to warning',
        level: logging.Level(
          'BETWEEN_WARNING_SEVERE',
          logging.Level.SEVERE.value - 1,
        ),
        expected: LogLevel.warning,
      ),
      (
        name: 'info maps to info',
        level: logging.Level.INFO,
        expected: LogLevel.info,
      ),
      (
        name: 'config maps to debug',
        level: logging.Level.CONFIG,
        expected: LogLevel.debug,
      ),
      (
        name: 'fine maps to debug',
        level: logging.Level.FINE,
        expected: LogLevel.debug,
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        expect(logLevelFromLoggingLevel(c.level), c.expected);
      });
    }
  });
}
