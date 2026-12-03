// Renders the launcher-icon PNGs from the mascot SVG with Flutter's own renderer.
//
//   flutter test tool/render_icons_test.dart
//   dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/art/illustration_factory.dart';

String _inner(String svg) => svg.substring(svg.indexOf('>') + 1, svg.lastIndexOf('</svg>'));

Future<void> _render(String svg, int size, String path) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..scale(size / info.size.width, size / info.size.height);
  canvas.drawPicture(info.picture);
  final image = await recorder.endRecording().toImage(size, size);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  info.picture.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('render launcher icons', () async {
    final mascot = _inner(BrandArt.mascot());
    // Legacy icon (Android < 8): sky tile, sun, mascot.
    final full =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">'
        '<rect width="200" height="200" rx="44" fill="#33B5E5"/>'
        '<circle cx="160" cy="42" r="25" fill="#FFFFFF" opacity="0.3"/>'
        '<circle cx="160" cy="42" r="17" fill="#FFC93C"/>'
        '<g transform="translate(22 19) scale(0.78)">$mascot</g>'
        '</svg>';
    // Adaptive-icon foreground (the generator adds a 16 % inset for the safe zone), transparent background.
    final foreground =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">'
        '<g transform="translate(15 13) scale(0.85)">$mascot</g>'
        '</svg>';
    await _render(full, 1024, 'assets/brand/icon_full.png');
    await _render(foreground, 1024, 'assets/brand/icon_foreground.png');
    expect(File('assets/brand/icon_full.png').lengthSync(), greaterThan(1000));
  });
}
