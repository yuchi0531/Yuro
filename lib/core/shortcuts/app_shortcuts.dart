import 'package:asmrapp/core/audio/i_audio_player_service.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:flutter/services.dart';

/// Android アプリショートカット（続きから再生）の受け口。
///
/// static shortcuts (`res/xml/shortcuts.xml`) -> `MainActivity` ->
/// `MethodChannel('one.asmr.yuro/shortcuts')` の順で起動アクションが届く。
/// 再生の再開は既存の PlaybackState 復元経路
/// (`restorePlaybackState` + `resume`) のみを使う。新規プラグイン不要。
class AppShortcuts {
  AppShortcuts._();

  static const String channelName = 'one.asmr.yuro/shortcuts';
  static const String actionResume = 'resume';

  static const MethodChannel channel = MethodChannel(channelName);

  /// コールドスタート時に保留された起動アクションを取得する。
  /// 取得後はネイティブ側でクリアされる。対象外の場合は null。
  static Future<String?> consumeInitialAction() async {
    try {
      return await channel.invokeMethod<String>('getInitialShortcutAction');
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      AppLogger.debug('ショートカット起動の取得に失敗: $e');
      return null;
    }
  }

  /// アプリ実行中のショートカット起動通知を購読する。
  static void listen(void Function(String action) onAction) {
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcutAction' && call.arguments is String) {
        onAction(call.arguments as String);
      }
    });
  }

  /// 既存の PlaybackState 復元経路で再生を再開する。
  /// 復元対象が何もなければ false を返す。
  static Future<bool> resumeFromShortcut(
    IAudioPlayerService audioService,
  ) async {
    try {
      if (audioService.currentContext == null) {
        await audioService.restorePlaybackState();
      }
      if (audioService.currentContext == null) {
        return false;
      }
      await audioService.resume();
      return true;
    } catch (e) {
      AppLogger.debug('ショートカットからの再生再開に失敗: $e');
      return false;
    }
  }

  /// ショートカットアクションを処理する。処理したら true。
  static Future<bool> handleAction(
    String? action,
    IAudioPlayerService audioService,
  ) async {
    if (action == actionResume) {
      return resumeFromShortcut(audioService);
    }
    return false;
  }
}
