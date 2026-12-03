import 'package:get/get.dart';

import '../models/content_models.dart';
import '../pagination/paginator.dart';
import '../utils/pinyin.dart';
import 'content_service.dart';

enum HitKind { word, phrase, pictogram }

/// A row in search results / favorites: a word, a phrase or a building-block character.
class ContentHit {
  const ContentHit.word(Word this.word, {this.score = 0}) : kind = HitKind.word, sentence = null, pictogram = null;
  const ContentHit.phrase(Sentence this.sentence, {this.score = 0}) : kind = HitKind.phrase, word = null, pictogram = null;
  const ContentHit.pictogram(Pictogram this.pictogram, {this.score = 0}) : kind = HitKind.pictogram, word = null, sentence = null;

  final HitKind kind;
  final Word? word;
  final Sentence? sentence;
  final Pictogram? pictogram;
  final int score;

  String get id => switch (kind) {
    HitKind.word => word!.id,
    HitKind.phrase => sentence!.id,
    HitKind.pictogram => 'pic_${pictogram!.char}',
  };
}

/// Paginated, searchable access to the phrasebook (phrases + vocabulary).
class PhrasebookRepository {
  PhrasebookRepository(this._content);
  static PhrasebookRepository get to => Get.find();

  final ContentService _content;

  Future<PageResult<Word>> vocabularyPage(String categoryId, int page, int size) async =>
      PageResult.slice(_content.vocabCategory(categoryId)?.items ?? const [], page, size);

  Future<PageResult<Sentence>> phrasePage(String categoryId, int page, int size) async =>
      PageResult.slice(_content.phraseCategory(categoryId)?.items ?? const [], page, size);

  Future<PageResult<ContentHit>> favoritesPage(List<String> ids, int page, int size) async {
    final hits = <ContentHit>[];
    for (final id in ids) {
      final w = _content.wordById(id);
      if (w != null) {
        hits.add(ContentHit.word(w));
        continue;
      }
      final s = _content.sentenceById(id);
      if (s != null) hits.add(ContentHit.phrase(s));
    }
    return PageResult.slice(hits, page, size);
  }

  String? _cachedQuery;
  List<ContentHit> _cachedHits = const [];

  /// Search by characters, pinyin (with or without tones/spaces) or meaning (any UI language).
  Future<PageResult<ContentHit>> search(String query, int page, int size) async {
    final q = query.trim();
    if (q.isEmpty) return PageResult.slice(const <ContentHit>[], page, size);
    if (q != _cachedQuery) {
      _cachedQuery = q;
      _cachedHits = _rank(q);
    }
    return PageResult.slice(_cachedHits, page, size);
  }

  List<ContentHit> _rank(String q) {
    final han = TextNorm.hasHan(q);
    final pinyinQ = Pinyin.searchKey(q);
    final meaningQ = TextNorm.of(q);
    final latin = TextNorm.isLatin(q);

    int scoreText(String text, String pinyinRaw, LocalizedText meaning) {
      if (han) {
        if (text == q) return 100;
        if (text.startsWith(q)) return 80;
        if (text.contains(q)) return 60;
        return 0;
      }
      var best = 0;
      if (latin && pinyinQ.isNotEmpty) {
        final p = Pinyin.searchKey(pinyinRaw);
        if (p == pinyinQ) {
          best = 95;
        } else if (p.startsWith(pinyinQ)) {
          best = 70;
        } else if (pinyinQ.length > 2 && p.contains(pinyinQ)) {
          best = 45;
        }
      }
      for (final m in meaning.all) {
        final n = TextNorm.of(m);
        final words = n.split(RegExp(r'[\s,;()/.!?؟،]+'));
        if (n == meaningQ) {
          best = best < 98 ? 98 : best;
        } else if (words.contains(meaningQ)) {
          best = best < 85 ? 85 : best;
        } else if (n.startsWith(meaningQ)) {
          best = best < 65 ? 65 : best;
        } else if (meaningQ.length > 2 && n.contains(meaningQ)) {
          best = best < 40 ? 40 : best;
        }
      }
      return best;
    }

    final hits = <ContentHit>[];
    final seenWords = <String>{};
    for (final p in _content.pictograms) {
      final s = scoreText(p.char, p.pinyinRaw, p.meaning);
      if (s > 0) hits.add(ContentHit.pictogram(p, score: s + 3));
    }
    for (final c in _content.vocabulary) {
      for (final w in c.items) {
        final s = scoreText(w.text, w.pinyinRaw, w.meaning);
        if (s > 0 && seenWords.add(w.text)) hits.add(ContentHit.word(w, score: s + 2));
      }
    }
    for (final l in _content.lessons) {
      for (final w in l.words) {
        final s = scoreText(w.text, w.pinyinRaw, w.meaning);
        if (s > 0 && seenWords.add(w.text)) hits.add(ContentHit.word(w, score: s + 1));
      }
    }
    for (final c in _content.phrases) {
      for (final p in c.items) {
        final s = scoreText(p.text, p.tokens.map((t) => t.pinyin).join(' '), p.meaning);
        if (s > 0) hits.add(ContentHit.phrase(p, score: s - 5));
      }
    }
    hits.sort((a, b) => b.score.compareTo(a.score));
    return hits;
  }
}

/// Paginated access to the building-block characters.
class CharacterRepository {
  CharacterRepository(this._content);
  static CharacterRepository get to => Get.find();

  final ContentService _content;

  Future<PageResult<Pictogram>> page(String? groupId, int page, int size) async {
    final all = groupId == null ? _content.pictograms : _content.pictograms.where((p) => p.group == groupId).toList();
    return PageResult.slice(all, page, size);
  }
}
