import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:test/test.dart';

void main() {
  group('DomainLogEntry constructor', () {
    test('assigns required fields and defaults optional values', () {
      const entry = DomainLogEntry(
        domain: LogDomain.navigation,
        message: 'navigated to details',
      );

      expect(entry.domain, LogDomain.navigation);
      expect(entry.message, 'navigated to details');
      expect(entry.data, isEmpty);
      expect(entry.customChannel, isNull);
    });

    test('preserves provided customChannel and data map', () {
      final data = <String, Object?>{
        'route': '/details',
        'count': 2,
        'isReturning': false,
        'nullableValue': null,
      };

      final entry = DomainLogEntry(
        domain: LogDomain.custom,
        message: 'custom route event',
        data: data,
        customChannel: 'nav.custom',
      );

      expect(entry.domain, LogDomain.custom);
      expect(entry.message, 'custom route event');
      expect(entry.customChannel, 'nav.custom');
      expect(entry.data, same(data));
      expect(entry.data, {
        'route': '/details',
        'count': 2,
        'isReturning': false,
        'nullableValue': null,
      });
    });
  });

  group('DomainLogEntry.toString', () {
    final cases = <({String message})>[
      (message: 'plain message'),
      (message: ''),
      (message: 'message with punctuation: [ok]'),
    ];

    for (final c in cases) {
      test('returns message "${c.message}"', () {
        final entry = DomainLogEntry(
          domain: LogDomain.errors,
          message: c.message,
        );

        expect(entry.toString(), c.message);
      });
    }
  });
}
