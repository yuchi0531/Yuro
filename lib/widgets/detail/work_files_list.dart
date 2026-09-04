import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/files.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/core/audio/models/file_path.dart';
import 'package:asmrapp/widgets/detail/work_folder_item.dart';
import 'package:asmrapp/widgets/detail/work_file_item.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class WorkFilesList extends StatelessWidget {
  final Files files;
  final Function(Child file)? onFileTap;

  const WorkFilesList({
    super.key,
    required this.files,
    this.onFileTap,
  });

  // M6注: 音声フォルダパスはツリー全体からここで事前計算し、
  // 各WorkFolderItemへ引数で渡す。static共有状態は使わない。
  static const _audioFormats = ['.mp3', '.wav'];

  @override
  Widget build(BuildContext context) {
    // ツリー全体から最初の音声フォルダパスを事前計算（副作用なし）
    final audioFolderPath = FilePath.findFirstAudioFolderPath(
      files.children,
      formats: _audioFormats,
    );

    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              AppLocalizations.of(context).fileList,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          ...files.children
                  ?.map((child) => child.type == 'folder'
                      ? WorkFolderItem(
                          folder: child,
                          indentation: 0,
                          onFileTap: onFileTap,
                          audioFolderPath: audioFolderPath,
                        )
                      : WorkFileItem(
                          file: child,
                          indentation: 0,
                          onFileTap: onFileTap,
                        ))
                  .toList() ??
              [],
        ],
      ),
    );
  }
}
