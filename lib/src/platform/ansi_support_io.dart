import 'dart:io' as io;

bool get supportsAnsiOutput => io.stdout.supportsAnsiEscapes;
