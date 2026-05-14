import 'log_domain.dart';

/// A log entry with a domain, message, and optional structured data.
final class DomainLogEntry {
  const DomainLogEntry({
    required this.domain,
    required this.message,
    this.data = const {},
    this.customChannel,
  });

  /// The domain associated with this entry.
  final LogDomain domain;

  final String message;

  /// Additional structured data attached to the entry.
  final Map<String, Object?> data;

  final String? customChannel;

  @override
  String toString() => message;
}
