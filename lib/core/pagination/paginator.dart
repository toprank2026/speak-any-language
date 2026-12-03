import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// One page of results from any data source (assets today, a REST API tomorrow).
class PageResult<T> {
  const PageResult({required this.items, required this.page, required this.hasMore, required this.total});

  /// Slices an in-memory list into pages.
  factory PageResult.slice(List<T> all, int page, int size) {
    final start = page * size;
    if (start >= all.length) return PageResult(items: const [], page: page, hasMore: false, total: all.length);
    final end = (start + size).clamp(0, all.length);
    return PageResult(items: all.sublist(start, end), page: page, hasMore: end < all.length, total: all.length);
  }

  final List<T> items;
  final int page;
  final bool hasMore;
  final int total;
}

typedef PageLoader<T> = Future<PageResult<T>> Function(int page, int pageSize);

/// Reactive infinite-scroll state, owned by a GetX controller (call [start] in `onInit`
/// and [dispose] in `onClose`). Attach [scrollController] to the scroll view.
class Paginator<T> {
  Paginator({required PageLoader<T> loader, this.pageSize = 20}) : _loader = loader;

  PageLoader<T> _loader;
  final int pageSize;

  final RxList<T> items = <T>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxnString error = RxnString();
  final RxInt total = 0.obs;
  final ScrollController scrollController = ScrollController();

  int _nextPage = 0;
  int _generation = 0;

  void start() {
    scrollController.addListener(_onScroll);
    refresh();
  }

  /// Swap the data source (e.g. a new search query or filter) and reload from page 0.
  Future<void> reload(PageLoader<T> loader) {
    _loader = loader;
    return refresh();
  }

  Future<void> refresh() async {
    final gen = ++_generation;
    _nextPage = 0;
    hasMore.value = true;
    error.value = null;
    isLoadingMore.value = false;
    isLoading.value = true;
    items.clear();
    if (scrollController.hasClients) scrollController.jumpTo(0);
    await _load(gen);
    if (gen == _generation) isLoading.value = false;
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value || error.value != null) return;
    final gen = _generation;
    isLoadingMore.value = true;
    await _load(gen);
    if (gen == _generation) isLoadingMore.value = false;
  }

  Future<void> retry() async {
    if (items.isEmpty) return refresh();
    error.value = null;
    await loadMore();
  }

  Future<void> _load(int gen) async {
    try {
      final page = await _loader(_nextPage, pageSize);
      if (gen != _generation) return;
      items.addAll(page.items);
      total.value = page.total;
      hasMore.value = page.hasMore;
      _nextPage++;
      _fillViewport(gen);
    } catch (e) {
      if (gen == _generation) error.value = e.toString();
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final p = scrollController.position;
    if (p.pixels >= p.maxScrollExtent - 400) loadMore();
  }

  /// If the first pages do not fill the screen there is nothing to scroll: keep loading.
  void _fillViewport(int gen) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (gen != _generation || !scrollController.hasClients) return;
      if (scrollController.position.maxScrollExtent <= 0 && hasMore.value) loadMore();
    });
  }

  void dispose() {
    _generation++;
    scrollController.dispose();
  }
}
