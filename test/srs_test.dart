import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speak_any_language/core/services/srs_service.dart';
import 'package:speak_any_language/core/services/storage_service.dart';
import 'package:speak_any_language/core/utils/day.dart';

void main() {
  late SrsService srs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService().init();
    srs = SrsService(storage).init('zh');
  });

  test('new cards are due tomorrow, not today', () async {
    await srs.addAll(['水', '火']);
    expect(srs.cards.length, 2);
    expect(srs.dueCount, 0);
    expect(srs.cards['水']!.due, Day.today + 1);
  });

  test('adding an existing card keeps its schedule', () async {
    await srs.addAll(['水']);
    await srs.review('水', SrsRating.good);
    final due = srs.cards['水']!.due;
    await srs.addAll(['水']);
    expect(srs.cards['水']!.due, due);
  });

  test('good grows the interval 1 → 3 → ×ease', () async {
    await srs.review('山', SrsRating.good);
    expect(srs.cards['山']!.interval, 1);
    await srs.review('山', SrsRating.good);
    expect(srs.cards['山']!.interval, 3);
    await srs.review('山', SrsRating.good);
    expect(srs.cards['山']!.interval, greaterThanOrEqualTo(7));
  });

  test('again resets the card and lowers ease (min 1.3)', () async {
    await srs.review('人', SrsRating.good);
    await srs.review('人', SrsRating.good);
    for (var i = 0; i < 10; i++) {
      await srs.review('人', SrsRating.again);
    }
    final c = srs.cards['人']!;
    expect(c.interval, 0);
    expect(c.reps, 0);
    expect(c.lapses, 10);
    expect(c.ease, 1.3);
    expect(srs.dueKeys(), contains('人'));
  });

  test('state survives a reload', () async {
    await srs.review('口', SrsRating.easy);
    srs.load('zh');
    expect(srs.cards['口']!.interval, 3);
    srs.load('en');
    expect(srs.cards, isEmpty);
  });
}
