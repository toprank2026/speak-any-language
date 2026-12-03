import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../hanzi/stroke_data.dart';
import 'content_service.dart';

/// Loads (and caches) stroke data for characters on demand.
class StrokeService extends GetxService {
  static StrokeService get to => Get.find();

  final Map<String, StrokeData?> _cache = {};
  final Map<String, Future<StrokeData?>> _pending = {};

  bool has(String char) => ContentService.to.hasStrokes(char);
  StrokeData? cached(String char) => _cache[char];

  Future<StrokeData?> load(String char) {
    if (_cache.containsKey(char)) return SynchronousFuture(_cache[char]);
    if (!has(char)) return SynchronousFuture(null);
    return _pending[char] ??= _read(char);
  }

  Future<StrokeData?> _read(String char) async {
    final hex = char.runes.first.toRadixString(16);
    StrokeData? data;
    try {
      data = StrokeData.fromJson(await rootBundle.loadString('assets/strokes/zh/$hex.json'));
    } catch (_) {
      data = null;
    }
    _cache[char] = data;
    _pending.remove(char);
    return data;
  }

  /// One entry per char, in order. Not `Future.wait`: it drops the values of the
  /// [SynchronousFuture]s that [load] returns for cached chars (and yields an empty list).
  Future<List<StrokeData?>> loadAll(Iterable<String> chars) async {
    final futures = [for (final c in chars) load(c)]; // start every read at once
    return [for (final f in futures) await f];
  }
}
