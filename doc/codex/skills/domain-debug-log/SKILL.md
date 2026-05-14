---
name: domain-debug-log
description: Use when working with this logging package: adding domain_debug_log to an app, configuring it, changing logger usage, or updating debug logging behavior.
---

# Domain Debug Log

Use this skill when updating, changing, or using `domain_debug_log` in an app.

## Configure

Configure once at app startup before app state is created:

```dart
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
```

`LogConfig.development()` logs only when Dart assertions are enabled. Timestamps
are off by default; set `includeTimestamp: true` only when event ordering needs
debugging.

## Domains

- `DomainLog.navigation(...)`: route changes, shell navigation, deep links.
- `DomainLog.database(...)`: repository reads/writes, seed/open events.
- `DomainLog.state(...)`: view-model state transitions and selected values.
- `DomainLog.errors(...)`: caught errors with `error` and `stackTrace`.

Use `data` or `lazyData` for variable details. Keep messages short and stable.

## State Shape

Prefer a Signals-like shape:

```dart
DomainLog.state(
  'state updated: [BookingViewModel.selectedResource] => room_sunlight',
);
```

For large or sensitive values, log counts, ids, booleans, or redacted lengths.

## Avoid

- Do not use `print`, `debugPrint`, or Signals observers for app logging.
- Do not log full model lists or private data.
- Do not enable every domain unless the app needs them.
- Do not add timestamps unless diagnosing event ordering.
