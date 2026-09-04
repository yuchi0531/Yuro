import 'package:asmrapp/core/audio/i_audio_player_service.dart';
import 'package:asmrapp/core/audio/models/audio_track_info.dart';
import 'package:asmrapp/core/audio/models/play_mode.dart';
import 'package:asmrapp/core/audio/models/playback_context.dart';
import 'package:asmrapp/core/shortcuts/app_shortcuts.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/data/models/files/files.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:flutter_test/flutter_test.dart';

PlaybackContext _stubContext() {
  final file = Child(title: 'track01.mp3', type: 'audio');
  return PlaybackContext(
    work: Work(id: 1, title: 'stub'),
    files: Files(children: [file]),
    currentFile: file,
  );
}

class FakeAudioService implements IAudioPlayerService {
  PlaybackContext? stubContext;
  bool restoreThrows = false;
  int restoreCalls = 0;
  int resumeCalls = 0;

  @override
  PlaybackContext? get currentContext => stubContext;

  @override
  Future<void> restorePlaybackState() async {
    restoreCalls++;
    if (restoreThrows) {
      throw StateError('restore failed');
    }
    stubContext ??= _stubContext();
  }

  @override
  Future<void> resume() async {
    resumeCalls++;
  }

  @override
  Future<void> dispose() async {}

  @override
  Future<void> next() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> playWithContext(PlaybackContext context) async {}

  @override
  Future<void> previous() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setPlayMode(PlayMode mode) async {}

  @override
  Future<void> setSpeed(double speed) async {}

  @override
  Future<void> savePlaybackState() async {}

  @override
  Future<void> stop() async {}

  @override
  AudioTrackInfo? get currentTrack => null;

  @override
  double get speed => 1.0;
}

void main() {
  test('unknown shortcut action is ignored', () async {
    final service = FakeAudioService();
    expect(await AppShortcuts.handleAction('unknown', service), isFalse);
    expect(service.restoreCalls, 0);
    expect(service.resumeCalls, 0);
  });

  test('null shortcut action is ignored', () async {
    final service = FakeAudioService();
    expect(await AppShortcuts.handleAction(null, service), isFalse);
  });

  test('resume reuses already-restored context without restoring', () async {
    final service = FakeAudioService()..stubContext = _stubContext();
    expect(await AppShortcuts.handleAction('resume', service), isTrue);
    expect(service.restoreCalls, 0);
    expect(service.resumeCalls, 1);
  });

  test('resume restores PlaybackState first when context is missing', () async {
    final service = FakeAudioService();
    expect(await AppShortcuts.handleAction('resume', service), isTrue);
    expect(service.restoreCalls, 1);
    expect(service.resumeCalls, 1);
  });

  test('resume returns false when restore throws', () async {
    final service = FakeAudioService()..restoreThrows = true;
    expect(await AppShortcuts.handleAction('resume', service), isFalse);
    expect(service.resumeCalls, 0);
  });
}
