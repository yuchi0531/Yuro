import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/widgets/detail/work_file_item.dart';
import 'package:asmrapp/core/audio/models/file_path.dart';

class WorkFolderItem extends StatelessWidget {
  final Child folder;
  final double indentation;
  final Function(Child file)? onFileTap;

  /// M6注: 旧static _audioFolderPath共有状態は廃止。
  /// 展開判定に必要なパスは親(WorkFilesList)で事前計算し、
  /// [audioFolderPath]として引数で渡す。自身では保持・計算しない。
  final List<String>? audioFolderPath;

  const WorkFolderItem({
    super.key,
    required this.folder,
    required this.indentation,
    this.onFileTap,
    this.audioFolderPath,
  });

  bool _shouldExpandFolder(Child folder) {
    return FilePath.isInPath(audioFolderPath, folder.title);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shouldExpand = _shouldExpandFolder(folder);

    return Padding(
      padding: EdgeInsets.only(left: indentation),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          // 确保子组件也能继承正确的文字颜色
          textTheme: Theme.of(context).textTheme.apply(
            bodyColor: colorScheme.onSurface,
            displayColor: colorScheme.onSurface,
          ),
        ),
        child: ExpansionTile(
          title: Text(
            folder.title ?? '',
            style: TextStyle(
              color: colorScheme.onSurface,
            ),
          ),
          leading: Icon(
            Icons.folder,
            color: colorScheme.primary,
          ),
          initiallyExpanded: shouldExpand,
          children: folder.children
                  ?.map((child) => child.type == 'folder'
                      ? WorkFolderItem(
                          folder: child,
                          indentation: indentation + 16.0,
                          onFileTap: onFileTap,
                          audioFolderPath: audioFolderPath,
                        )
                      : WorkFileItem(
                          file: child,
                          indentation: indentation + 16.0,
                          onFileTap: onFileTap,
                        ))
                  .toList() ??
              [],
          onExpansionChanged: (expanded) {
            AppLogger.debug(
              '${expanded ? "展开" : "折叠"}文件夹: ${folder.title}',
            );
          },
        ),
      ),
    );
  }
}
