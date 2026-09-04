import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja')
  ];

  /// No description provided for @appName.
  ///
  /// In ja, this message translates to:
  /// **'asmr.one'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In ja, this message translates to:
  /// **'ホーム'**
  String get home;

  /// No description provided for @recommend.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ'**
  String get recommend;

  /// No description provided for @popularWorksTitle.
  ///
  /// In ja, this message translates to:
  /// **'人気作品'**
  String get popularWorksTitle;

  /// No description provided for @popularNav.
  ///
  /// In ja, this message translates to:
  /// **'人気'**
  String get popularNav;

  /// No description provided for @favorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get favorites;

  /// No description provided for @history.
  ///
  /// In ja, this message translates to:
  /// **'履歴'**
  String get history;

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @login.
  ///
  /// In ja, this message translates to:
  /// **'ログイン'**
  String get login;

  /// No description provided for @username.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー名'**
  String get username;

  /// No description provided for @password.
  ///
  /// In ja, this message translates to:
  /// **'パスワード'**
  String get password;

  /// No description provided for @cancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ja, this message translates to:
  /// **'確認'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @add.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get add;

  /// No description provided for @clear.
  ///
  /// In ja, this message translates to:
  /// **'クリア'**
  String get clear;

  /// No description provided for @delete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get delete;

  /// No description provided for @deleteAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて削除'**
  String get deleteAll;

  /// No description provided for @rename.
  ///
  /// In ja, this message translates to:
  /// **'名前を変更'**
  String get rename;

  /// No description provided for @name.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get name;

  /// No description provided for @search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get search;

  /// No description provided for @notPlaying.
  ///
  /// In ja, this message translates to:
  /// **'再生していません'**
  String get notPlaying;

  /// No description provided for @playbackSpeed.
  ///
  /// In ja, this message translates to:
  /// **'再生速度'**
  String get playbackSpeed;

  /// No description provided for @sleepTimer.
  ///
  /// In ja, this message translates to:
  /// **'スリープタイマー'**
  String get sleepTimer;

  /// No description provided for @sleepTimerRemaining.
  ///
  /// In ja, this message translates to:
  /// **'スリープタイマー: 残り{remaining}'**
  String sleepTimerRemaining(Object remaining);

  /// No description provided for @sleepOff.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In ja, this message translates to:
  /// **'{minutes}分'**
  String sleepMinutes(Object minutes);

  /// No description provided for @sleepUntilTrackEnd.
  ///
  /// In ja, this message translates to:
  /// **'この曲の最後まで'**
  String get sleepUntilTrackEnd;

  /// No description provided for @wakeLockOn.
  ///
  /// In ja, this message translates to:
  /// **'画面常時点灯をオン'**
  String get wakeLockOn;

  /// No description provided for @wakeLockOff.
  ///
  /// In ja, this message translates to:
  /// **'画面常時点灯をオフ'**
  String get wakeLockOff;

  /// No description provided for @screenAlwaysOn.
  ///
  /// In ja, this message translates to:
  /// **'画面常時点灯'**
  String get screenAlwaysOn;

  /// No description provided for @searchHint.
  ///
  /// In ja, this message translates to:
  /// **'検索...'**
  String get searchHint;

  /// No description provided for @searchHistory.
  ///
  /// In ja, this message translates to:
  /// **'検索履歴'**
  String get searchHistory;

  /// No description provided for @searchKeywordHint.
  ///
  /// In ja, this message translates to:
  /// **'キーワードを入力して検索'**
  String get searchKeywordHint;

  /// No description provided for @noResults.
  ///
  /// In ja, this message translates to:
  /// **'結果が見つかりませんでした'**
  String get noResults;

  /// No description provided for @subtitle.
  ///
  /// In ja, this message translates to:
  /// **'字幕'**
  String get subtitle;

  /// No description provided for @subtitleOnly.
  ///
  /// In ja, this message translates to:
  /// **'字幕あり'**
  String get subtitleOnly;

  /// No description provided for @sort.
  ///
  /// In ja, this message translates to:
  /// **'並び替え'**
  String get sort;

  /// No description provided for @sortNewest.
  ///
  /// In ja, this message translates to:
  /// **'最新収録'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In ja, this message translates to:
  /// **'最も古い収録'**
  String get sortOldest;

  /// No description provided for @sortReleaseDesc.
  ///
  /// In ja, this message translates to:
  /// **'発売日（新しい順）'**
  String get sortReleaseDesc;

  /// No description provided for @sortReleaseAsc.
  ///
  /// In ja, this message translates to:
  /// **'発売日（古い順）'**
  String get sortReleaseAsc;

  /// No description provided for @sortSalesDesc.
  ///
  /// In ja, this message translates to:
  /// **'売上（多い順）'**
  String get sortSalesDesc;

  /// No description provided for @sortSalesAsc.
  ///
  /// In ja, this message translates to:
  /// **'売上（少ない順）'**
  String get sortSalesAsc;

  /// No description provided for @sortPriceDesc.
  ///
  /// In ja, this message translates to:
  /// **'価格（高い順）'**
  String get sortPriceDesc;

  /// No description provided for @sortPriceAsc.
  ///
  /// In ja, this message translates to:
  /// **'価格（安い順）'**
  String get sortPriceAsc;

  /// No description provided for @sortRating.
  ///
  /// In ja, this message translates to:
  /// **'評価'**
  String get sortRating;

  /// No description provided for @sortRatingDesc.
  ///
  /// In ja, this message translates to:
  /// **'評価（高い順）'**
  String get sortRatingDesc;

  /// No description provided for @sortReviewCountDesc.
  ///
  /// In ja, this message translates to:
  /// **'レビュー数（多い順）'**
  String get sortReviewCountDesc;

  /// No description provided for @sortIdDesc.
  ///
  /// In ja, this message translates to:
  /// **'RJ番号（降順）'**
  String get sortIdDesc;

  /// No description provided for @sortIdAsc.
  ///
  /// In ja, this message translates to:
  /// **'RJ番号（昇順）'**
  String get sortIdAsc;

  /// No description provided for @sortRandom.
  ///
  /// In ja, this message translates to:
  /// **'ランダム'**
  String get sortRandom;

  /// No description provided for @sortAsc.
  ///
  /// In ja, this message translates to:
  /// **'昇順'**
  String get sortAsc;

  /// No description provided for @sortDesc.
  ///
  /// In ja, this message translates to:
  /// **'降順'**
  String get sortDesc;

  /// No description provided for @theme.
  ///
  /// In ja, this message translates to:
  /// **'テーマ'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ja, this message translates to:
  /// **'システムに従う'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ja, this message translates to:
  /// **'ライトモード'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ja, this message translates to:
  /// **'ダークモード'**
  String get themeDark;

  /// No description provided for @dynamicColor.
  ///
  /// In ja, this message translates to:
  /// **'ダイナミックカラー'**
  String get dynamicColor;

  /// No description provided for @matchWallpaper.
  ///
  /// In ja, this message translates to:
  /// **'壁紙に合わせる'**
  String get matchWallpaper;

  /// No description provided for @themeColor.
  ///
  /// In ja, this message translates to:
  /// **'テーマカラー'**
  String get themeColor;

  /// No description provided for @themeColorSemantics.
  ///
  /// In ja, this message translates to:
  /// **'テーマカラー: {label}'**
  String themeColorSemantics(Object label);

  /// No description provided for @colorPurple.
  ///
  /// In ja, this message translates to:
  /// **'紫'**
  String get colorPurple;

  /// No description provided for @colorBlue.
  ///
  /// In ja, this message translates to:
  /// **'青'**
  String get colorBlue;

  /// No description provided for @colorTeal.
  ///
  /// In ja, this message translates to:
  /// **'ティール'**
  String get colorTeal;

  /// No description provided for @colorGreen.
  ///
  /// In ja, this message translates to:
  /// **'緑'**
  String get colorGreen;

  /// No description provided for @colorOrange.
  ///
  /// In ja, this message translates to:
  /// **'オレンジ'**
  String get colorOrange;

  /// No description provided for @colorRed.
  ///
  /// In ja, this message translates to:
  /// **'赤'**
  String get colorRed;

  /// No description provided for @colorPink.
  ///
  /// In ja, this message translates to:
  /// **'ピンク'**
  String get colorPink;

  /// No description provided for @colorBlack.
  ///
  /// In ja, this message translates to:
  /// **'黒'**
  String get colorBlack;

  /// No description provided for @cacheManager.
  ///
  /// In ja, this message translates to:
  /// **'キャッシュ管理'**
  String get cacheManager;

  /// No description provided for @ngFilter.
  ///
  /// In ja, this message translates to:
  /// **'NGフィルタ'**
  String get ngFilter;

  /// No description provided for @ngFilterDescription.
  ///
  /// In ja, this message translates to:
  /// **'キーワードを含む作品を一覧から非表示にします'**
  String get ngFilterDescription;

  /// No description provided for @enterKeyword.
  ///
  /// In ja, this message translates to:
  /// **'キーワードを入力'**
  String get enterKeyword;

  /// No description provided for @noBlocklistKeywords.
  ///
  /// In ja, this message translates to:
  /// **'登録されたキーワードはありません'**
  String get noBlocklistKeywords;

  /// No description provided for @playFailed.
  ///
  /// In ja, this message translates to:
  /// **'再生に失敗しました: {error}'**
  String playFailed(Object error);

  /// No description provided for @saving.
  ///
  /// In ja, this message translates to:
  /// **'保存中... {done}/{total}'**
  String saving(Object done, Object total);

  /// No description provided for @saveComplete.
  ///
  /// In ja, this message translates to:
  /// **'保存完了'**
  String get saveComplete;

  /// No description provided for @saveFailed.
  ///
  /// In ja, this message translates to:
  /// **'保存に失敗しました: {error}'**
  String saveFailed(Object error);

  /// No description provided for @downloadAll.
  ///
  /// In ja, this message translates to:
  /// **'全ファイルを保存'**
  String get downloadAll;

  /// No description provided for @similarWorks.
  ///
  /// In ja, this message translates to:
  /// **'関連作品'**
  String get similarWorks;

  /// No description provided for @noSimilarWorks.
  ///
  /// In ja, this message translates to:
  /// **'関連作品なし'**
  String get noSimilarWorks;

  /// No description provided for @checking.
  ///
  /// In ja, this message translates to:
  /// **'確認中'**
  String get checking;

  /// No description provided for @mark.
  ///
  /// In ja, this message translates to:
  /// **'マーク'**
  String get mark;

  /// No description provided for @markStatus.
  ///
  /// In ja, this message translates to:
  /// **'マーク状態'**
  String get markStatus;

  /// No description provided for @marked.
  ///
  /// In ja, this message translates to:
  /// **'{status}にマークしました'**
  String marked(Object status);

  /// No description provided for @markFailed.
  ///
  /// In ja, this message translates to:
  /// **'マークに失敗しました: {error}'**
  String markFailed(Object error);

  /// No description provided for @operationFailed.
  ///
  /// In ja, this message translates to:
  /// **'操作に失敗しました: {error}'**
  String operationFailed(Object error);

  /// No description provided for @markWantToListen.
  ///
  /// In ja, this message translates to:
  /// **'聞きたい'**
  String get markWantToListen;

  /// No description provided for @markListening.
  ///
  /// In ja, this message translates to:
  /// **'再生中'**
  String get markListening;

  /// No description provided for @markListened.
  ///
  /// In ja, this message translates to:
  /// **'聴いた'**
  String get markListened;

  /// No description provided for @markRelistening.
  ///
  /// In ja, this message translates to:
  /// **'再聴'**
  String get markRelistening;

  /// No description provided for @markOnHold.
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get markOnHold;

  /// No description provided for @audioCache.
  ///
  /// In ja, this message translates to:
  /// **'音声キャッシュ'**
  String get audioCache;

  /// No description provided for @subtitleCache.
  ///
  /// In ja, this message translates to:
  /// **'字幕キャッシュ'**
  String get subtitleCache;

  /// No description provided for @totalCacheSize.
  ///
  /// In ja, this message translates to:
  /// **'合計キャッシュサイズ'**
  String get totalCacheSize;

  /// No description provided for @aboutCache.
  ///
  /// In ja, this message translates to:
  /// **'キャッシュについて'**
  String get aboutCache;

  /// No description provided for @cacheDescription.
  ///
  /// In ja, this message translates to:
  /// **'キャッシュは最近再生した音声ファイルや字幕ファイルを保存し、再再生時の読み込みを高速化するために使用されます。期限切れや上限超過のキャッシュは自動的に削除されます。'**
  String get cacheDescription;

  /// No description provided for @todayAt.
  ///
  /// In ja, this message translates to:
  /// **'今日 {time}'**
  String todayAt(Object time);

  /// No description provided for @yesterday.
  ///
  /// In ja, this message translates to:
  /// **'昨日'**
  String get yesterday;

  /// No description provided for @playbackHistory.
  ///
  /// In ja, this message translates to:
  /// **'再生履歴'**
  String get playbackHistory;

  /// No description provided for @noHistory.
  ///
  /// In ja, this message translates to:
  /// **'履歴はありません'**
  String get noHistory;

  /// No description provided for @positionLabel.
  ///
  /// In ja, this message translates to:
  /// **'{minutes}分{seconds}秒'**
  String positionLabel(Object minutes, Object seconds);

  /// No description provided for @newPlaylist.
  ///
  /// In ja, this message translates to:
  /// **'新しいプレイリスト'**
  String get newPlaylist;

  /// No description provided for @playlistCreated.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を作成しました'**
  String playlistCreated(Object name);

  /// No description provided for @playlistRenamed.
  ///
  /// In ja, this message translates to:
  /// **'「{from}」を「{to}」に変更しました'**
  String playlistRenamed(Object from, Object to);

  /// No description provided for @deletePlaylistConfirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を削除しますか？'**
  String deletePlaylistConfirm(Object name);

  /// No description provided for @playlistDeleted.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を削除しました'**
  String playlistDeleted(Object name);

  /// No description provided for @operationFailedGeneric.
  ///
  /// In ja, this message translates to:
  /// **'処理に失敗しました'**
  String get operationFailedGeneric;

  /// No description provided for @worksCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 作品'**
  String worksCount(Object count);

  /// No description provided for @noWorks.
  ///
  /// In ja, this message translates to:
  /// **'作品がありません'**
  String get noWorks;

  /// No description provided for @addToFavoriteFolders.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りフォルダに追加'**
  String get addToFavoriteFolders;

  /// No description provided for @noFavoriteFolders.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りフォルダがありません'**
  String get noFavoriteFolders;

  /// No description provided for @added.
  ///
  /// In ja, this message translates to:
  /// **'追加しました'**
  String get added;

  /// No description provided for @removed.
  ///
  /// In ja, this message translates to:
  /// **'削除しました'**
  String get removed;

  /// No description provided for @addRemoveResult.
  ///
  /// In ja, this message translates to:
  /// **'{result}: {name}'**
  String addRemoveResult(Object name, Object result);

  /// No description provided for @markedWorks.
  ///
  /// In ja, this message translates to:
  /// **'マークした作品'**
  String get markedWorks;

  /// No description provided for @likedWorks.
  ///
  /// In ja, this message translates to:
  /// **'いいねした作品'**
  String get likedWorks;

  /// No description provided for @fileList.
  ///
  /// In ja, this message translates to:
  /// **'ファイル一覧'**
  String get fileList;

  /// No description provided for @noContent.
  ///
  /// In ja, this message translates to:
  /// **'コンテンツがありません'**
  String get noContent;

  /// No description provided for @unknownWork.
  ///
  /// In ja, this message translates to:
  /// **'不明な作品'**
  String get unknownWork;

  /// No description provided for @unknownVa.
  ///
  /// In ja, this message translates to:
  /// **'不明な声優'**
  String get unknownVa;

  /// No description provided for @noLyrics.
  ///
  /// In ja, this message translates to:
  /// **'歌詞なし'**
  String get noLyrics;

  /// No description provided for @lyricOverlayOn.
  ///
  /// In ja, this message translates to:
  /// **'浮動歌詞をオン'**
  String get lyricOverlayOn;

  /// No description provided for @lyricOverlayPermission.
  ///
  /// In ja, this message translates to:
  /// **'歌詞を表示するには浮動ウィンドウ権限が必要です。権限を許可しますか？'**
  String get lyricOverlayPermission;

  /// No description provided for @abRepeat.
  ///
  /// In ja, this message translates to:
  /// **'ABリピート'**
  String get abRepeat;

  /// No description provided for @setPointA.
  ///
  /// In ja, this message translates to:
  /// **'A点を設定'**
  String get setPointA;

  /// No description provided for @setPointB.
  ///
  /// In ja, this message translates to:
  /// **'B点を設定'**
  String get setPointB;

  /// No description provided for @clearRepeat.
  ///
  /// In ja, this message translates to:
  /// **'リピート解除'**
  String get clearRepeat;

  /// No description provided for @salesLabel.
  ///
  /// In ja, this message translates to:
  /// **'売上 {count}'**
  String salesLabel(Object count);

  /// No description provided for @orderCreateDate.
  ///
  /// In ja, this message translates to:
  /// **'収録日時'**
  String get orderCreateDate;

  /// No description provided for @orderRelease.
  ///
  /// In ja, this message translates to:
  /// **'発売日'**
  String get orderRelease;

  /// No description provided for @orderSales.
  ///
  /// In ja, this message translates to:
  /// **'売上'**
  String get orderSales;

  /// No description provided for @orderPrice.
  ///
  /// In ja, this message translates to:
  /// **'価格'**
  String get orderPrice;

  /// No description provided for @orderReviewCount.
  ///
  /// In ja, this message translates to:
  /// **'レビュー数'**
  String get orderReviewCount;

  /// No description provided for @orderId.
  ///
  /// In ja, this message translates to:
  /// **'RJ番号'**
  String get orderId;

  /// No description provided for @orderMyRating.
  ///
  /// In ja, this message translates to:
  /// **'自分の評価'**
  String get orderMyRating;

  /// No description provided for @orderAllAge.
  ///
  /// In ja, this message translates to:
  /// **'全年齢'**
  String get orderAllAge;

  /// No description provided for @rating.
  ///
  /// In ja, this message translates to:
  /// **'評価'**
  String get rating;

  /// No description provided for @sortRatingAsc.
  ///
  /// In ja, this message translates to:
  /// **'評価（低い順）'**
  String get sortRatingAsc;

  /// No description provided for @sortReviewCountAsc.
  ///
  /// In ja, this message translates to:
  /// **'レビュー数（少ない順）'**
  String get sortReviewCountAsc;

  /// No description provided for @searchResultCount.
  ///
  /// In ja, this message translates to:
  /// **'全{total}件中{shown}件を表示'**
  String searchResultCount(Object shown, Object total);

  /// No description provided for @locale_language.
  ///
  /// In ja, this message translates to:
  /// **'言語'**
  String get locale_language;

  /// No description provided for @locale_system.
  ///
  /// In ja, this message translates to:
  /// **'システムに従う'**
  String get locale_system;

  /// No description provided for @locale_japanese.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get locale_japanese;

  /// No description provided for @locale_english.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get locale_english;

  /// No description provided for @mode_single.
  ///
  /// In ja, this message translates to:
  /// **'1曲リピート'**
  String get mode_single;

  /// No description provided for @mode_loop.
  ///
  /// In ja, this message translates to:
  /// **'全曲リピート'**
  String get mode_loop;

  /// No description provided for @mode_sequence.
  ///
  /// In ja, this message translates to:
  /// **'順次再生'**
  String get mode_sequence;

  /// No description provided for @plbulk_edit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get plbulk_edit;

  /// No description provided for @plbulk_done.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get plbulk_done;

  /// No description provided for @plbulk_selectAll.
  ///
  /// In ja, this message translates to:
  /// **'全選択'**
  String get plbulk_selectAll;

  /// No description provided for @plbulk_selectedCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件選択中'**
  String plbulk_selectedCount(Object count);

  /// No description provided for @plbulk_deleteTitle.
  ///
  /// In ja, this message translates to:
  /// **'プレイリストから削除'**
  String get plbulk_deleteTitle;

  /// No description provided for @plbulk_deleteConfirm.
  ///
  /// In ja, this message translates to:
  /// **'選択した{count}件をプレイリストから削除しますか？'**
  String plbulk_deleteConfirm(Object count);

  /// No description provided for @plbulk_deleteSuccess.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を削除しました'**
  String plbulk_deleteSuccess(Object count);

  /// No description provided for @plbulk_deleteFailed.
  ///
  /// In ja, this message translates to:
  /// **'削除に失敗しました'**
  String get plbulk_deleteFailed;

  /// No description provided for @plbulk_deleteWithCount.
  ///
  /// In ja, this message translates to:
  /// **'削除（{count}件）'**
  String plbulk_deleteWithCount(Object count);

  /// No description provided for @rating_title.
  ///
  /// In ja, this message translates to:
  /// **'作品を評価'**
  String get rating_title;

  /// No description provided for @rating_clear.
  ///
  /// In ja, this message translates to:
  /// **'評価を解除'**
  String get rating_clear;

  /// No description provided for @dl_noAudio.
  ///
  /// In ja, this message translates to:
  /// **'保存できる音声ファイルがありません'**
  String get dl_noAudio;

  /// No description provided for @dl_partial.
  ///
  /// In ja, this message translates to:
  /// **'{success}件保存完了、{failed}件失敗しました'**
  String dl_partial(Object failed, Object success);

  /// No description provided for @dl_allFailed.
  ///
  /// In ja, this message translates to:
  /// **'{failed}件の保存に失敗しました'**
  String dl_allFailed(Object failed);

  /// No description provided for @dl_retry.
  ///
  /// In ja, this message translates to:
  /// **'失敗分を再試行'**
  String get dl_retry;

  /// No description provided for @sortx_recommendOrder.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ順'**
  String get sortx_recommendOrder;

  /// No description provided for @sortx_popularOrder.
  ///
  /// In ja, this message translates to:
  /// **'人気順'**
  String get sortx_popularOrder;

  /// No description provided for @hist_clearAll.
  ///
  /// In ja, this message translates to:
  /// **'履歴をすべて削除'**
  String get hist_clearAll;

  /// No description provided for @hist_noAudio.
  ///
  /// In ja, this message translates to:
  /// **'再生できる音声ファイルがありません'**
  String get hist_noAudio;

  /// No description provided for @mark_saveTarget.
  ///
  /// In ja, this message translates to:
  /// **'保存先: {name}'**
  String mark_saveTarget(Object name);

  /// No description provided for @offline_available.
  ///
  /// In ja, this message translates to:
  /// **'オフライン可'**
  String get offline_available;

  /// No description provided for @stats_title.
  ///
  /// In ja, this message translates to:
  /// **'再生統計'**
  String get stats_title;

  /// No description provided for @stats_totalPlays.
  ///
  /// In ja, this message translates to:
  /// **'履歴内件数'**
  String get stats_totalPlays;

  /// No description provided for @stats_uniqueWorks.
  ///
  /// In ja, this message translates to:
  /// **'再生作品数'**
  String get stats_uniqueWorks;

  /// No description provided for @stats_activeDays.
  ///
  /// In ja, this message translates to:
  /// **'記録日数'**
  String get stats_activeDays;

  /// No description provided for @stats_favoriteHour.
  ///
  /// In ja, this message translates to:
  /// **'よく聴く時間帯'**
  String get stats_favoriteHour;

  /// No description provided for @stats_recentWeek.
  ///
  /// In ja, this message translates to:
  /// **'直近7日の再生'**
  String get stats_recentWeek;

  /// No description provided for @stats_recentPlays.
  ///
  /// In ja, this message translates to:
  /// **'最近の再生'**
  String get stats_recentPlays;

  /// No description provided for @stats_noData.
  ///
  /// In ja, this message translates to:
  /// **'まだ再生履歴がありません'**
  String get stats_noData;

  /// No description provided for @stats_hourValue.
  ///
  /// In ja, this message translates to:
  /// **'{hour}時台'**
  String stats_hourValue(Object hour);

  /// No description provided for @stats_noFavoriteHour.
  ///
  /// In ja, this message translates to:
  /// **'データなし'**
  String get stats_noFavoriteHour;

  /// No description provided for @lyric_specifyManually.
  ///
  /// In ja, this message translates to:
  /// **'手動で指定'**
  String get lyric_specifyManually;

  /// No description provided for @lyric_manualTitle.
  ///
  /// In ja, this message translates to:
  /// **'字幕を手動で指定'**
  String get lyric_manualTitle;

  /// No description provided for @lyric_urlHint.
  ///
  /// In ja, this message translates to:
  /// **'字幕URLを入力（.lrc / .vtt）'**
  String get lyric_urlHint;

  /// No description provided for @lyric_load.
  ///
  /// In ja, this message translates to:
  /// **'読み込む'**
  String get lyric_load;

  /// No description provided for @lyric_emptyUrl.
  ///
  /// In ja, this message translates to:
  /// **'URLを入力してください'**
  String get lyric_emptyUrl;

  /// No description provided for @lyric_invalidUrl.
  ///
  /// In ja, this message translates to:
  /// **'有効なhttp(s) URLを入力してください'**
  String get lyric_invalidUrl;

  /// No description provided for @lyric_unsupportedFormat.
  ///
  /// In ja, this message translates to:
  /// **'対応形式は .lrc / .vtt です'**
  String get lyric_unsupportedFormat;

  /// No description provided for @lyric_fileList.
  ///
  /// In ja, this message translates to:
  /// **'同じフォルダの字幕ファイル'**
  String get lyric_fileList;

  /// No description provided for @lyric_noCandidates.
  ///
  /// In ja, this message translates to:
  /// **'同じフォルダに字幕ファイルがありません'**
  String get lyric_noCandidates;

  /// No description provided for @lyric_loadFailed.
  ///
  /// In ja, this message translates to:
  /// **'字幕の読み込みに失敗しました: {error}'**
  String lyric_loadFailed(Object error);

  /// No description provided for @backupTitle.
  ///
  /// In ja, this message translates to:
  /// **'バックアップ'**
  String get backupTitle;

  /// No description provided for @backupDescription.
  ///
  /// In ja, this message translates to:
  /// **'設定・履歴・評価をJSONで保存・復元します'**
  String get backupDescription;

  /// No description provided for @backupExport.
  ///
  /// In ja, this message translates to:
  /// **'エクスポート（ファイル保存）'**
  String get backupExport;

  /// No description provided for @backupExportDone.
  ///
  /// In ja, this message translates to:
  /// **'バックアップを保存しました'**
  String get backupExportDone;

  /// No description provided for @backupExportFailed.
  ///
  /// In ja, this message translates to:
  /// **'エクスポートに失敗しました: {error}'**
  String backupExportFailed(Object error);

  /// No description provided for @backupImportFile.
  ///
  /// In ja, this message translates to:
  /// **'インポート（ファイルから）'**
  String get backupImportFile;

  /// No description provided for @backupImportClipboard.
  ///
  /// In ja, this message translates to:
  /// **'インポート（クリップボードから）'**
  String get backupImportClipboard;

  /// No description provided for @backupImportDone.
  ///
  /// In ja, this message translates to:
  /// **'バックアップを復元しました'**
  String get backupImportDone;

  /// No description provided for @backupImportFailed.
  ///
  /// In ja, this message translates to:
  /// **'インポートに失敗しました: {error}'**
  String backupImportFailed(Object error);

  /// No description provided for @backupFileNotFound.
  ///
  /// In ja, this message translates to:
  /// **'バックアップファイルが見つかりません'**
  String get backupFileNotFound;

  /// No description provided for @backupClipboardTitle.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードからインポート'**
  String get backupClipboardTitle;

  /// No description provided for @backupClipboardHint.
  ///
  /// In ja, this message translates to:
  /// **'バックアップJSONを貼り付け'**
  String get backupClipboardHint;

  /// No description provided for @widget_resumeTitle.
  ///
  /// In ja, this message translates to:
  /// **'続きから再生'**
  String get widget_resumeTitle;

  /// No description provided for @widget_resumeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'前回の続きから再生'**
  String get widget_resumeSubtitle;

  /// No description provided for @widget_resumeEmpty.
  ///
  /// In ja, this message translates to:
  /// **'続きから再生できる作品がありません'**
  String get widget_resumeEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
