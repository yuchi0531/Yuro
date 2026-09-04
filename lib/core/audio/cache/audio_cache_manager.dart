import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:just_audio/just_audio.dart';
import 'package:asmrapp/utils/logger.dart';

/// prefetchFiles の結果。成功件数と失敗した URL の一覧を保持する。
class PrefetchResult {
  final int succeeded;
  final List<String> failedUrls;

  const PrefetchResult({
    required this.succeeded,
    required this.failedUrls,
  });

  int get failed => failedUrls.length;
  int get total => succeeded + failed;
  bool get isAllSuccess => failedUrls.isEmpty;
  bool get isAllFailure => succeeded == 0 && failedUrls.isNotEmpty;
}

/// 音频缓存管理器
/// 负责管理音频文件的缓存,对外隐藏具体的缓存实现
class AudioCacheManager {
  static const int _maxCacheSize = 1024 * 1024 * 1024; // 总缓存限制 1024MB
  static const Duration _cacheExpiration = Duration(days: 30);

  /// 创建音频源
  /// 内部处理缓存逻辑,对外只返回 AudioSource
  static Future<AudioSource> createAudioSource(String url) async {
    try {
      final cacheFile = await _getCacheFile(url);
      final fileName = _generateFileName(url);
      AppLogger.debug('准备创建音频源 - URL: $url, 缓存文件名: $fileName');
      
      // 检查缓存文件是否存在且有效
      final isValid = await _isCacheValid(cacheFile, fileName);
      
      if (isValid) {
        AppLogger.debug('[$fileName] 使用已有缓存文件');
        return _createCachingSource(url, cacheFile);
      }

      AppLogger.debug('[$fileName] 创建新的缓存源');
      return _createCachingSource(url, cacheFile);
      
    } catch (e) {
      AppLogger.error('创建缓存音频源失败,使用非缓存源', e);
      return ProgressiveAudioSource(Uri.parse(url));
    }
  }

  /// 音声ファイルを事前にダウンロード（キャッシュ）する
  /// 既存の createAudioSource と同じキャッシュ機構を利用し、個別の失敗は
  /// 収集して [PrefetchResult] として返す（throw はしない）。
  /// [onProgress] は (downloaded, total) を引数に呼ばれる。
  static Future<PrefetchResult> prefetchFiles(
    List<String> urls, {
    void Function(int downloaded, int total)? onProgress,
  }) async {
    final failedUrls = <String>[];
    var succeeded = 0;
    for (var i = 0; i < urls.length; i++) {
      final url = urls[i];
      try {
        await _prefetchUrl(url);
        succeeded++;
      } catch (e) {
        // 個別失敗は記録して続行
        failedUrls.add(url);
        AppLogger.error('音声ファイルの事前キャッシュに失敗: $url', e);
      }
      onProgress?.call(i + 1, urls.length);
    }
    return PrefetchResult(succeeded: succeeded, failedUrls: failedUrls);
  }

  /// 単一の音声 URL がキャッシュ済み（オフライン再生可能）かを判定する。
  /// ディレクトリ走査は行わず、対応するキャッシュファイルの存在＋有効期限のみ見る。
  static Future<bool> isUrlCached(String url) async {
    try {
      final cacheFile = await _getCacheFile(url);
      return _isCacheValidReadOnly(cacheFile);
    } catch (e) {
      AppLogger.error('キャッシュ有無の判定に失敗: $url', e);
      return false;
    }
  }

  /// 作品の音声 URL 群がキャッシュ済みかを判定する。
  /// [requireAll] が true（既定）の場合は全 URL が有効なときのみ true、
  /// false の場合は 1 件でも有効なら true。空リストは false。
  /// 判定は各ファイルの存在チェックのみで、短絡評価により早期に打ち切る。
  static Future<bool> isWorkCached(
    List<String> audioUrls, {
    bool requireAll = true,
  }) async {
    if (audioUrls.isEmpty) return false;
    try {
      if (requireAll) {
        for (final url in audioUrls) {
          if (!await isUrlCached(url)) return false;
        }
        return true;
      } else {
        for (final url in audioUrls) {
          if (await isUrlCached(url)) return true;
        }
        return false;
      }
    } catch (e) {
      AppLogger.error('作品キャッシュ有無の判定に失敗', e);
      return false;
    }
  }

