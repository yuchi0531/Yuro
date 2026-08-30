import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/widgets/work_row.dart';
import 'package:asmrapp/presentation/layouts/work_layout_strategy.dart';

class WorkGrid extends StatelessWidget {
  final List<Work> works;
  final void Function(Work work)? onWorkTap;
  final WorkLayoutStrategy layoutStrategy;

  /// 1行の列数。null の場合は layoutStrategy から取得する。
  final int? columns;

  const WorkGrid({
    super.key,
    required this.works,
    this.onWorkTap,
    this.layoutStrategy = const WorkLayoutStrategy(),
    this.columns,
  });

  @override
  Widget build(BuildContext context) {
    final columnsCount = columns ?? layoutStrategy.getColumnsCount(context);
    final rows = layoutStrategy.groupWorksIntoRows(works, columnsCount);
    final rowSpacing = layoutStrategy.getRowSpacing(context);
    final columnSpacing = layoutStrategy.getColumnSpacing(context);

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index >= rows.length) return null;
          return Padding(
            padding: EdgeInsets.only(
                bottom: index < rows.length - 1 ? rowSpacing : 0),
            child: WorkRow(
              works: rows[index],
              onWorkTap: onWorkTap,
              spacing: columnSpacing,
              slots: columnsCount,
            ),
          );
        },
        childCount: rows.length,
      ),
    );
  }
}
