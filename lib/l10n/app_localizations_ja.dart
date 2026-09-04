// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'asmr.one';

  @override
  String get home => 'ホーム';

  @override
  String get recommend => 'おすすめ';

  @override
  String get popularWorksTitle => '人気作品';

  @override
  String get popularNav => '人気';

  @override
  String get favorites => 'お気に入り';

  @override
  String get history => '履歴';

  @override
  String get settings => '設定';

  @override
  String get login => 'ログイン';

  @override
  String get username => 'ユーザー名';

  @override
  String get password => 'パスワード';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get retry => '再試行';

  @override
  String get ok => 'OK';

  @override
  String get add => '追加';

  @override
  String get clear => 'クリア';

  @override
  String get delete => '削除';

  @override
  String get deleteAll => 'すべて削除';

  @override
  String get rename => '名前を変更';

  @override
  String get name => '名前';

  @override
  String get search => '検索';

  @override
  String get notPlaying => '再生していません';

  @override
  String get playbackSpeed => '再生速度';

  @override
  String get sleepTimer => 'スリープタイマー';

  @override
  String sleepTimerRemaining(Object remaining) {
    return 'スリープタイマー: 残り$remaining';
  }

  @override
  String get sleepOff => 'オフ';

  @override
  String sleepMinutes(Object minutes) {
    return '$minutes分';
  }

  @override
  String get sleepUntilTrackEnd => 'この曲の最後まで';

  @override
  String get wakeLockOn => '画面常時点灯をオン';

  @override
  String get wakeLockOff => '画面常時点灯をオフ';

  @override
  String get screenAlwaysOn => '画面常時点灯';

  @override
  String get searchHint => '検索...';

  @override
  String get searchHistory => '検索履歴';

  @override
  String get searchKeywordHint => 'キーワードを入力して検索';

  @override
  String get noResults => '結果が見つかりませんでした';

  @override
  String get subtitle => '字幕';

  @override
  String get subtitleOnly => '字幕あり';

  @override
  String get sort => '並び替え';

  @override
  String get sortNewest => '最新収録';

  @override
  String get sortOldest => '最も古い収録';

  @override
  String get sortReleaseDesc => '発売日（新しい順）';

  @override
  String get sortReleaseAsc => '発売日（古い順）';

  @override
  String get sortSalesDesc => '売上（多い順）';

  @override
  String get sortSalesAsc => '売上（少ない順）';

  @override
  String get sortPriceDesc => '価格（高い順）';

  @override
  String get sortPriceAsc => '価格（安い順）';

  @override
  String get sortRating => '評価';

  @override
  String get sortRatingDesc => '評価（高い順）';

  @override
  String get sortReviewCountDesc => 'レビュー数（多い順）';

  @override
  String get sortIdDesc => 'RJ番号（降順）';

  @override
  String get sortIdAsc => 'RJ番号（昇順）';

  @override
  String get sortRandom => 'ランダム';

  @override
  String get sortAsc => '昇順';

  @override
  String get sortDesc => '降順';

  @override
  String get theme => 'テーマ';

  @override
  String get themeSystem => 'システムに従う';

  @override
  String get themeLight => 'ライトモード';

  @override
  String get themeDark => 'ダークモード';

  @override
  String get dynamicColor => 'ダイナミックカラー';

  @override
  String get matchWallpaper => '壁紙に合わせる';

  @override
  String get themeColor => 'テーマカラー';

  @override
  String themeColorSemantics(Object label) {
    return 'テーマカラー: $label';
  }

  @override
  String get colorPurple => '紫';

  @override
  String get colorBlue => '青';

  @override
  String get colorTeal => 'ティール';

  @override
  String get colorGreen => '緑';

  @override
  String get colorOrange => 'オレンジ';

  @override
  String get colorRed => '赤';

  @override
  String get colorPink => 'ピンク';

  @override
  String get colorBlack => '黒';

  @override
  String get cacheManager => 'キャッシュ管理';

  @override
  String get ngFilter => 'NGフィルタ';

  @override
  String get ngFilterDescription => 'キーワードを含む作品を一覧から非表示にします';

  @override
  String get enterKeyword => 'キーワードを入力';

  @override
  String get noBlocklistKeywords => '登録されたキーワードはありません';

  @override
  String playFailed(Object error) {
    return '再生に失敗しました: $error';
  }

  @override
  String saving(Object done, Object total) {
    return '保存中... $done/$total';
  }

  @override
  String get saveComplete => '保存完了';

  @override
  String saveFailed(Object error) {
    return '保存に失敗しました: $error';
  }

  @override
  String get downloadAll => '全ファイルを保存';

  @override
  String get similarWorks => '関連作品';

  @override
  String get noSimilarWorks => '関連作品なし';

  @override
  String get checking => '確認中';

  @override
  String get mark => 'マーク';

  @override
  String get markStatus => 'マーク状態';

  @override
  String marked(Object status) {
    return '$statusにマークしました';
  }

  @override
  String markFailed(Object error) {
    return 'マークに失敗しました: $error';
  }

  @override
  String operationFailed(Object error) {
    return '操作に失敗しました: $error';
  }

  @override
  String get markWantToListen => '聞きたい';

  @override
  String get markListening => '再生中';

  @override
  String get markListened => '聴いた';

  @override
  String get markRelistening => '再聴';

  @override
  String get markOnHold => '保留';

  @override
  String get audioCache => '音声キャッシュ';

  @override
  String get subtitleCache => '字幕キャッシュ';

  @override
  String get totalCacheSize => '合計キャッシュサイズ';

  @override
  String get aboutCache => 'キャッシュについて';

  @override
  String get cacheDescription =>
      'キャッシュは最近再生した音声ファイルや字幕ファイルを保存し、再再生時の読み込みを高速化するために使用されます。期限切れや上限超過のキャッシュは自動的に削除されます。';

  @override
  String todayAt(Object time) {
    return '今日 $time';
  }

  @override
  String get yesterday => '昨日';

  @override
  String get playbackHistory => '再生履歴';

  @override
  String get noHistory => '履歴はありません';

  @override
  String positionLabel(Object minutes, Object seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String get newPlaylist => '新しいプレイリスト';

  @override
  String playlistCreated(Object name) {
    return '「$name」を作成しました';
  }

  @override
  String playlistRenamed(Object from, Object to) {
    return '「$from」を「$to」に変更しました';
  }

  @override
  String deletePlaylistConfirm(Object name) {
    return '「$name」を削除しますか？';
  }

  @override
  String playlistDeleted(Object name) {
    return '「$name」を削除しました';
  }

  @override
  String get operationFailedGeneric => '処理に失敗しました';

  @override
  String worksCount(Object count) {
    return '$count 作品';
  }

  @override
  String get noWorks => '作品がありません';

  @override
  String get addToFavoriteFolders => 'お気に入りフォルダに追加';

  @override
  String get noFavoriteFolders => 'お気に入りフォルダがありません';

  @override
  String get added => '追加しました';

  @override
  String get removed => '削除しました';

  @override
  String addRemoveResult(Object name, Object result) {
    return '$result: $name';
  }

  @override
  String get markedWorks => 'マークした作品';

  @override
  String get likedWorks => 'いいねした作品';

  @override
  String get fileList => 'ファイル一覧';

  @override
  String get noContent => 'コンテンツがありません';

  @override
  String get unknownWork => '不明な作品';

  @override
  String get unknownVa => '不明な声優';

  @override
  String get noLyrics => '歌詞なし';

  @override
  String get lyricOverlayOn => '浮動歌詞をオン';

  @override
  String get lyricOverlayPermission => '歌詞を表示するには浮動ウィンドウ権限が必要です。権限を許可しますか？';

  @override
  String get abRepeat => 'ABリピート';

  @override
  String get setPointA => 'A点を設定';

  @override
  String get setPointB => 'B点を設定';

  @override
  String get clearRepeat => 'リピート解除';

  @override
  String salesLabel(Object count) {
    return '売上 $count';
  }

  @override
  String get orderCreateDate => '収録日時';

  @override
  String get orderRelease => '発売日';

  @override
  String get orderSales => '売上';

  @override
  String get orderPrice => '価格';

  @override
  String get orderReviewCount => 'レビュー数';

  @override
  String get orderId => 'RJ番号';

  @override
  String get orderMyRating => '自分の評価';

  @override
  String get orderAllAge => '全年齢';

  @override
  String get rating => '評価';

  @override
  String get sortRatingAsc => '評価（低い順）';

  @override
  String get sortReviewCountAsc => 'レビュー数（少ない順）';

  @override
  String searchResultCount(Object shown, Object total) {
    return '全$total件中$shown件を表示';
  }

  @override
  String get locale_language => '言語';

  @override
  String get locale_system => 'システムに従う';

  @override
  String get locale_japanese => '日本語';

  @override
  String get locale_english => 'English';

  @override
  String get mode_single => '1曲リピート';

  @override
  String get mode_loop => '全曲リピート';

  @override
  String get mode_sequence => '順次再生';

  @override
  String get plbulk_edit => '編集';

  @override
  String get plbulk_done => '完了';

  @override
  String get plbulk_selectAll => '全選択';

  @override
  String plbulk_selectedCount(Object count) {
    return '$count件選択中';
  }

  @override
  String get plbulk_deleteTitle => 'プレイリストから削除';

  @override
  String plbulk_deleteConfirm(Object count) {
    return '選択した$count件をプレイリストから削除しますか？';
  }

  @override
  String plbulk_deleteSuccess(Object count) {
    return '$count件を削除しました';
  }

  @override
  String get plbulk_deleteFailed => '削除に失敗しました';

  @override
  String plbulk_deleteWithCount(Object count) {
    return '削除（$count件）';
  }

  @override
  String get rating_title => '作品を評価';

  @override
  String get rating_clear => '評価を解除';

  @override
  String get dl_noAudio => '保存できる音声ファイルがありません';

  @override
  String dl_partial(Object failed, Object success) {
    return '$success件保存完了、$failed件失敗しました';
  }

  @override
  String dl_allFailed(Object failed) {
    return '$failed件の保存に失敗しました';
  }

  @override
  String get dl_retry => '失敗分を再試行';

  @override
  String get sortx_recommendOrder => 'おすすめ順';

  @override
  String get sortx_popularOrder => '人気順';

  @override
  String get hist_clearAll => '履歴をすべて削除';

  @override
  String get hist_noAudio => '再生できる音声ファイルがありません';

  @override
  String mark_saveTarget(Object name) {
    return '保存先: $name';
  }

  @override
  String get offline_available => 'オフライン可';

  @override
  String get stats_title => '再生統計';

  @override
  String get stats_totalPlays => '履歴内件数';

  @override
  String get stats_uniqueWorks => '再生作品数';

  @override
  String get stats_activeDays => '記録日数';

  @override
  String get stats_favoriteHour => 'よく聴く時間帯';

  @override
  String get stats_recentWeek => '直近7日の再生';

  @override
  String get stats_recentPlays => '最近の再生';

  @override
  String get stats_noData => 'まだ再生履歴がありません';

  @override
  String stats_hourValue(Object hour) {
    return '$hour時台';
  }

  @override
  String get stats_noFavoriteHour => 'データなし';

  @override
  String get lyric_specifyManually => '手動で指定';

  @override
  String get lyric_manualTitle => '字幕を手動で指定';

  @override
  String get lyric_urlHint => '字幕URLを入力（.lrc / .vtt）';

  @override
  String get lyric_load => '読み込む';

  @override
  String get lyric_emptyUrl => 'URLを入力してください';

  @override
  String get lyric_invalidUrl => '有効なhttp(s) URLを入力してください';

  @override
  String get lyric_unsupportedFormat => '対応形式は .lrc / .vtt です';

  @override
  String get lyric_fileList => '同じフォルダの字幕ファイル';

  @override
  String get lyric_noCandidates => '同じフォルダに字幕ファイルがありません';

  @override
  String lyric_loadFailed(Object error) {
    return '字幕の読み込みに失敗しました: $error';
  }

  @override
  String get backupTitle => 'バックアップ';

  @override
  String get backupDescription => '設定・履歴・評価をJSONで保存・復元します';

  @override
  String get backupExport => 'エクスポート（ファイル保存）';

  @override
  String get backupExportDone => 'バックアップを保存しました';

  @override
  String backupExportFailed(Object error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String get backupImportFile => 'インポート（ファイルから）';

  @override
  String get backupImportClipboard => 'インポート（クリップボードから）';

  @override
  String get backupImportDone => 'バックアップを復元しました';

  @override
  String backupImportFailed(Object error) {
    return 'インポートに失敗しました: $error';
  }

  @override
  String get backupFileNotFound => 'バックアップファイルが見つかりません';

  @override
  String get backupClipboardTitle => 'クリップボードからインポート';

  @override
  String get backupClipboardHint => 'バックアップJSONを貼り付け';

  @override
  String get widget_resumeTitle => '続きから再生';

  @override
  String get widget_resumeSubtitle => '前回の続きから再生';

  @override
  String get widget_resumeEmpty => '続きから再生できる作品がありません';
}
