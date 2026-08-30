import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/widgets/work_card/work_card.dart';

class WorkRow extends StatelessWidget {
  final List<Work> works;
  final void Function(Work work)? onWorkTap;
  final double spacing;

  /// 1行のスロット数。works より大きい場合は空スロットで行の幅を揃える。
  final int slots;

  const WorkRow({
    super.key,
    required this.works,
    this.onWorkTap,
    this.spacing = 8.0,
    this.slots = 2,
  });

  @override
  Widget build(BuildContext context) {
    final slotCount = slots < works.length ? works.length : slots;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < slotCount; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(
              child: i < works.length
                  ? WorkCard(
                      work: works[i],
                      onTap:
                          onWorkTap != null ? () => onWorkTap!(works[i]) : null,
                    )
                  : const SizedBox.shrink(), // 空スロットで行のセル幅を揃える
            ),
          ],
        ],
      ),
    );
  }
}
