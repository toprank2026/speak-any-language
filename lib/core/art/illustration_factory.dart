import 'dart:math';

import '../models/content_models.dart';

/// Builds SVG on the fly for words whose picture is data-driven (colors, numbers, clocks,
/// calendars). Same flat style and palette as the hand-made library.
abstract final class IllustrationFactory {
  static const _ink = '#1F2A44';
  static const _palette = ['#33B5E5', '#FFC93C', '#4CC06E', '#FF8A3D', '#FF5A5F', '#8E7CF0', '#20C5B5', '#FF8FB1', '#A9744F', '#1E8FC0'];
  static const _shadow = '<ellipse cx="100" cy="184" rx="56" ry="7" fill="#1F2A44" opacity="0.1"/>';

  static String? build(ArtSpec art) => switch (art.type) {
    ArtType.color => color(art.color ?? '#33B5E5'),
    ArtType.number => number(art.value),
    ArtType.clock => clock(art.hour, art.minute),
    ArtType.weekday => weekday(art.value),
    ArtType.month => month(art.value),
    _ => null,
  };

  static String _svg(String body) => '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">$body</svg>';

  static double _luminance(String hex) {
    final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16) ?? 0;
    final r = (v >> 16) & 0xFF, g = (v >> 8) & 0xFF, b = v & 0xFF;
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255;
  }

  /// A paint splash in [hex].
  static String color(String hex) {
    final light = _luminance(hex) > 0.82;
    final outline = light ? ' stroke="#C9CED6" stroke-width="4"' : '';
    return _svg(
      '$_shadow'
      '<path d="M100 28 C142 24 174 58 170 98 C167 134 148 162 110 168 C70 174 32 150 30 110 C28 68 58 32 100 28 Z" fill="$hex"$outline/>'
      '<circle cx="164" cy="152" r="10" fill="$hex"$outline/>'
      '<circle cx="40" cy="52" r="7" fill="$hex"$outline/>'
      '<circle cx="176" cy="66" r="5" fill="$hex"$outline/>'
      '<path d="M66 70 C76 56 94 50 110 52" stroke="${light ? '#C9CED6' : '#FFFFFF'}" stroke-width="9" stroke-linecap="round" fill="none" opacity="0.5"/>',
    );
  }

  /// Colored dots for 1–10, a ring for 0, a badge (numeral drawn by Flutter) above 10.
  static String number(int n) {
    if (n <= 0) {
      return _svg('$_shadow<circle cx="100" cy="100" r="58" fill="none" stroke="$_ink" stroke-width="12" stroke-dasharray="18 14" stroke-linecap="round"/>');
    }
    if (n > 10) {
      return _svg(
        '$_shadow<circle cx="100" cy="100" r="74" fill="#FFC93C"/><circle cx="100" cy="100" r="60" fill="#FFFFFF" opacity="0.55"/>'
        '<circle cx="46" cy="40" r="8" fill="#33B5E5"/><circle cx="160" cy="44" r="6" fill="#FF8A3D"/><circle cx="156" cy="164" r="7" fill="#4CC06E"/>',
      );
    }
    final cols = n <= 3 ? n : (n == 4 ? 2 : (n <= 6 ? 3 : 5));
    final rows = (n / cols).ceil();
    final r = n <= 3 ? 26.0 : (n <= 6 ? 22.0 : 14.0);
    final gap = r * 2 + (n <= 6 ? 14 : 10);
    final b = StringBuffer(_shadow);
    for (var i = 0; i < n; i++) {
      final row = i ~/ cols, col = i % cols;
      final inRow = row == rows - 1 ? n - row * cols : cols;
      final x = 100 + (col - (inRow - 1) / 2) * gap;
      final y = 100 + (row - (rows - 1) / 2) * gap;
      final c = _palette[i % _palette.length];
      b.write('<circle cx="${x.toStringAsFixed(1)}" cy="${y.toStringAsFixed(1)}" r="$r" fill="$c"/>');
      b.write(
        '<circle cx="${(x - r * 0.35).toStringAsFixed(1)}" cy="${(y - r * 0.35).toStringAsFixed(1)}" r="${(r * 0.28).toStringAsFixed(1)}" fill="#FFFFFF" opacity="0.5"/>',
      );
    }
    return _svg(b.toString());
  }

  /// An alarm clock showing [h]:[m].
  static String clock(int h, int m) {
    final b = StringBuffer(_shadow);
    b.write('<circle cx="58" cy="44" r="16" fill="#FFC93C"/><circle cx="142" cy="44" r="16" fill="#FFC93C"/>');
    b.write('<line x1="62" y1="158" x2="50" y2="176" stroke="$_ink" stroke-width="8" stroke-linecap="round"/>');
    b.write('<line x1="138" y1="158" x2="150" y2="176" stroke="$_ink" stroke-width="8" stroke-linecap="round"/>');
    b.write('<circle cx="100" cy="104" r="70" fill="#FF5A5F"/><circle cx="100" cy="104" r="58" fill="#FFFFFF"/>');
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      final r1 = i % 3 == 0 ? 44.0 : 48.0;
      b.write(
        '<line x1="${(100 + r1 * sin(a)).toStringAsFixed(1)}" y1="${(104 - r1 * cos(a)).toStringAsFixed(1)}" '
        'x2="${(100 + 53 * sin(a)).toStringAsFixed(1)}" y2="${(104 - 53 * cos(a)).toStringAsFixed(1)}" '
        'stroke="$_ink" stroke-width="${i % 3 == 0 ? 5 : 3}" stroke-linecap="round" opacity="0.8"/>',
      );
    }
    final ha = ((h % 12) + m / 60) * pi / 6;
    final ma = m * pi / 30;
    b.write(
      '<line x1="100" y1="104" x2="${(100 + 30 * sin(ha)).toStringAsFixed(1)}" y2="${(104 - 30 * cos(ha)).toStringAsFixed(1)}" stroke="$_ink" stroke-width="9" stroke-linecap="round"/>',
    );
    b.write(
      '<line x1="100" y1="104" x2="${(100 + 44 * sin(ma)).toStringAsFixed(1)}" y2="${(104 - 44 * cos(ma)).toStringAsFixed(1)}" stroke="#33B5E5" stroke-width="6" stroke-linecap="round"/>',
    );
    b.write('<circle cx="100" cy="104" r="7" fill="$_ink"/>');
    return _svg(b.toString());
  }

  static String _calendarFrame(String header) =>
      '$_shadow'
      '<rect x="22" y="40" width="156" height="134" rx="20" fill="#FFFFFF"/>'
      '<path d="M22 60 a20 20 0 0 1 20 -20 h116 a20 20 0 0 1 20 20 v14 h-156 Z" fill="$header"/>'
      '<rect x="60" y="28" width="12" height="26" rx="6" fill="$_ink"/><rect x="128" y="28" width="12" height="26" rx="6" fill="$_ink"/>';

  /// A week strip; Monday = 1 … Sunday = 7.
  static String weekday(int day) {
    final b = StringBuffer(_calendarFrame('#33B5E5'));
    for (var i = 0; i < 7; i++) {
      final x = 31 + i * 20.5;
      final active = i + 1 == day;
      final weekend = i >= 5;
      final fill = active ? '#FFC93C' : (weekend ? '#FFE3E4' : '#F2F4F7');
      b.write('<rect x="${x.toStringAsFixed(1)}" y="${active ? 92 : 100}" width="16" height="${active ? 62 : 50}" rx="8" fill="$fill"/>');
      if (active) b.write('<circle cx="${(x + 8).toStringAsFixed(1)}" cy="82" r="6" fill="#FF5A5F"/>');
    }
    return _svg(b.toString());
  }

  /// A year page with the [month] (1–12) highlighted in its season's color.
  static String month(int month) {
    final season = switch (month) {
      3 || 4 || 5 => '#4CC06E',
      6 || 7 || 8 => '#FFC93C',
      9 || 10 || 11 => '#FF8A3D',
      _ => '#33B5E5',
    };
    final b = StringBuffer(_calendarFrame(season));
    for (var i = 0; i < 12; i++) {
      final row = i ~/ 4, col = i % 4;
      final x = 38 + col * 33.0, y = 88 + row * 27.0;
      final active = i + 1 == month;
      b.write('<rect x="${x.toStringAsFixed(1)}" y="${y.toStringAsFixed(1)}" width="26" height="20" rx="6" fill="${active ? season : '#F2F4F7'}"/>');
      if (active) b.write('<circle cx="${(x + 13).toStringAsFixed(1)}" cy="${(y + 10).toStringAsFixed(1)}" r="4" fill="#FFFFFF"/>');
    }
    return _svg(b.toString());
  }
}

