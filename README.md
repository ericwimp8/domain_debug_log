# domain_debug_log

Domain-scoped debug logging for Dart and Flutter apps.

This package is primarily maintained for the Eric Wimp app-generation
ecosystem. It is also usable as a small standalone logging helper, and anyone
who finds it useful is welcome to use it.

Use it when you want logs to stay in the codebase but only emit for the task
you are debugging, such as navigation, database, state, network, lifecycle,
errors, or a custom channel.

## Features

- Global logging toggle
- Per-domain filtering
- Minimum-level filtering
- Lazy data builders
- DevTools-friendly default output via `dart:developer.log`
- Optional colored console output
- Optional colored `dart:developer.log` output
- Opt-in timestamps
- Development-only config that disables itself when assertions are off
- Sink and formatter boundaries for custom output

## Usage

```dart
import 'package:domain_debug_log/domain_debug_log.dart';

void main() {
  DomainLog.configure(
    LogConfig.development(
      enabledDomains: {
        LogDomain.navigation,
        LogDomain.database,
        LogDomain.state,
        LogDomain.errors,
      },
      colorMode: LogColorMode.always,
    ),
    sinks: [DeveloperLogSink(preserveAnsiColor: true)],
  );

  DomainLog.navigation(
    'route pushed',
    data: {'route': '/bookings/42'},
  );

  DomainLog.database(
    'query completed',
    lazyData: () => {'table': 'bookings', 'rows': 12},
  );

  DomainLog.errors(
    'save failed',
    error: StateError('offline'),
  );
}
```

## Domains

```dart
LogDomain.navigation
LogDomain.database
LogDomain.state
LogDomain.network
LogDomain.lifecycle
LogDomain.errors
LogDomain.custom
```

Custom channels let a project add a temporary or app-specific label without
expanding the core enum:

```dart
DomainLog.custom('sync', 'worker started');
```

## Production Behavior

`LogConfig.development()` enables logging only when Dart assertions are enabled.
That makes it suitable for local investigation without shipping logs by
accident in ordinary release builds.

For explicit control, use `LogConfig(...)` directly.

## Output Sinks

The default sink is `DeveloperLogSink`, which forwards formatted records to
`dart:developer.log` with the original record time, sequence number, level,
error, and stack trace. By default it leaves the developer log `name` empty so
the formatted domain prefix, such as `[STATE]`, is the only visible source
label. Pass `includeLoggerName: true` if a structured logger name is needed for
tooling.

Use `ConsoleLogSink` only when stdout output is explicitly desired, such as a
command-line tool or a focused test:

```dart
DomainLog.configure(
  const LogConfig(enabled: true),
  sinks: [ConsoleLogSink()],
);
```

Timestamps are omitted by default. Enable them when needed:

```dart
DomainLog.configure(
  LogConfig.development(includeTimestamp: true),
);
```

## LLM Usage

For LLM workflows, see `doc/codex/skills/domain-debug-log/SKILL.md` for a short
usage guide that avoids needing to inspect the package source.
