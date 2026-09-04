import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/data/models/files/files.dart';
import 'package:asmrapp/core/audio/models/file_path.dart';
import 'package:asmrapp/core/audio/models/subtitle.dart';
import 'package:dio/dio.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/core/subtitle/utils/subtitle_matcher.dart';
import 'package:asmrapp/core/subtitle/parsers/subtitle_parser_factory.dart';
import 'package:asmrapp/core/subtitle/cache/subtitle_cache_manager.dart';

class SubtitleLoader {
  static const Duration _connectTimeout = Duration(seconds: 10);
  static const Duration _receiveTimeout = Duration(seconds: 15);
  // 字幕テキストとして扱える上限（1 MiB）。通常の lrc/vtt は数十KB のため十分。
  static const int _maxSubtitleBytes = 1024 * 1024;

  final _dio = Dio(
    BaseOptions(
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      sendTimeout: _connectTimeout,
      responseType: ResponseType.plain,
    ),
  );

  // 查找字幕文件
  Child? findSubtitleFile(Child audioFile, Files files) {
    if (files.children == null || audioFile.title == null) {
      AppLogger.debug('无法查找字幕文件: ${files.children == null ? '文件列表为空' : '当前文件名为空'}');
      return null;
    }

    AppLogger.debug('开始查找字幕文件...');
    
    // 使用 FilePath 获取同级文件
    final siblings = FilePath.getSiblings(audioFile, files);
    
    // 使用 SubtitleMatcher 查找匹配的字幕文件
    final subtitleFile = SubtitleMatcher.findMatchingSubtitle(
      audioFile.title!,
      siblings
    );
    
    if (subtitleFile != null) {
      AppLogger.debug('找到字幕文件: ${subtitleFile.title}, URL: ${subtitleFile.mediaDownloadUrl}');
    } else {
      AppLogger.debug('在当前目录中未找到字幕文件');
    }
    
    return subtitleFile;
  }

  // 修改: 加载字幕内容
  Future<SubtitleList?> loadSubtitleContent(String url) async {
    try {
      // 首先尝试从缓存加载
      final cachedContent = await SubtitleCacheManager.getCachedContent(url);
      if (cachedContent != null) {
        AppLogger.debug('从缓存加载字幕: $url');
        return _parseSubtitleContent(cachedContent);
      }

      // 缓存未命中，从网络加载
      AppLogger.debug('从网络加载字幕: $url');
      final response = await _dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain),
      );
      AppLogger.debug('字幕文件下载状态: ${response.statusCode}');

      if (response.statusCode == 200) {
        final content = response.data ?? '';
        _checkContentSize(content);

        // 保存到缓存
        await SubtitleCacheManager.cacheContent(url, content);

        return _parseSubtitleContent(content);
      } else {
        throw Exception('字幕のダウンロードに失敗しました: ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.debug('字幕下载失败(Dio): ${e.type} $e');
      throw Exception('字幕のダウンロードに失敗しました: ${e.type}');
    } catch (e) {
      AppLogger.debug('字幕加载失败: $e');
      rethrow;
    }
  }

  // 新增: 解析字幕内容的私有方法
  void _checkContentSize(String content) {
    // ResponseType.plain でも巨大ボディはメモリ圧迫になるため上限で拒否する。
    if (content.length > _maxSubtitleBytes) {
      throw Exception('字幕ファイルが大きすぎます');
    }
  }

  SubtitleList? _parseSubtitleContent(String content) {
    AppLogger.debug('字幕文件内容预览: ${content.substring(0, content.length > 100 ? 100 : content.length)}...');
    
    final parser = SubtitleParserFactory.getParser(content);
    if (parser == null) {
      throw Exception('サポートされていない字幕形式です');
    }
    
    final subtitleList = parser.parse(content);
    AppLogger.debug('字幕解析完成，字幕数量: ${subtitleList.subtitles.length}');
    
    return subtitleList;
  }
} 