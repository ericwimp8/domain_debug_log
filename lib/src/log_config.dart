import 'log_color.dart';
import 'log_domain.dart';
import 'log_level.dart';
import 'platform/ansi_support.dart';

/// Whether debug assertions are enabled in the current runtime.
bool get domainDebugAssertionsEnabled {
  var enabled = false;
  assert(enabled = true);
  return enabled;
}

/// Configuration for domain-based debug logging.
final class LogConfig {
  /// Creates a logging configuration.
  const LogConfig({
    this.enabled = false,
    this.enabledDomains = allDomains,
    this.minLevel = LogLevel.debug,
    this.colorMode = LogColorMode.auto,
    this.colors = LogColorConfig.defaults,
    this.includeTimestamp = false,
    this.includeStackTrace = true,
  });

  /// Creates a configuration with logging disabled.
  const LogConfig.disabled()
    : enabled = false,
      enabledDomains = allDomains,
      minLevel = LogLevel.debug,
      colorMode = LogColorMode.auto,
      colors = LogColorConfig.defaults,
      includeTimestamp = false,
      includeStackTrace = true;

  /// Creates a development configuration that follows debug assertions.
  factory LogConfig.development({
    Set<LogDomain> enabledDomains = allDomains,
    LogLevel minLevel = LogLevel.debug,
    LogColorMode colorMode = LogColorMode.auto,
    LogColorConfig colors = LogColorConfig.defaults,
    bool includeTimestamp = false,
    bool includeStackTrace = true,
  }) {
    return LogConfig(
      enabled: domainDebugAssertionsEnabled,
      enabledDomains: enabledDomains,
      minLevel: minLevel,
      colorMode: colorMode,
      colors: colors,
      includeTimestamp: includeTimestamp,
      includeStackTrace: includeStackTrace,
    );
  }

  static const allDomains = <LogDomain>{
    LogDomain.navigation,
    LogDomain.database,
    LogDomain.state,
    LogDomain.network,
    LogDomain.lifecycle,
    LogDomain.errors,
    LogDomain.custom,
  };

  final bool enabled;
  final Set<LogDomain> enabledDomains;
  final LogLevel minLevel;
  final LogColorMode colorMode;
  final LogColorConfig colors;
  final bool includeTimestamp;
  final bool includeStackTrace;

  /// Whether ANSI color output is enabled for this configuration.
  bool get colorEnabled {
    switch (colorMode) {
      case LogColorMode.auto:
        return supportsAnsiOutput;
      case LogColorMode.always:
        return true;
      case LogColorMode.never:
        return false;
    }
  }

  /// Returns whether logging is enabled for [domain] at [level].
  bool isEnabled(LogDomain domain, LogLevel level) {
    return enabled &&
        level != LogLevel.off &&
        enabledDomains.contains(domain) &&
        level.loggingLevel >= minLevel.loggingLevel;
  }
}
