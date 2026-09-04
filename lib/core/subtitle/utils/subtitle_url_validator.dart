/// 手動字幕URLのバリデーション。
enum SubtitleUrlError { empty, invalidUrl, unsupportedFormat }

class SubtitleUrlValidator {
  static const supportedExtensions = ['.lrc', '.vtt'];

  /// 有効なら null、無効なら理由を返す。
  static SubtitleUrlError? validate(String? input) {
    final text = input?.trim() ?? '';
    if (text.isEmpty) return SubtitleUrlError.empty;

    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return SubtitleUrlError.invalidUrl;
    }

    final path = uri.path.toLowerCase();
    final supported =
        supportedExtensions.any((ext) => path.endsWith(ext));
    if (!supported) return SubtitleUrlError.unsupportedFormat;

    return null;
  }

  static String normalize(String input) => input.trim();
}
