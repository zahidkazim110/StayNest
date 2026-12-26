import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

double _width(String family, {FontWeight weight = FontWeight.w400}) {
  final painter = TextPainter(
    text: TextSpan(
      text: '1.4 km from campus 7 beds free',
      style: TextStyle(fontFamily: family, fontSize: 12, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('probe: do loaded fonts change text width?', () async {
    // ignore: avoid_print
    print('PROBE before: Roboto=${_width('Roboto')} NoFamily=${_width('Nope')} Ahem=${_width('Ahem')}');
    final loader = FontLoader('Roboto');
    final bytes = File('test/fonts/Roboto-Regular.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
    // ignore: avoid_print
    print('PROBE after: Roboto=${_width('Roboto')} Roboto-bold=${_width('Roboto', weight: FontWeight.w700)}');
    final other = FontLoader('RobotoProbe');
    other.addFont(Future.value(ByteData.sublistView(bytes)));
    await other.load();
    // ignore: avoid_print
    print('PROBE other family: RobotoProbe=${_width('RobotoProbe')}');
  });
}
