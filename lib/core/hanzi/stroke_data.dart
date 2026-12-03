import 'dart:convert';
import 'dart:ui';

/// Stroke geometry of one character (Make Me a Hanzi data, Arphic Public License).
///
/// Coordinates are in a 1024-unit em box with the y axis pointing down
/// (the source data is y-up with baseline 900; we flip on load: y' = 900 − y).
class StrokeData {
  StrokeData._(this.strokes, this.medians, this.medianPaths, this.medianLengths);

  factory StrokeData.fromJson(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final strokes = [for (final d in (j['strokes'] as List)) SvgPath.parse(d as String)];
    final medians = [
      for (final m in (j['medians'] as List)) [for (final p in (m as List)) Offset(((p as List)[0] as num).toDouble(), 900 - (p[1] as num).toDouble())],
    ];
    final paths = <Path>[];
    final lengths = <double>[];
    for (final m in medians) {
      final path = Path();
      if (m.isNotEmpty) {
        path.moveTo(m.first.dx, m.first.dy);
        for (final p in m.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
      }
      paths.add(path);
      var len = 0.0;
      for (var i = 1; i < m.length; i++) {
        len += (m[i] - m[i - 1]).distance;
      }
      lengths.add(len);
    }
    return StrokeData._(strokes, medians, paths, lengths);
  }

  static const em = 1024.0;

  final List<Path> strokes;
  final List<List<Offset>> medians;
  final List<Path> medianPaths;
  final List<double> medianLengths;

  int get count => strokes.length;
}

/// Minimal parser for absolute SVG path commands (M, L, Q, C, Z) with y-flip.
abstract final class SvgPath {
  static final _token = RegExp(r'[MLQCZmlqcz]|-?\d*\.?\d+(?:[eE][-+]?\d+)?');

  static Path parse(String d, {double flipY = 900}) {
    final tokens = _token.allMatches(d).map((m) => m.group(0)!).toList();
    final path = Path();
    var i = 0;
    var cmd = 'M';
    double x() => double.parse(tokens[i++]);
    double y() => flipY - double.parse(tokens[i++]);
    while (i < tokens.length) {
      final t = tokens[i];
      if (RegExp(r'^[A-Za-z]$').hasMatch(t)) {
        cmd = t.toUpperCase();
        i++;
        if (cmd == 'Z') {
          path.close();
          continue;
        }
      }
      if (i >= tokens.length) break;
      switch (cmd) {
        case 'M':
          path.moveTo(x(), y());
          cmd = 'L';
        case 'L':
          path.lineTo(x(), y());
        case 'Q':
          final x1 = x(), y1 = y(), x2 = x(), y2 = y();
          path.quadraticBezierTo(x1, y1, x2, y2);
        case 'C':
          final x1 = x(), y1 = y(), x2 = x(), y2 = y(), x3 = x(), y3 = y();
          path.cubicTo(x1, y1, x2, y2, x3, y3);
        default:
          i++;
      }
    }
    return path;
  }
}
