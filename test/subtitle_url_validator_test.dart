import 'package:flutter_test/flutter_test.dart';
import 'package:asmrapp/core/subtitle/utils/subtitle_url_validator.dart';

void main() {
  test('empty input', () {
    expect(SubtitleUrlValidator.validate(null), SubtitleUrlError.empty);
    expect(SubtitleUrlValidator.validate('   '), SubtitleUrlError.empty);
  });

  test('invalid url', () {
    expect(
      SubtitleUrlValidator.validate('not a url'),
      SubtitleUrlError.invalidUrl,
    );
    expect(
      SubtitleUrlValidator.validate('ftp://example.com/a.lrc'),
      SubtitleUrlError.invalidUrl,
    );
  });

  test('unsupported format', () {
    expect(
      SubtitleUrlValidator.validate('https://example.com/a.srt'),
      SubtitleUrlError.unsupportedFormat,
    );
    expect(
      SubtitleUrlValidator.validate('https://example.com/a'),
      SubtitleUrlError.unsupportedFormat,
    );
  });

  test('valid urls', () {
    expect(
      SubtitleUrlValidator.validate('https://example.com/a.lrc'),
      isNull,
    );
    expect(
      SubtitleUrlValidator.validate('http://example.com/dir/b.VTT?t=1'),
      isNull,
    );
    expect(
      SubtitleUrlValidator.validate('  https://example.com/a.lrc  '),
      isNull,
    );
  });
}
