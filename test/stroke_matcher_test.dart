import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/hanzi/stroke_matcher.dart';

void main() {
  final median = [const Offset(200, 500), const Offset(500, 500), const Offset(800, 500)];

  List<Offset> line(Offset a, Offset b, [int n = 12]) => [for (var i = 0; i <= n; i++) Offset.lerp(a, b, i / n)!];

  test('a close, same-direction stroke matches', () {
    expect(StrokeMatcher.matches(line(const Offset(220, 520), const Offset(780, 490)), median), isTrue);
  });

  test('the reversed direction does not match', () {
    expect(StrokeMatcher.matches(line(const Offset(800, 500), const Offset(200, 500)), median), isFalse);
  });

  test('a stroke in the wrong place does not match', () {
    expect(StrokeMatcher.matches(line(const Offset(200, 900), const Offset(800, 900)), median), isFalse);
  });

  test('a much too short stroke does not match', () {
    expect(StrokeMatcher.matches(line(const Offset(200, 500), const Offset(260, 500)), median), isFalse);
  });

  test('a tap counts only for dots', () {
    final dot = [const Offset(500, 300), const Offset(540, 360)];
    expect(StrokeMatcher.matches([const Offset(515, 330)], dot), isTrue);
    expect(StrokeMatcher.matches([const Offset(500, 500)], median), isFalse);
  });

  test('leniency widens the tolerance', () {
    final off = line(const Offset(200, 760), const Offset(800, 760));
    expect(StrokeMatcher.matches(off, median), isFalse);
    expect(StrokeMatcher.matches(off, median, leniency: 1.6), isTrue);
  });
}
