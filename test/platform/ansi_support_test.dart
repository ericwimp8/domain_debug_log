import 'dart:io' as io;

import 'package:domain_debug_log/src/platform/ansi_support.dart';
import 'package:test/test.dart';

void main() {
  group('supportsAnsiOutput', () {
    test('matches dart:io stdout ANSI support in the Dart VM', () {
      expect(const bool.fromEnvironment('dart.library.io'), isTrue);
      expect(supportsAnsiOutput, io.stdout.supportsAnsiEscapes);
    });
  });
}
