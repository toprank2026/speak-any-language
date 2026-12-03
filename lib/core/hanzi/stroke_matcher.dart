import 'dart:math';
import 'dart:ui';

/// Decides whether a hand-drawn stroke matches the expected stroke median.
/// All points are in glyph space (1024 units, y down).
abstract final class StrokeMatcher {
  static bool matches(List<Offset> drawn, List<Offset> median, {double leniency = 1.0}) {
    if (median.isEmpty) return false;
    final medianLen = _length(median);
    if (drawn.length < 2) {
      // A tap only counts for very short strokes (dots).
      return drawn.isNotEmpty && medianLen < 160 && (drawn.first - _centroid(median)).distance < 170 * leniency;
    }
    final drawnLen = _length(drawn);
    final ratio = drawnLen / max(medianLen, 1);
    if (ratio < 0.35 / leniency || ratio > 2.6 * leniency) return false;

    final a = _resample(drawn, 16);
    final b = _resample(median, 16);
    if ((a.first - b.first).distance > 260 * leniency) return false;
    if ((a.last - b.last).distance > 260 * leniency) return false;

    var sum = 0.0;
    for (var i = 0; i < a.length; i++) {
      sum += (a[i] - b[i]).distance;
    }
    if (sum / a.length > 190 * leniency) return false;

    final da = a.last - a.first;
    final db = b.last - b.first;
    if (da.distance > 30 && db.distance > 30) {
      final cos = (da.dx * db.dx + da.dy * db.dy) / (da.distance * db.distance);
      if (cos < 0.2) return false;
    }
    return true;
  }

  static double _length(List<Offset> pts) {
    var l = 0.0;
    for (var i = 1; i < pts.length; i++) {
      l += (pts[i] - pts[i - 1]).distance;
    }
    return l;
  }

  static Offset _centroid(List<Offset> pts) => pts.reduce((a, b) => a + b) / pts.length.toDouble();

  static List<Offset> _resample(List<Offset> pts, int n) {
    final total = _length(pts);
    if (total == 0) return List.filled(n, pts.first);
    final step = total / (n - 1);
    final out = <Offset>[pts.first];
    var acc = 0.0;
    var prev = pts.first;
    var i = 1;
    while (i < pts.length && out.length < n) {
      final cur = pts[i];
      final seg = (cur - prev).distance;
      if (acc + seg >= step && seg > 0) {
        final t = (step - acc) / seg;
        final p = Offset.lerp(prev, cur, t)!;
        out.add(p);
        prev = p;
        acc = 0;
      } else {
        acc += seg;
        prev = cur;
        i++;
      }
    }
    while (out.length < n) {
      out.add(pts.last);
    }
    return out;
  }
}
