import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/core/utils/text_intent.dart';

void main() {
  group('TextIntent.isGreeting', () {
    test('detects whole-word greetings', () {
      expect(TextIntent.isGreeting('hi'), isTrue);
      expect(TextIntent.isGreeting('Hello there'), isTrue);
      expect(TextIntent.isGreeting('hey, find me a hostel'), isTrue);
    });

    test('does not match "hi" inside other words', () {
      expect(TextIntent.isGreeting('which hostel is cheapest'), isFalse);
      expect(TextIntent.isGreeting('find a shared room in this area'), isFalse);
      expect(TextIntent.isGreeting('hostels under 18000'), isFalse);
    });
  });
}
