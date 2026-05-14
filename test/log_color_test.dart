import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:test/test.dart';

void main() {
  group('LogColorMode.values', () {
    test('contains expected modes in declaration order', () {
      expect(LogColorMode.values, [
        LogColorMode.auto,
        LogColorMode.always,
        LogColorMode.never,
      ]);
    });
  });

  group('LogAnsiColor.code', () {
    final cases = <({LogAnsiColor color, int code})>[
      (color: LogAnsiColor.black, code: 30),
      (color: LogAnsiColor.red, code: 31),
      (color: LogAnsiColor.green, code: 32),
      (color: LogAnsiColor.yellow, code: 33),
      (color: LogAnsiColor.blue, code: 34),
      (color: LogAnsiColor.magenta, code: 35),
      (color: LogAnsiColor.cyan, code: 36),
      (color: LogAnsiColor.white, code: 37),
      (color: LogAnsiColor.brightBlack, code: 90),
      (color: LogAnsiColor.brightRed, code: 91),
      (color: LogAnsiColor.brightGreen, code: 92),
      (color: LogAnsiColor.brightYellow, code: 93),
      (color: LogAnsiColor.brightBlue, code: 94),
      (color: LogAnsiColor.brightMagenta, code: 95),
      (color: LogAnsiColor.brightCyan, code: 96),
      (color: LogAnsiColor.brightWhite, code: 97),
    ];

    for (final c in cases) {
      test('${c.color} exposes ANSI code ${c.code}', () {
        expect(c.color.code, c.code);
      });
    }
  });

  group('LogStyle.apply', () {
    test('returns input unchanged when color output is disabled', () {
      const style = LogStyle(foreground: LogAnsiColor.brightRed, bold: true);
      expect(style.apply('hello', colorEnabled: false), 'hello');
    });

    test('returns input unchanged when style has no codes', () {
      const style = LogStyle();
      expect(style.apply('hello', colorEnabled: true), 'hello');
    });

    final cases = <({LogStyle style, String expected})>[
      (
        style: LogStyle(foreground: LogAnsiColor.brightCyan),
        expected: '\x1B[96mhello\x1B[0m',
      ),
      (style: LogStyle(bold: true), expected: '\x1B[1mhello\x1B[0m'),
      (
        style: LogStyle(foreground: LogAnsiColor.brightRed, bold: true),
        expected: '\x1B[1;91mhello\x1B[0m',
      ),
    ];

    for (final c in cases) {
      test('${c.style} wraps text with expected ANSI sequence', () {
        expect(c.style.apply('hello', colorEnabled: true), c.expected);
      });
    }
  });

  group('LogColorConfig', () {
    test('defaultDomainStyles includes expected style per domain', () {
      final cases = <({LogDomain domain, LogAnsiColor foreground, bool bold})>[
        (
          domain: LogDomain.navigation,
          foreground: LogAnsiColor.brightCyan,
          bold: false,
        ),
        (
          domain: LogDomain.database,
          foreground: LogAnsiColor.brightBlue,
          bold: false,
        ),
        (
          domain: LogDomain.state,
          foreground: LogAnsiColor.brightMagenta,
          bold: false,
        ),
        (
          domain: LogDomain.network,
          foreground: LogAnsiColor.brightGreen,
          bold: false,
        ),
        (
          domain: LogDomain.lifecycle,
          foreground: LogAnsiColor.brightYellow,
          bold: false,
        ),
        (
          domain: LogDomain.errors,
          foreground: LogAnsiColor.brightRed,
          bold: true,
        ),
        (
          domain: LogDomain.custom,
          foreground: LogAnsiColor.brightWhite,
          bold: false,
        ),
      ];

      for (final c in cases) {
        final style = LogColorConfig.defaultDomainStyles[c.domain];
        expect(style, isNotNull);
        expect(style!.foreground, c.foreground);
        expect(style.bold, c.bold);
      }
    });

    test('styleFor returns fallback unstyled value when domain missing', () {
      const config = LogColorConfig(
        domainStyles: {LogDomain.navigation: LogStyle()},
      );
      final style = config.styleFor(LogDomain.database);
      expect(style.foreground, isNull);
      expect(style.bold, isFalse);
    });

    test('defaults uses default domain styles', () {
      for (final domain in LogDomain.values) {
        final fromDefaults = LogColorConfig.defaults.styleFor(domain);
        final fromDefaultMap = LogColorConfig.defaultDomainStyles[domain];
        expect(fromDefaultMap, isNotNull);
        expect(fromDefaults.foreground, fromDefaultMap!.foreground);
        expect(fromDefaults.bold, fromDefaultMap.bold);
      }
    });
  });
}
