import 'package:flutter/material.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class FilterPanel extends StatelessWidget {
  final bool expanded;
  final bool hasSubtitle;
  final String orderField;
  final bool isDescending;
  final ValueChanged<bool> onSubtitleChanged;
  final ValueChanged<String> onOrderFieldChanged;
  final ValueChanged<bool> onSortDirectionChanged;

  const FilterPanel({
    super.key,
    this.expanded = false,
    required this.hasSubtitle,
    required this.orderField,
    required this.isDescending,
    required this.onSubtitleChanged,
    required this.onOrderFieldChanged,
    required this.onSortDirectionChanged,
  });

  String _getOrderFieldText(AppLocalizations l10n, String field) {
    switch (field) {
      case 'create_date':
        return l10n.orderCreateDate;
      case 'release':
        return l10n.orderRelease;
      case 'dl_count':
        return l10n.orderSales;
      case 'price':
        return l10n.orderPrice;
      case 'rate_average_2dp':
        return l10n.rating;
      case 'review_count':
        return l10n.orderReviewCount;
      case 'id':
        return l10n.orderId;
      case 'rating':
        return l10n.orderMyRating;
      case 'nsfw':
        return l10n.orderAllAge;
      case 'random':
        return l10n.sortRandom;
      default:
        return l10n.sort;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // 字幕过滤
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => onSubtitleChanged(!hasSubtitle),
                  borderRadius: BorderRadius.circular(7),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasSubtitle ? Icons.check_box : Icons.check_box_outline_blank,
                          size: 20,
                          color: hasSubtitle 
                              ? Theme.of(context).colorScheme.primary 
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.subtitleOnly,
                          style: TextStyle(
                            color: hasSubtitle 
                                ? Theme.of(context).colorScheme.primary 
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 排序字段
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: PopupMenuButton<String>(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_getOrderFieldText(l10n, orderField)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down, size: 20),
                    ],
                  ),
                ),
                itemBuilder: (context) => [
                  _buildOrderMenuItem(l10n.orderCreateDate, 'create_date'),
                  _buildOrderMenuItem(l10n.orderRelease, 'release'),
                  _buildOrderMenuItem(l10n.orderSales, 'dl_count'),
                  _buildOrderMenuItem(l10n.orderPrice, 'price'),
                  _buildOrderMenuItem(l10n.rating, 'rate_average_2dp'),
                  _buildOrderMenuItem(l10n.orderReviewCount, 'review_count'),
                  _buildOrderMenuItem(l10n.orderId, 'id'),
                  _buildOrderMenuItem(l10n.orderMyRating, 'rating'),
                  _buildOrderMenuItem(l10n.orderAllAge, 'nsfw'),
                  _buildOrderMenuItem(l10n.sortRandom, 'random'),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // 排序方向
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => onSortDirectionChanged(!isDescending),
                  borderRadius: BorderRadius.circular(7),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(isDescending ? l10n.sortDesc : l10n.sortAsc),
                        const SizedBox(width: 4),
                        Icon(
                          isDescending ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 20,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildOrderMenuItem(String text, String value) {
    return PopupMenuItem(
      value: value,
      child: Text(text),
    );
  }
} 