  /// 単一の URL をダウンロードしてキャッシュする。
  /// すでにキャッシュが有効な場合は何もしない。
  static Future<void> _prefetchUrl(String url) async {
    final cacheFile = await _getCacheFile(url);
    final fileName = _generateFileName(url);

    if (await _isCacheValid(cacheFile, fileName)) {
      AppLogger.debug('[$fileName] 事前キャッシュ: キャッシュ済みのためスキップ');
      return;
    }

    // request() を呼ぶことでダウンロードが開始される。
    // ストリームを読み切ることでダウンロード完了まで待つ。
    // ignore: experimental_member_use
    final source = LockCachingAudioSource(
      Uri.parse(url),
      cacheFile: cacheFile,
    );
    // ignore: experimental_member_use
    final response = await source.request();
    await response.stream.drain<void>();
  }

  /// 清理过期和超量的缓存
  static Future<void> cleanCache() async {
    try {
      final cacheDir = await _getCacheDir();
      final files = await cacheDir.list().toList();
      
      // 按修改时间排序
      files.sort((a, b) {
        return a.statSync().modified.compareTo(b.statSync().modified);
      });

      var totalSize = 0;
      for (var file in files) {
        if (file is File) {
          final stat = await file.stat();
          
          // 检查是否过期
          if (DateTime.now().difference(stat.modified) > _cacheExpiration) {
            await file.delete();
            continue;
          }

          totalSize += stat.size;
          
          // 如果总大小超过限制,删除最旧的文件
          if (totalSize > _maxCacheSize) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      AppLogger.error('清理缓存失败', e);
    }
  }

  /// 获取缓存大小
  static Future<int> getCacheSize() async {
    try {
      final cacheDir = await _getCacheDir();
      final files = await cacheDir.list().toList();
      
      var totalSize = 0;
      for (var file in files) {
        if (file is File) {
          totalSize += (await file.stat()).size;
        }
      }
      return totalSize;
    } catch (e) {
      AppLogger.error('获取缓存大小失败', e);
      return 0;
    }
  }

  // 私有方法

  /// 创建缓存音频源
  static AudioSource _createCachingSource(String url, File cacheFile) {
    // ignore: experimental_member_use
    return LockCachingAudioSource(
      Uri.parse(url),
      cacheFile: cacheFile
    );
  }

  /// 检查缓存是否有效
  static Future<bool> _isCacheValid(File cacheFile, String fileName) async {
    final exists = await cacheFile.exists();
    if (!exists) {
      AppLogger.debug('[$fileName] 缓存验证: 文件不存在');
      return false;
    }

    try {
      final stat = await cacheFile.stat();
      final size = stat.size;
      final age = DateTime.now().difference(stat.modified);
      
      AppLogger.debug('[$fileName] 缓存验证: 大小=${size}bytes, 年龄=$age');
      
      // 移除单个文件大小检查，只保留过期检查
      if (age > _cacheExpiration) {
        AppLogger.debug('[$fileName] 缓存无效: 文件过期 ($age > $_cacheExpiration)');
        await cacheFile.delete();
        return false;
      }

      AppLogger.debug('[$fileName] 缓存验证: 有效');
      return true;
    } catch (e) {
      AppLogger.error('[$fileName] 检查缓存有效性失败', e);
      return false;
    }
  }

  /// キャッシュ有無の問い合わせ用。有効期限切れでも削除などの副作用を持たない。
  static Future<bool> _isCacheValidReadOnly(File cacheFile) async {
    if (!await cacheFile.exists()) return false;
    try {
      final stat = await cacheFile.stat();
      return DateTime.now().difference(stat.modified) <= _cacheExpiration;
    } catch (e) {
      AppLogger.error('キャッシュ有無の判定に失敗', e);
      return false;
    }
  }

  /// 获取缓存文件
  static Future<File> _getCacheFile(String url) async {
    final cacheDir = await _getCacheDir();
    final fileName = _generateFileName(url);
    return File('${cacheDir.path}/$fileName');
  }

  /// 生成缓存文件名
  static String _generateFileName(String url) {
    final bytes = utf8.encode(url);
    final digest = md5.convert(bytes);
    return digest.toString();
  }

  /// 获取缓存目录
  static Future<Directory> _getCacheDir() async {
    final cacheDir = await getTemporaryDirectory();
    final audioCacheDir = Directory('${cacheDir.path}/audio_cache');
    if (!await audioCacheDir.exists()) {
      await audioCacheDir.create(recursive: true);
    }
    return audioCacheDir;
  }
}