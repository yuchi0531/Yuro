import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/utils/tag_localization.dart';
import 'package:asmrapp/widgets/common/tag_chip.dart';
import 'package:asmrapp/widgets/detail/work_info_header.dart';

class WorkInfo extends StatelessWidget {
  final Work work;

  const WorkInfo({
    super.key,
    required this.work,
  });

  void _onTagTap(BuildContext context, String keyword) {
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
    final locale = Localizations.localeOf(context);
    // 表示と同じ文字列を検索キーワードに使う（言語設定に追従させる）。
    // asmr.one の検索はタグの各言語名を同一タグとして解決するため、
    // どの言語の名前で検索しても結果は変わらない（実APIで確認済み）。
    final tagNames = work.tags
            ?.map((tag) => tag.localizedName(locale))
            .where((name) => name.isNotEmpty)
            .toList() ??
        const <String>[];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WorkInfoHeader(work: work),
          const SizedBox(height: 8),
          if (tagNames.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tagNames
                  .map((name) => TagChip(
                        text: name,
                        onTap: () => _onTagTap(context, name),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}
