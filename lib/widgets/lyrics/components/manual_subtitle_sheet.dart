import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/audio/models/file_path.dart';
import 'package:asmrapp/core/subtitle/i_subtitle_service.dart';
import 'package:asmrapp/core/subtitle/utils/subtitle_matcher.dart';
import 'package:asmrapp/core/subtitle/utils/subtitle_url_validator.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/presentation/viewmodels/player_viewmodel.dart';

Future<void> showManualSubtitleSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: const ManualSubtitleSheet(),
    ),
  );
}

class ManualSubtitleSheet extends StatefulWidget {
  const ManualSubtitleSheet({super.key});

  @override
  State<ManualSubtitleSheet> createState() => _ManualSubtitleSheetState();
}

class _ManualSubtitleSheetState extends State<ManualSubtitleSheet> {
  final _controller = TextEditingController();
  SubtitleUrlError? _error;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Child> _siblingSubtitles() {
    final context = GetIt.I<PlayerViewModel>().currentContext;
    if (context == null) return [];
    return FilePath.getSiblings(context.currentFile, context.files)
        .where((file) =>
            SubtitleMatcher.isSubtitleFile(file.title) &&
            file.mediaDownloadUrl != null)
        .toList();
  }

  String _errorText(AppLocalizations l10n, SubtitleUrlError error) {
    switch (error) {
      case SubtitleUrlError.empty:
        return l10n.lyric_emptyUrl;
      case SubtitleUrlError.invalidUrl:
        return l10n.lyric_invalidUrl;
      case SubtitleUrlError.unsupportedFormat:
        return l10n.lyric_unsupportedFormat;
    }
  }

  Future<void> _load(AppLocalizations l10n, String url) async {
    setState(() => _loading = true);
    try {
      // 既存の load 経路（キャッシュ→ネットワーク→パース）を再利用する。
      await GetIt.I<ISubtitleService>().loadSubtitle(url);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.lyric_loadFailed('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit(AppLocalizations l10n) {
    final error = SubtitleUrlValidator.validate(_controller.text);
    setState(() => _error = error);
    if (error != null) return;
    _load(l10n, SubtitleUrlValidator.normalize(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final candidates = _siblingSubtitles();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.lyric_manualTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: l10n.lyric_urlHint,
                errorText:
                    _error == null ? null : _errorText(l10n, _error!),
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(l10n),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : () => _submit(l10n),
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.lyric_load),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.lyric_fileList,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.lyric_noCandidates),
              )
            else
              for (final file in candidates)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.subtitles_outlined),
                  title: Text(file.title ?? ''),
                  enabled: !_loading,
                  onTap: () =>
                      _load(l10n, file.mediaDownloadUrl!),
                ),
          ],
        ),
      ),
    );
  }
}
