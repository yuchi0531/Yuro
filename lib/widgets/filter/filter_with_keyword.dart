import 'package:flutter/material.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/widgets/filter/work_sort.dart';

class FilterWithKeyword extends StatelessWidget {
  final bool hasSubtitle;
  final Function(bool) onSubtitleChanged;
  final bool showSearchField;
  final String? keyword;
  final Function(String)? onSearch;
  final VoidCallback? onClear;
  final String? currentOrder;
  final String? currentSort;
  final void Function(String order, String sort)? onSortSelected;
  final String? defaultOrderLabel;

  const FilterWithKeyword({
    super.key,
    required this.hasSubtitle,
    required this.onSubtitleChanged,
    this.showSearchField = false,
    this.keyword,
    this.onSearch,
    this.onClear,
    this.currentOrder,
    this.currentSort,
    this.onSortSelected,
    this.defaultOrderLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final onSortSelected = this.onSortSelected;

    return Material(
      elevation: 2,
      color: colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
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
                          hasSubtitle 
                              ? Icons.check_box 
                              : Icons.check_box_outline_blank,
                          size: 20,
                          color: hasSubtitle 
                              ? colorScheme.primary 
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context).subtitleOnly,
                          style: TextStyle(
                            color: hasSubtitle 
                                ? colorScheme.primary 
                                : colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (onSortSelected != null) ...[
              const SizedBox(width: 8),
              FilterChip(
                label: Text(WorkSort.label(
                  l10n,
                  currentOrder ?? WorkSort.defaultOrder,
                  currentSort ?? 'desc',
                  defaultOrderLabel ?? l10n.sort,
                )),
                avatar: const Icon(Icons.sort, size: 18),
                onSelected: (_) => WorkSort.showSheet(
                  context: context,
                  currentOrder: currentOrder ?? WorkSort.defaultOrder,
                  currentSort: currentSort ?? 'desc',
                  defaultLabel: defaultOrderLabel ?? l10n.sort,
                  onSelected: onSortSelected,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
} 