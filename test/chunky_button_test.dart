import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/widgets/chunky_button.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('a non-expanding button sizes to its label and can be tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(ChunkyButton(label: 'Go learn', onPressed: () => taps++, expand: false)));
    final size = tester.getSize(find.byType(ChunkyButton));
    expect(size.width, greaterThan(60), reason: 'it used to collapse to zero width');
    expect(size.width, lessThan(400));
    expect(size.height, 54 + 5);
    await tester.tap(find.text('Go learn'));
    expect(taps, 1);
  });

  testWidgets('a non-expanding button also works inside a Row', (tester) async {
    await tester.pumpWidget(
      host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Written 0 of 50'),
            ChunkyButton(label: 'Write', icon: Icons.draw_rounded, onPressed: () {}, expand: false, height: 44),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ChunkyButton)).width, greaterThan(60));
  });

  testWidgets('an expanding button fills the width', (tester) async {
    await tester.pumpWidget(host(ChunkyButton(label: 'Continue', onPressed: () {})));
    expect(tester.getSize(find.byType(ChunkyButton)).width, 800);
  });

  testWidgets('four rating buttons on a phone-width row show their whole labels', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const labels = ['Again', 'Hard', 'Good', 'Easy'];
    await tester.pumpWidget(
      host(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final l in labels)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChunkyButton(label: l, onPressed: () {}, height: 52, padding: 6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    for (final l in labels) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(l));
      expect(paragraph.didExceedMaxLines, isFalse, reason: '"$l" was cut off');
      final label = tester.getRect(find.text(l));
      final button = tester.getRect(find.ancestor(of: find.text(l), matching: find.byType(ChunkyButton)));
      expect(button.contains(label.topLeft) && button.contains(label.bottomRight - const Offset(0.01, 0.01)), isTrue, reason: '"$l" spills out of its button');
    }
  });
}
