import 'dart:math';

import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

/// おすすめ/人気画面用のクライアント側ソート共通ロジック。
///
/// recommender系API（recommend-for-user / popular）は
/// order/sortパラメータに対応していないため（実測で無視されることを確認）、
/// 取得済み一覧をクライアント側で並び替える。
/// 選択肢・ラベルは検索画面と同等（既存l10nキーを再利用）。
class WorkSort {
  /// API順（おすすめ順/人気順）を維持する特別値。ソートしない。
  static const String defaultOrder = 'default';

  /// 検索画面と同等のソート選択肢。
  static const List<String> orders = [
    defaultOrder,
    'create_date',
    'release',
    'dl_count',
    'price',
    'rate_average_2dp',
    'review_count',
    'id',
    'random',
  ];

  /// [works]を[order]/[sort]で並び替えた新しいリストを返す。
  /// [defaultOrder]の場合は順序を変えない（コピーのみ）。
  /// ページング済み一覧に対して適用するため、並び替え範囲は取得済みページ内となる。
  static List<Work> apply(List<Work> works, String order, String sort) {
    final result = List<Work>.of(works);
    if (order == defaultOrder) return result;
    if (order == 'random') {
      result.shuffle(Random());
      return result;
    }
    final desc = sort == 'desc';
    int sign(int c) => desc ? -c : c;
    switch (order) {
      case 'create_date':
        result.sort((a, b) => sign(_compareDate(a.createDate, b.createDate)));
      case 'release':
        result.sort((a, b) => sign(_compareDate(a.release, b.release)));
      case 'dl_count':
        result.sort((a, b) => sign((a.dlCount ?? 0).compareTo(b.dlCount ?? 0)));
      case 'price':
        result.sort((a, b) => sign((a.price ?? 0).compareTo(b.price ?? 0)));
      case 'rate_average_2dp':
        result.sort((a, b) =>
            sign((a.rateAverage2dp ?? 0).compareTo(b.rateAverage2dp ?? 0)));
      case 'review_count':
        result.sort((a, b) =>
            sign((a.reviewCount ?? 0).compareTo(b.reviewCount ?? 0)));
      case 'id':
        result.sort((a, b) => sign((a.id ?? 0).compareTo(b.id ?? 0)));
    }
    return result;
  }

  static int _compareDate(String? a, String? b) {
    final da =
        DateTime.tryParse(a ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
    final db =
        DateTime.tryParse(b ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
    return da.compareTo(db);
  }

  /// 現在のソート状態を示す短いラベル（検索画面と同一文言）。
  static String label(
    AppLocalizations l10n,
    String order,
    String sort,
    String defaultLabel,
  ) {
    switch (order) {
      case 'create_date':
        return sort == 'desc' ? l10n.sortNewest : l10n.sortOldest;
      case 'release':
        return sort == 'desc' ? l10n.sortReleaseDesc : l10n.sortReleaseAsc;
      case 'dl_count':
        return sort == 'desc' ? l10n.sortSalesDesc : l10n.sortSalesAsc;
      case 'price':
        return sort == 'desc' ? l10n.sortPriceDesc : l10n.sortPriceAsc;
      case 'rate_average_2dp':
        return sort == 'desc' ? l10n.sortRatingDesc : l10n.sortRatingAsc;
      case 'review_count':
        return sort == 'desc'
            ? l10n.sortReviewCountDesc
            : l10n.sortReviewCountAsc;
      case 'id':
        return sort == 'desc' ? l10n.sortIdDesc : l10n.sortIdAsc;
      case 'random':
        return l10n.sortRandom;
      default:
        return defaultLabel;
    }
  }

  /// 検索画面と同等のソート選択BottomSheetを表示する。
  static Future<void> showSheet({
    required BuildContext context,
    required String currentOrder,
    required String currentSort,
    required String defaultLabel,
    required void Function(String order, String sort) onSelected,
  }) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        void select(String order, String sort) {
          Navigator.of(sheetContext).pop();
          onSelected(order, sort);
        }

        Widget directionChip(String order, String sort, String text) {
          final selected =
              currentOrder == order && currentSort == sort;
          return FilterChip(
            label: Text(text),
            selected: selected,
            onSelected: (_) => select(order, sort),
          );
        }

        Widget sortRow(String title, String order) {
          return ListTile(
            title: Text(title),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                directionChip(order, 'asc', l10n.sortAsc),
                const SizedBox(width: 8),
                directionChip(order, 'desc', l10n.sortDesc),
              ],
            ),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.sort,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      title: Text(defaultLabel),
                      trailing: currentOrder == defaultOrder
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => select(defaultOrder, 'desc'),
                    ),
                    sortRow(l10n.orderCreateDate, 'create_date'),
                    sortRow(l10n.orderRelease, 'release'),
                    sortRow(l10n.orderSales, 'dl_count'),
                    sortRow(l10n.orderPrice, 'price'),
                    sortRow(l10n.sortRating, 'rate_average_2dp'),
                    sortRow(l10n.orderReviewCount, 'review_count'),
                    sortRow(l10n.orderId, 'id'),
                    ListTile(
                      title: Text(l10n.sortRandom),
                      trailing: currentOrder == 'random'
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => select('random', 'desc'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
