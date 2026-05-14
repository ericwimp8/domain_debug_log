import 'package:domain_debug_log/domain_debug_log.dart';

void main() {
  DomainLog.configure(
    const LogConfig(
      enabled: true,
      enabledDomains: {
        LogDomain.navigation,
        LogDomain.database,
        LogDomain.errors,
        LogDomain.custom,
      },
      colorMode: LogColorMode.always,
    ),
  );

  DomainLog.navigation('route pushed', data: {'route': '/dashboard'});
  DomainLog.database('query completed', lazyData: () => {'rows': 24});
  DomainLog.errors('save failed', error: StateError('offline'));
  DomainLog.custom('sync', 'worker started');
}
