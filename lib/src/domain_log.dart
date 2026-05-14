import 'dart:async';

import 'package:logging/logging.dart';

import 'developer_log_sink.dart';
import 'domain_log_entry.dart';
import 'log_config.dart';
import 'log_domain.dart';
import 'log_level.dart';
import 'log_sink.dart';

/// Builds extra log data lazily when a log call is emitted.
typedef LogDataBuilder = Map<String, Object?> Function();

/// Static helpers for recording domain-scoped log entries.
final class DomainLog {
  DomainLog._();

  static LogConfig _config = const LogConfig.disabled();
  static List<LogSink> _sinks = <LogSink>[DeveloperLogSink()];
  static final List<StreamSubscription<LogRecord>> _subscriptions = [];

  /// Sets the active logging configuration and sinks.
  static void configure(LogConfig config, {List<LogSink>? sinks}) {
    _cancelSubscriptions();
    _config = config;
    _sinks = sinks ?? <LogSink>[DeveloperLogSink()];
    hierarchicalLoggingEnabled = true;

    for (final domain in LogDomain.values) {
      final logger = Logger(domain.loggerName);
      logger.level = config.enabledDomains.contains(domain) && config.enabled
          ? config.minLevel.loggingLevel
          : Level.OFF;
      _subscriptions.add(logger.onRecord.listen(_publish));
    }
  }

  /// Restores the default disabled configuration and sink.
  static void reset() {
    _cancelSubscriptions();
    _config = const LogConfig.disabled();
    _sinks = <LogSink>[DeveloperLogSink()];
    hierarchicalLoggingEnabled = true;

    for (final domain in LogDomain.values) {
      Logger(domain.loggerName).level = null;
    }
  }

  /// Logs a navigation message.
  static void navigation(
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.navigation,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a database message.
  static void database(
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.database,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a state message.
  static void state(
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.state,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a network message.
  static void network(
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.network,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a lifecycle message.
  static void lifecycle(
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.lifecycle,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs an error message.
  static void errors(
    String message, {
    LogLevel level = LogLevel.error,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.errors,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a message for a custom channel.
  static void custom(
    String channel,
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogDomain.custom,
      message,
      level: level,
      data: data,
      lazyData: lazyData,
      error: error,
      stackTrace: stackTrace,
      customChannel: channel,
    );
  }

  /// Logs a message for the given domain.
  static void log(
    LogDomain domain,
    String message, {
    LogLevel level = LogLevel.debug,
    Map<String, Object?> data = const {},
    LogDataBuilder? lazyData,
    Object? error,
    StackTrace? stackTrace,
    String? customChannel,
  }) {
    if (!_config.isEnabled(domain, level)) {
      return;
    }

    Logger(domain.loggerName).log(
      level.loggingLevel,
      () => DomainLogEntry(
        domain: domain,
        message: message,
        data: _mergeData(data, lazyData),
        customChannel: customChannel,
      ),
      error,
      stackTrace,
    );
  }

  static Map<String, Object?> _mergeData(
    Map<String, Object?> data,
    LogDataBuilder? lazyData,
  ) {
    if (lazyData == null) {
      return data;
    }

    if (data.isEmpty) {
      return lazyData();
    }

    return <String, Object?>{...data, ...lazyData()};
  }

  static void _publish(LogRecord record) {
    for (final sink in _sinks) {
      sink.publish(record, _config);
    }
  }

  static void _cancelSubscriptions() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }
}
