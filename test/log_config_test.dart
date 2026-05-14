import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:domain_debug_log/src/platform/ansi_support.dart';
import 'package:test/test.dart';

void main() {
  group('domainDebugAssertionsEnabled', () {
    test('matches runtime assertion mode', () {
      var assertionsEnabled = false;
      assert(assertionsEnabled = true);

      expect(domainDebugAssertionsEnabled, assertionsEnabled);
    });
  });

  group('LogConfig constructors', () {
    test('default constructor uses documented defaults', () {
      const config = LogConfig();

      expect(config.enabled, isFalse);
      expect(config.enabledDomains, LogConfig.allDomains);
      expect(config.minLevel, LogLevel.debug);
      expect(config.colorMode, LogColorMode.auto);
      expect(config.colors, LogColorConfig.defaults);
      expect(config.includeTimestamp, isFalse);
      expect(config.includeStackTrace, isTrue);
    });

    test('disabled constructor uses disabled defaults', () {
      const config = LogConfig.disabled();

      expect(config.enabled, isFalse);
      expect(config.enabledDomains, LogConfig.allDomains);
      expect(config.minLevel, LogLevel.debug);
      expect(config.colorMode, LogColorMode.auto);
      expect(config.colors, LogColorConfig.defaults);
      expect(config.includeTimestamp, isFalse);
      expect(config.includeStackTrace, isTrue);
    });

    test(
      'development constructor follows assertion mode and keeps overrides',
      () {
        const enabledDomains = {LogDomain.navigation, LogDomain.network};
        const colors = LogColorConfig(
          domainStyles: {
            LogDomain.navigation: LogStyle(
              foreground: LogAnsiColor.brightGreen,
              bold: true,
            ),
          },
        );

        final config = LogConfig.development(
          enabledDomains: enabledDomains,
          minLevel: LogLevel.warning,
          colorMode: LogColorMode.never,
          colors: colors,
          includeTimestamp: true,
          includeStackTrace: false,
        );

        expect(config.enabled, domainDebugAssertionsEnabled);
        expect(config.enabledDomains, enabledDomains);
        expect(config.minLevel, LogLevel.warning);
        expect(config.colorMode, LogColorMode.never);
        expect(config.colors, colors);
        expect(config.includeTimestamp, isTrue);
        expect(config.includeStackTrace, isFalse);
      },
    );
  });

  group('LogConfig.allDomains', () {
    test('contains every declared domain exactly once', () {
      expect(LogConfig.allDomains, LogDomain.values.toSet());
    });
  });

  group('LogConfig.colorEnabled', () {
    final cases = <({LogColorMode mode, bool expected})>[
      (mode: LogColorMode.always, expected: true),
      (mode: LogColorMode.never, expected: false),
    ];

    for (final c in cases) {
      test('${c.mode} resolves to ${c.expected}', () {
        final config = LogConfig(colorMode: c.mode);
        expect(config.colorEnabled, c.expected);
      });
    }

    test('auto follows platform ANSI support', () {
      const config = LogConfig(colorMode: LogColorMode.auto);
      expect(config.colorEnabled, supportsAnsiOutput);
    });
  });

  group('LogConfig.isEnabled', () {
    final cases =
        <
          ({
            String name,
            LogConfig config,
            LogDomain domain,
            LogLevel level,
            bool expected,
          })
        >[
          (
            name:
                'returns true when enabled, domain included, and level meets minimum',
            config: LogConfig(
              enabled: true,
              enabledDomains: {LogDomain.navigation},
              minLevel: LogLevel.info,
            ),
            domain: LogDomain.navigation,
            level: LogLevel.warning,
            expected: true,
          ),
          (
            name: 'returns false when config is disabled',
            config: LogConfig(
              enabled: false,
              enabledDomains: {LogDomain.navigation},
              minLevel: LogLevel.debug,
            ),
            domain: LogDomain.navigation,
            level: LogLevel.debug,
            expected: false,
          ),
          (
            name: 'returns false when level is off',
            config: LogConfig(
              enabled: true,
              enabledDomains: {LogDomain.navigation},
              minLevel: LogLevel.debug,
            ),
            domain: LogDomain.navigation,
            level: LogLevel.off,
            expected: false,
          ),
          (
            name: 'returns false when domain is not enabled',
            config: LogConfig(
              enabled: true,
              enabledDomains: {LogDomain.database},
              minLevel: LogLevel.debug,
            ),
            domain: LogDomain.navigation,
            level: LogLevel.debug,
            expected: false,
          ),
          (
            name: 'returns false when level is below minimum',
            config: LogConfig(
              enabled: true,
              enabledDomains: {LogDomain.navigation},
              minLevel: LogLevel.error,
            ),
            domain: LogDomain.navigation,
            level: LogLevel.warning,
            expected: false,
          ),
        ];

    for (final c in cases) {
      test(c.name, () {
        expect(c.config.isEnabled(c.domain, c.level), c.expected);
      });
    }
  });
}
