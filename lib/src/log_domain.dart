/// Log domains used to categorize debug output.
enum LogDomain {
  navigation,
  database,
  state,
  network,
  lifecycle,
  errors,
  custom,
}

/// Formats [LogDomain] values for labels and logger names.
extension LogDomainLabel on LogDomain {
  /// A short label for log output.
  String get label {
    switch (this) {
      case LogDomain.navigation:
        return 'NAV';
      case LogDomain.database:
        return 'DB';
      case LogDomain.state:
        return 'STATE';
      case LogDomain.network:
        return 'NET';
      case LogDomain.lifecycle:
        return 'LIFE';
      case LogDomain.errors:
        return 'ERROR';
      case LogDomain.custom:
        return 'CUSTOM';
    }
  }

  /// The logger namespace for this domain.
  String get loggerName => 'domain_debug_log.$name';
}
