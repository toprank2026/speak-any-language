import 'package:flutter_test/flutter_test.dart';
import 'package:speak_any_language/core/pagination/paginator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PageResult.slice', () {
    final all = List.generate(25, (i) => i);

    test('first, middle and last pages', () {
      final p0 = PageResult.slice(all, 0, 10);
      expect(p0.items, List.generate(10, (i) => i));
      expect(p0.hasMore, isTrue);
      expect(p0.total, 25);
      final p2 = PageResult.slice(all, 2, 10);
      expect(p2.items, [20, 21, 22, 23, 24]);
      expect(p2.hasMore, isFalse);
    });

    test('past the end is empty', () {
      final p = PageResult.slice(all, 5, 10);
      expect(p.items, isEmpty);
      expect(p.hasMore, isFalse);
    });

    test('exact multiple has no extra page', () {
      final p = PageResult.slice(List.generate(20, (i) => i), 1, 10);
      expect(p.items.length, 10);
      expect(p.hasMore, isFalse);
    });
  });

  group('Paginator', () {
    test('loads pages until exhausted', () async {
      final data = List.generate(23, (i) => 'item $i');
      final pager = Paginator<String>(loader: (page, size) async => PageResult.slice(data, page, size), pageSize: 10);
      await pager.refresh();
      expect(pager.items.length, 10);
      expect(pager.hasMore.value, isTrue);
      await pager.loadMore();
      await pager.loadMore();
      expect(pager.items.length, 23);
      expect(pager.hasMore.value, isFalse);
      await pager.loadMore();
      expect(pager.items.length, 23);
      pager.dispose();
    });

    test('reload swaps the source and drops stale results', () async {
      final pager = Paginator<int>(
        loader: (page, size) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return PageResult.slice(List.generate(50, (i) => i), page, size);
        },
        pageSize: 5,
      );
      final slow = pager.refresh();
      await pager.reload((page, size) async => PageResult.slice(const [100, 101], page, size));
      await slow;
      expect(pager.items, [100, 101]);
      expect(pager.total.value, 2);
      pager.dispose();
    });

    test('errors are exposed and retry recovers', () async {
      var fail = true;
      final pager = Paginator<int>(
        loader: (page, size) async {
          if (fail) throw StateError('offline');
          return PageResult.slice(const [1, 2, 3], page, size);
        },
      );
      await pager.refresh();
      expect(pager.error.value, isNotNull);
      fail = false;
      await pager.retry();
      expect(pager.error.value, isNull);
      expect(pager.items, [1, 2, 3]);
      pager.dispose();
    });
  });
}