/// The app mascot "Mo" — a friendly ink drop.
abstract final class BrandArt {
  static String mascot({String mood = 'happy', String body = '#2B3A5C'}) {
    final eyes = switch (mood) {
      'sleepy' =>
        '<path d="M68 122 q12 8 24 0" stroke="#FFFFFF" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M108 122 q12 8 24 0" stroke="#FFFFFF" stroke-width="5" fill="none" stroke-linecap="round"/>',
      'cheer' =>
        '<path d="M68 124 q12 -14 24 0" stroke="#FFFFFF" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M108 124 q12 -14 24 0" stroke="#FFFFFF" stroke-width="6" fill="none" stroke-linecap="round"/>',
      _ =>
        '<ellipse cx="80" cy="120" rx="12" ry="14" fill="#FFFFFF"/><ellipse cx="120" cy="120" rx="12" ry="14" fill="#FFFFFF"/>'
            '<circle cx="${mood == 'think' ? 84 : 82}" cy="${mood == 'think' ? 116 : 123}" r="6.5" fill="#1F2A44"/><circle cx="${mood == 'think' ? 124 : 122}" cy="${mood == 'think' ? 116 : 123}" r="6.5" fill="#1F2A44"/>'
            '<circle cx="85" cy="119" r="2.2" fill="#FFFFFF"/><circle cx="125" cy="119" r="2.2" fill="#FFFFFF"/>',
    };
    final mouth = switch (mood) {
      'wow' => '<ellipse cx="100" cy="152" rx="9" ry="11" fill="#FF5A5F"/>',
      'sad' =>
        '<path d="M86 158 q14 -12 28 0" stroke="#FFFFFF" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M134 132 q6 10 0 14 q-6 -4 0 -14 Z" fill="#33B5E5"/>',
      'cheer' => '<path d="M82 144 q18 26 36 0 Z" fill="#FF5A5F"/>',
      'think' => '<path d="M92 152 h16" stroke="#FFFFFF" stroke-width="5" stroke-linecap="round"/>',
      _ => '<path d="M86 146 q14 14 28 0" stroke="#FFFFFF" stroke-width="5" fill="none" stroke-linecap="round"/>',
    };
    final extra = mood == 'cheer'
        ? '<path d="M44 112 l-18 -22" stroke="$body" stroke-width="10" stroke-linecap="round"/><path d="M156 112 l18 -22" stroke="$body" stroke-width="10" stroke-linecap="round"/>'
              '<circle cx="24" cy="84" r="6" fill="#FFC93C"/><circle cx="178" cy="82" r="6" fill="#FFC93C"/>'
        : '';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">'
        '<ellipse cx="100" cy="186" rx="46" ry="7" fill="#1F2A44" opacity="0.12"/>$extra'
        '<path d="M100 16 C118 50 162 86 162 126 A62 62 0 0 1 38 126 C38 86 82 50 100 16 Z" fill="$body"/>'
        '<path d="M66 96 C70 80 80 64 92 50" stroke="#FFFFFF" stroke-width="8" stroke-linecap="round" fill="none" opacity="0.28"/>'
        '$eyes<circle cx="64" cy="142" r="8" fill="#FF8FB1" opacity="0.75"/><circle cx="136" cy="142" r="8" fill="#FF8FB1" opacity="0.75"/>$mouth'
        '</svg>';
  }
}
