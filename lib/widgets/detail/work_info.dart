import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/tag.dart';
import 'package:asmrapp/widgets/common/tag_chip.dart';
import 'package:asmrapp/widgets/detail/work_info_header.dart';
import 'package:asmrapp/utils/logger.dart';

class WorkInfo extends StatelessWidget {
  final Work work;

  const WorkInfo({
    super.key,
    required this.work,
  });

  void _onTagTap(BuildContext context, Tag tag) {
    // 検索キーワードも表示と同じく、現在の言語設定に合わせたタグ名を使う。
    // asmr.one の検索はタグの各言語名を同一タグとして解決するため、
    // どの言語の名前で検索しても結果は変わらない（実APIで確認済み）。
    final keyword = tag.localizedName(Localizations.localeOf(context));
    if (keyword.isEmpty) return;

    AppLogger.debug('点击标签: $keyword');
    Navigator.pushNamed(
      context,
      '/search',
      arguments: keyword,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WorkInfoHeader(work: work),
          const SizedBox(height: 8),
          if (work.tags != null && work.tags!.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: work.tags!
                  .map((tag) => TagChip(
                        text: tag.localizedName(Localizations.localeOf(context)),
                        onTap: () => _onTagTap(context, tag),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}
