import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../pagination/paginator.dart';
import 'common.dart';

/// Infinite-scroll sliver list driven by a [Paginator] (place inside a CustomScrollView
/// whose controller is `paginator.scrollController`).
class PagedSliverList<T> extends StatelessWidget {
  const PagedSliverList({
    super.key,
    required this.paginator,
    required this.itemBuilder,
    this.empty,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.spacing = 10,
  });

  final Paginator<T> paginator;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Widget? empty;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = paginator.items.length;
      final loading = paginator.isLoading.value;
      final error = paginator.error.value;
      paginator.isLoadingMore.value;
      paginator.hasMore.value;
      if (loading && count == 0) return const SliverFillRemaining(hasScrollBody: false, child: Loader());
      if (error != null && count == 0) return SliverFillRemaining(hasScrollBody: false, child: ErrorRetry(onRetry: paginator.refresh));
      if (count == 0) return SliverFillRemaining(hasScrollBody: false, child: empty ?? EmptyState(title: 'empty_list'.tr));
      return SliverPadding(
        padding: padding,
        sliver: SliverList.builder(
          itemCount: count + 1,
          itemBuilder: (context, i) {
            if (i == count) return PagedFooter(paginator: paginator);
            return Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: itemBuilder(context, paginator.items[i], i),
            );
          },
        ),
      );
    });
  }
}

class PagedSliverGrid<T> extends StatelessWidget {
  const PagedSliverGrid({
    super.key,
    required this.paginator,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.78,
    this.empty,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 0),
  });

  final Paginator<T> paginator;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final int crossAxisCount;
  final double childAspectRatio;
  final Widget? empty;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = paginator.items.length;
      final loading = paginator.isLoading.value;
      paginator.isLoadingMore.value;
      paginator.hasMore.value;
      if (loading && count == 0) return const SliverFillRemaining(hasScrollBody: false, child: Loader());
      if (count == 0) return SliverFillRemaining(hasScrollBody: false, child: empty ?? EmptyState(title: 'empty_list'.tr));
      return SliverMainAxisGroup(
        slivers: [
          SliverPadding(
            padding: padding,
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: count,
              itemBuilder: (context, i) => itemBuilder(context, paginator.items[i], i),
            ),
          ),
          SliverToBoxAdapter(child: PagedFooter(paginator: paginator)),
        ],
      );
    });
  }
}

/// "Loading more…" spinner, or an end-of-list marker with the total.
class PagedFooter extends StatelessWidget {
  const PagedFooter({super.key, required this.paginator});
  final Paginator paginator;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (paginator.hasMore.value || paginator.isLoadingMore.value) {
        return const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Loader(size: 22));
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
        child: Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'end_of_list'.trParams({'n': '${paginator.total.value}'}),
                style: const TextStyle(color: AppColors.inkFaint, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
      );
    });
  }
}
