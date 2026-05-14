import 'log_domain.dart';

/// Controls when ANSI color codes are emitted.
enum LogColorMode { auto, always, never }

/// An ANSI foreground color.
enum LogAnsiColor {
  black(30),
  red(31),
  green(32),
  yellow(33),
  blue(34),
  magenta(35),
  cyan(36),
  white(37),
  brightBlack(90),
  brightRed(91),
  brightGreen(92),
  brightYellow(93),
  brightBlue(94),
  brightMagenta(95),
  brightCyan(96),
  brightWhite(97);

  const LogAnsiColor(this.code);

  final int code;
}

/// Applies color and bold styling to a log message.
final class LogStyle {
  const LogStyle({this.foreground, this.bold = false});

  final LogAnsiColor? foreground;

  final bool bold;

  /// Applies this style to [value] when [colorEnabled] is true.
  String apply(String value, {required bool colorEnabled}) {
    if (!colorEnabled || (foreground == null && !bold)) {
      return value;
    }

    final codes = <String>[
      if (bold) '1',
      if (foreground case final color?) '${color.code}',
    ];

    return '\x1B[${codes.join(';')}m$value\x1B[0m';
  }
}

/// Color configuration for log domains.
final class LogColorConfig {
  const LogColorConfig({this.domainStyles = defaultDomainStyles});

  /// Default styles for each log domain.
  static const defaultDomainStyles = <LogDomain, LogStyle>{
    LogDomain.navigation: LogStyle(foreground: LogAnsiColor.brightCyan),
    LogDomain.database: LogStyle(foreground: LogAnsiColor.brightBlue),
    LogDomain.state: LogStyle(foreground: LogAnsiColor.brightMagenta),
    LogDomain.network: LogStyle(foreground: LogAnsiColor.brightGreen),
    LogDomain.lifecycle: LogStyle(foreground: LogAnsiColor.brightYellow),
    LogDomain.errors: LogStyle(foreground: LogAnsiColor.brightRed, bold: true),
    LogDomain.custom: LogStyle(foreground: LogAnsiColor.brightWhite),
  };

  static const defaults = LogColorConfig();

  final Map<LogDomain, LogStyle> domainStyles;

  /// Returns the style for [domain], or an unstyled value when none is set.
  LogStyle styleFor(LogDomain domain) {
    return domainStyles[domain] ?? const LogStyle();
  }
}
