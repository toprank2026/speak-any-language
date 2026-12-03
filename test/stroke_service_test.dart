import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:speak_any_language/core/languages/language_registry.dart';
import 'package:speak_any_language/core/services/content_service.dart';
import 'package:speak_any_language/core/services/stroke_service.dart';

/// loadAll must return one entry per char, including when every char is already cached
/// (cached loads are SynchronousFutures, which Future.wait silently drops).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StrokeService strokes;

  setUpAll(() async {
    LangContext.ui = 'en';
    Get.reset();
    Get.put(await ContentService(const AssetContentSource()).init('zh'));
    strokes = Get.put(StrokeService());
  });

  test('loadAll keeps order and length, cold and cached', () async {
    final chars = ['你', '', '好'];
    final cold = await strokes.loadAll(chars);
    expect(cold.length, 3);
    expect(cold[0], isNotNull);
    expect(cold[1], isNull);
    expect(cold[2], isNotNull);

    final warm = await strokes.loadAll(chars);
    expect(warm.length, 3);
    expect(warm[0]!.count, cold[0]!.count);
    expect(warm[2]!.count, cold[2]!.count);
  });
}
