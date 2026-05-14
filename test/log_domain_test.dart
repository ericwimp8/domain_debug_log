import 'package:domain_debug_log/domain_debug_log.dart';
import 'package:test/test.dart';

void main() {
  group('LogDomain.values', () {
    test('contains expected domains in declaration order', () {
      expect(LogDomain.values, [
        LogDomain.navigation,
        LogDomain.database,
        LogDomain.state,
        LogDomain.network,
        LogDomain.lifecycle,
        LogDomain.errors,
        LogDomain.custom,
      ]);
    });
  });

  group('LogDomainLabel', () {
    final cases = <({LogDomain domain, String label, String loggerName})>[
      (
        domain: LogDomain.navigation,
        label: 'NAV',
        loggerName: 'domain_debug_log.navigation',
      ),
      (
        domain: LogDomain.database,
        label: 'DB',
        loggerName: 'domain_debug_log.database',
      ),
      (
        domain: LogDomain.state,
        label: 'STATE',
        loggerName: 'domain_debug_log.state',
      ),
      (
        domain: LogDomain.network,
        label: 'NET',
        loggerName: 'domain_debug_log.network',
      ),
      (
        domain: LogDomain.lifecycle,
        label: 'LIFE',
        loggerName: 'domain_debug_log.lifecycle',
      ),
      (
        domain: LogDomain.errors,
        label: 'ERROR',
        loggerName: 'domain_debug_log.errors',
      ),
      (
        domain: LogDomain.custom,
        label: 'CUSTOM',
        loggerName: 'domain_debug_log.custom',
      ),
    ];

    for (final c in cases) {
      test('${c.domain} exposes expected label and logger name', () {
        expect(c.domain.label, c.label);
        expect(c.domain.loggerName, c.loggerName);
      });
    }
  });
}
