## 0.1.0

- Added domain-scoped logging for navigation, database, state, network,
  lifecycle, errors, and custom channels.
- Added global, per-domain, and minimum-level filtering.
- Added ANSI color configuration with automatic, always-on, and disabled modes.
- Added `DeveloperLogSink` as the default `dart:developer.log` output path.
- Added optional console sink, formatter, lazy data builders, and
  development-only configuration defaults.
- Made timestamps opt-in and omitted debug-level labels from formatted output.
- Added opt-in ANSI preservation for `DeveloperLogSink`.
- Made `DeveloperLogSink` hide the developer log name by default because the
  formatted domain prefix already identifies the log source.
