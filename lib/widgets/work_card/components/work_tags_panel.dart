import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/utils/tag_localization.dart';

class WorkTagsPanel extends StatelessWidget {
  final Work work;

  const WorkTagsPanel({
    super.key,
    required this.work,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final tagNames = work.tags
            ?.map((tag) => tag.localizedName(locale))
            .where((name) => name.isNotEmpty)
            .toList() ??
        const <String>[];

    return Wrap(
      spacing: 4,
      runSpacing: 2,
      children: [
        if (work.circle?.name != null)
          _MiniTag(text: work.circle!.name!, color: Colors.orange),
        ...?work.vas?.map(
          (va) => _MiniTag(text: va['name'] ?? '', color: Colors.green),
        ),
        if (work.hasSubtitle == true)
          _MiniTag(
            text: AppLocalizations.of(context).subtitle,
            color: Colors.blue,
          ),
        ...tagNames.map((name) => _MiniTag(text: name)),
      ],
    );
  }
}

/// 作品カード上に並べる小さなラベル。
///
/// [color] を指定した場合はその色の淡い背景で表示し、
/// 省略した場合はテーマの surface 色で表示する。
class _MiniTag extends StatelessWidget {
  final String text;
  final MaterialColor? color;

  const _MiniTag({required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color?.withValues(alpha: 0.2) ?? scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: color?[700] ?? scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
