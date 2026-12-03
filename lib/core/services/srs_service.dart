import 'dart:math';

import 'package:get/get.dart';

import '../utils/day.dart';
import 'storage_service.dart';

enum SrsRating { again, hard, good, easy }

class SrsCard {
  SrsCard({required this.key, this.interval = 0, this.ease = 2.5, required this.due, this.reps = 0, this.lapses = 0});

  factory SrsCard.fromJson(String key, Map<String, dynamic> j) => SrsCard(
    key: key,
    interval: (j['i'] as num?)?.toInt() ?? 0,
    ease: (j['e'] as num?)?.toDouble() ?? 2.5,
    due: (j['d'] as num?)?.toInt() ?? Day.today,
    reps: (j['r'] as num?)?.toInt() ?? 0,
    lapses: (j['l'] as num?)?.toInt() ?? 0,
  );

  final String key; // the word text, e.g. "火山"
  int interval; // days
  double ease;
  int due; // epoch day
  int reps;
  int lapses;

  Map<String, dynamic> toJson() => {'i': interval, 'e': double.parse(ease.toStringAsFixed(2)), 'd': due, 'r': reps, 'l': lapses};
}

/// Spaced repetition (SM-2 style) over learned words.
class SrsService extends GetxService {
  SrsService(this._storage);
  static SrsService get to => Get.find();

  final StorageService _storage;
  String _lang = 'zh';
  final RxMap<String, SrsCard> cards = <String, SrsCard>{}.obs;

  String get _key => 'srs.$_lang';

  SrsService init(String lang) {
    load(lang);
    return this;
  }

  void load(String lang) {
    _lang = lang;
    final j = _storage.getJson(_key) ?? const {};
    cards.assignAll({for (final e in j.entries) e.key: SrsCard.fromJson(e.key, Map<String, dynamic>.from(e.value as Map))});
  }

  Future<void> _save() => _storage.setJson(_key, {for (final c in cards.values) c.key: c.toJson()});

  int get dueCount {
    final today = Day.today;
    return cards.values.where((c) => c.due <= today).length;
  }

  int get masteredCount => cards.values.where((c) => c.interval >= 21).length;

  List<String> dueKeys({int limit = 20}) {
    final today = Day.today;
    final due = cards.values.where((c) => c.due <= today).toList()..sort((a, b) => a.due.compareTo(b.due));
    return due.take(limit).map((c) => c.key).toList();
  }

  /// New words become due tomorrow (they were just practised in a lesson).
  Future<void> addAll(Iterable<String> keys, {int dueInDays = 1}) async {
    final due = Day.today + dueInDays;
    for (final k in keys) {
      cards.putIfAbsent(k, () => SrsCard(key: k, due: due));
    }
    cards.refresh();
    await _save();
  }

  Future<void> review(String key, SrsRating rating) async {
    final c = cards[key] ?? SrsCard(key: key, due: Day.today);
    switch (rating) {
      case SrsRating.again:
        c
          ..lapses += 1
          ..reps = 0
          ..interval = 0
          ..ease = max(1.3, c.ease - 0.2);
      case SrsRating.hard:
        c
          ..interval = max(1, (c.interval * 1.2).round())
          ..ease = max(1.3, c.ease - 0.15);
      case SrsRating.good:
        c.interval = c.reps == 0 ? 1 : (c.reps == 1 ? 3 : max(c.interval + 1, (c.interval * c.ease).round()));
        c.reps += 1;
      case SrsRating.easy:
        c.interval = c.reps == 0 ? 3 : max(c.interval + 2, (c.interval * c.ease * 1.3).round());
        c
          ..ease = c.ease + 0.15
          ..reps += 1;
    }
    c.due = Day.today + c.interval;
    cards[key] = c;
    cards.refresh();
    await _save();
  }

  Future<void> reset() async {
    cards.clear();
    await _storage.remove(_key);
  }
}
