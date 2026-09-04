class FileSizeFormatter {
  static String format(int? size) {
    if (size == null) return '';
    if (size < 0) return '';
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;
    if (size < kb) {
      return '$size B';
    }
    if (size < mb) {
      return '${(size / kb).toStringAsFixed(2)} KB';
    }
    if (size < gb) {
      return '${(size / mb).toStringAsFixed(2)} MB';
    }
    return '${(size / gb).toStringAsFixed(2)} GB';
  }
}
