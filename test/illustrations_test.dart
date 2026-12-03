import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _side = 48;
const _minInk = _side * _side * 0.04;

/// Renders [svg] at card size with the app's own SVG parser and counts the visibly inked pixels.
Future<int> _inkedPixels(String svg) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    ..scale(_side / info.size.width, _side / info.size.height)
    ..drawPicture(info.picture);
  final image = await recorder.endRecording().toImage(_side, _side);
  final bytes = (await image.toByteData())!;
  var inked = 0;
  for (var i = 3; i < bytes.lengthInBytes; i += 4) {
    if (bytes.getUint8(i) > 40) inked++;
  }
  image.dispose();
  info.picture.dispose();
  return inked;
}

/// Every drawing in assets/illustrations must load and put visible ink on a small card (an unsupported
/// SVG feature can otherwise fail silently and leave the card blank).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the ink counter tells a blank drawing from a real one', () async {
    const open = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">';
    expect(await _inkedPixels('$open</svg>'), 0);
    expect(await _inkedPixels('$open<circle cx="100" cy="100" r="60" fill="#33B5E5"/></svg>'), greaterThan(_minInk));
    // A rotated group, as some drawings use, still draws.
    expect(
      await _inkedPixels('$open<g transform="rotate(30 100 100)"><rect x="40" y="80" width="120" height="40" fill="#2B3A55"/></g></svg>'),
      greaterThan(_minInk),
    );
  });

  test('every illustration parses and draws something at card size', () async {
    final files = Directory('assets/illustrations').listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    expect(files, isNotEmpty);
    final problems = <String>[];
    for (final f in files) {
      final name = f.uri.pathSegments.last;
      try {
        final inked = await _inkedPixels(f.readAsStringSync());
        if (inked < _minInk) problems.add('$name: almost blank ($inked inked pixels)');
      } catch (e) {
        problems.add('$name: $e');
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
