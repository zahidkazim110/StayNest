import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/core/app_info.dart';

/// Guards the look of the whole app: one font family, one text size scale, one
/// icon size scale and a small set of font weights. A new screen that writes
/// its own number fails here, so the screens keep matching each other.
List<File> _dartFiles() {
  return Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();
}

/// The text between the brackets of every `name(` call, brackets matched.
Iterable<String> _callBodies(String source, RegExp start) sync* {
  for (final match in start.allMatches(source)) {
    var depth = 0;
    for (var i = match.end - 1; i < source.length; i++) {
      final char = source[i];
      if (char == '(') depth++;
      if (char == ')') {
        depth--;
        if (depth == 0) {
          yield source.substring(match.end, i);
          break;
        }
      }
    }
  }
}

void main() {
  test('no text size is written as a number', () {
    final bad = <String>[];
    for (final file in _dartFiles()) {
      if (RegExp(r'fontSize: *[0-9]').hasMatch(file.readAsStringSync())) {
        bad.add(file.path);
      }
    }
    expect(bad, isEmpty, reason: 'Use AppText.* in: ${bad.join(', ')}');
  });

  test('no icon size is written as a number', () {
    final bad = <String>[];
    final start = RegExp(r'\b(?:AppIcon|Icon)\(');
    for (final file in _dartFiles()) {
      for (final body in _callBodies(file.readAsStringSync(), start)) {
        if (RegExp(r'\bsize: *[0-9]').hasMatch(body)) bad.add(file.path);
      }
    }
    expect(bad, isEmpty, reason: 'Use AppIconSize.* in: ${bad.join(', ')}');
  });

  test('only four font weights are used', () {
    final bad = <String>[];
    final forbidden = RegExp(r'FontWeight\.w(100|200|300|800|900)\b');
    for (final file in _dartFiles()) {
      if (forbidden.hasMatch(file.readAsStringSync())) bad.add(file.path);
    }
    expect(bad, isEmpty, reason: 'Use w400, w500, w600 or w700 in: $bad');
  });

  test('the font family is set in the theme only', () {
    final allowed = {
      'lib/core/theme/app_theme.dart',
      'lib/core/theme/app_icons.dart',
    };
    final bad = <String>[];
    for (final file in _dartFiles()) {
      final path = file.path.replaceAll('\\', '/');
      if (allowed.contains(path)) continue;
      if (file.readAsStringSync().contains('fontFamily:')) bad.add(path);
    }
    expect(bad, isEmpty, reason: 'Set the font in AppTheme only: $bad');
  });

  test('no picture icons are bundled any more', () {
    expect(Directory('assets/icons3d').existsSync(), isFalse);
  });

  test('the version in AppInfo matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)', multiLine: true)
        .firstMatch(pubspec);
    expect(match, isNotNull);
    expect(AppInfo.version, match!.group(1));
  });
}
