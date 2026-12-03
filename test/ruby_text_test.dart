import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/models/content_models.dart';
import 'package:speak_any_language/core/widgets/ruby_text.dart';

void main() {
  testWidgets('punctuation stays with the word before it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RubyText(
            tokens: [Token('你好', 'nǐ hǎo'), Token('！', ''), Token('我', 'wǒ'), Token('很好', 'hěn hǎo'), Token('。', '')],
            showPinyin: true,
            toneColors: false,
          ),
        ),
      ),
    );
    final wrap = tester.widget<Wrap>(find.byType(Wrap));
    expect(wrap.children, hasLength(3), reason: '你好！ | 我 | 很好。');
    expect(find.text('！'), findsOneWidget);
    expect(find.text('hǎo'), findsNWidgets(2));
  });
}
