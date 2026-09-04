// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'asmr.one';

  @override
  String get home => 'Home';

  @override
  String get recommend => 'Recommended';

  @override
  String get popularWorksTitle => 'Popular';

  @override
  String get popularNav => 'Popular';

  @override
  String get favorites => 'Favorites';

  @override
  String get history => 'History';

  @override
  String get settings => 'Settings';

  @override
  String get login => 'Log in';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get add => 'Add';

  @override
  String get clear => 'Clear';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get rename => 'Rename';

  @override
  String get name => 'Name';

  @override
  String get search => 'Search';

  @override
  String get notPlaying => 'Nothing playing';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String sleepTimerRemaining(Object remaining) {
    return 'Sleep timer: $remaining left';
  }

  @override
  String get sleepOff => 'Off';

  @override
  String sleepMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get sleepUntilTrackEnd => 'Until end of track';

  @override
  String get wakeLockOn => 'Turn on keep-screen-on';

  @override
  String get wakeLockOff => 'Turn off keep-screen-on';

  @override
  String get screenAlwaysOn => 'Keep screen on';

  @override
  String get searchHint => 'Search...';

  @override
  String get searchHistory => 'Search history';

  @override
  String get searchKeywordHint => 'Enter a keyword to search';

  @override
  String get noResults => 'No results found';

  @override
  String get subtitle => 'Subtitles';

  @override
  String get subtitleOnly => 'With subtitles';

  @override
  String get sort => 'Sort';

  @override
  String get sortNewest => 'Most recent';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortReleaseDesc => 'Release date (newest)';

  @override
  String get sortReleaseAsc => 'Release date (oldest)';

  @override
  String get sortSalesDesc => 'Sales (high to low)';

  @override
  String get sortSalesAsc => 'Sales (low to high)';

  @override
  String get sortPriceDesc => 'Price (high to low)';

  @override
  String get sortPriceAsc => 'Price (low to high)';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortRatingDesc => 'Rating (high to low)';

  @override
  String get sortReviewCountDesc => 'Reviews (high to low)';

  @override
  String get sortIdDesc => 'RJ number (desc)';

  @override
  String get sortIdAsc => 'RJ number (asc)';

  @override
  String get sortRandom => 'Random';

  @override
  String get sortAsc => 'Ascending';

  @override
  String get sortDesc => 'Descending';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get themeLight => 'Light mode';

  @override
  String get themeDark => 'Dark mode';

  @override
  String get dynamicColor => 'Dynamic color';

  @override
  String get matchWallpaper => 'Match wallpaper';

  @override
  String get themeColor => 'Theme color';

  @override
  String themeColorSemantics(Object label) {
    return 'Theme color: $label';
  }

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorRed => 'Red';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorBlack => 'Black';

  @override
  String get cacheManager => 'Cache manager';

  @override
  String get ngFilter => 'NG filter';

  @override
  String get ngFilterDescription =>
      'Hides works containing keywords from the lists';

  @override
  String get enterKeyword => 'Enter keyword';

  @override
  String get noBlocklistKeywords => 'No keywords registered';

  @override
  String playFailed(Object error) {
    return 'Failed to play: $error';
  }

  @override
  String saving(Object done, Object total) {
    return 'Saving... $done/$total';
  }

  @override
  String get saveComplete => 'Save complete';

  @override
  String saveFailed(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String get downloadAll => 'Save all files';

  @override
  String get similarWorks => 'Similar works';

  @override
  String get noSimilarWorks => 'No similar works';

  @override
  String get checking => 'Checking';

  @override
  String get mark => 'Mark';

  @override
  String get markStatus => 'Mark status';

  @override
  String marked(Object status) {
    return 'Marked as $status';
  }

  @override
  String markFailed(Object error) {
    return 'Failed to mark: $error';
  }

  @override
  String operationFailed(Object error) {
    return 'Operation failed: $error';
  }

  @override
  String get markWantToListen => 'Want to listen';

  @override
  String get markListening => 'Listening';

  @override
  String get markListened => 'Listened';

  @override
  String get markRelistening => 'Relistening';

  @override
  String get markOnHold => 'On hold';

  @override
  String get audioCache => 'Audio cache';

  @override
  String get subtitleCache => 'Subtitle cache';

  @override
  String get totalCacheSize => 'Total cache size';

  @override
  String get aboutCache => 'About cache';

  @override
  String get cacheDescription =>
      'The cache stores recently played audio and subtitle files to speed up loading when played again. Expired or over-limit cache is deleted automatically.';

  @override
  String todayAt(Object time) {
    return 'Today $time';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get playbackHistory => 'Playback history';

  @override
  String get noHistory => 'No history';

  @override
  String positionLabel(Object minutes, Object seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get newPlaylist => 'New playlist';

  @override
  String playlistCreated(Object name) {
    return 'Created \"$name\"';
  }

  @override
  String playlistRenamed(Object from, Object to) {
    return 'Renamed \"$from\" to \"$to\"';
  }

  @override
  String deletePlaylistConfirm(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String playlistDeleted(Object name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get operationFailedGeneric => 'Operation failed';

  @override
  String worksCount(Object count) {
    return '$count works';
  }

  @override
  String get noWorks => 'No works';

  @override
  String get addToFavoriteFolders => 'Add to favorite folders';

  @override
  String get noFavoriteFolders => 'No favorite folders';

  @override
  String get added => 'Added';

  @override
  String get removed => 'Removed';

  @override
  String addRemoveResult(Object name, Object result) {
    return '$result: $name';
  }

  @override
  String get markedWorks => 'Marked works';

  @override
  String get likedWorks => 'Liked works';

  @override
  String get fileList => 'File list';

  @override
  String get noContent => 'No content';

  @override
  String get unknownWork => 'Unknown work';

  @override
  String get unknownVa => 'Unknown voice actor';

  @override
  String get noLyrics => 'No lyrics';

  @override
  String get lyricOverlayOn => 'Turn on floating lyrics';

  @override
  String get lyricOverlayPermission =>
      'Floating window permission is required to display lyrics. Allow it?';

  @override
  String get abRepeat => 'AB repeat';

  @override
  String get setPointA => 'Set point A';

  @override
  String get setPointB => 'Set point B';

  @override
  String get clearRepeat => 'Cancel repeat';

  @override
  String salesLabel(Object count) {
    return 'Sales $count';
  }

  @override
  String get orderCreateDate => 'Recorded date';

  @override
  String get orderRelease => 'Release date';

  @override
  String get orderSales => 'Sales';

  @override
  String get orderPrice => 'Price';

  @override
  String get orderReviewCount => 'Reviews';

  @override
  String get orderId => 'RJ number';

  @override
  String get orderMyRating => 'My rating';

  @override
  String get orderAllAge => 'All ages';

  @override
  String get rating => 'Rating';

  @override
  String get sortRatingAsc => 'Rating (low to high)';

  @override
  String get sortReviewCountAsc => 'Reviews (low to high)';

  @override
  String searchResultCount(Object shown, Object total) {
    return 'Showing $shown of $total';
  }

  @override
  String get locale_language => 'Language';

  @override
  String get locale_system => 'Follow system';

  @override
  String get locale_japanese => '日本語';

  @override
  String get locale_english => 'English';

  @override
  String get mode_single => 'Repeat one';

  @override
  String get mode_loop => 'Repeat all';

  @override
  String get mode_sequence => 'Play in order';

  @override
  String get plbulk_edit => 'Edit';

  @override
  String get plbulk_done => 'Done';

  @override
  String get plbulk_selectAll => 'Select all';

  @override
  String plbulk_selectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get plbulk_deleteTitle => 'Remove from playlist';

  @override
  String plbulk_deleteConfirm(Object count) {
    return 'Remove $count selected work(s) from the playlist?';
  }

  @override
  String plbulk_deleteSuccess(Object count) {
    return 'Removed $count work(s)';
  }

  @override
  String get plbulk_deleteFailed => 'Failed to remove';

  @override
  String plbulk_deleteWithCount(Object count) {
    return 'Delete ($count)';
  }

  @override
  String get rating_title => 'Rate this work';

  @override
  String get rating_clear => 'Clear rating';

  @override
  String get dl_noAudio => 'No downloadable audio files found';

  @override
  String dl_partial(Object failed, Object success) {
    return 'Saved $success, failed $failed';
  }

  @override
  String dl_allFailed(Object failed) {
    return 'Failed to save $failed file(s)';
  }

  @override
  String get dl_retry => 'Retry failed';

  @override
  String get sortx_recommendOrder => 'Recommended order';

  @override
  String get sortx_popularOrder => 'Most popular';

  @override
  String get hist_clearAll => 'Clear all history';

  @override
  String get hist_noAudio => 'No playable audio files found';

  @override
  String mark_saveTarget(Object name) {
    return 'Save to: $name';
  }

  @override
  String get offline_available => 'Available offline';

  @override
  String get stats_title => 'Playback stats';

  @override
  String get stats_totalPlays => 'History entries';

  @override
  String get stats_uniqueWorks => 'Unique works';

  @override
  String get stats_activeDays => 'Active days';

  @override
  String get stats_favoriteHour => 'Favorite hour';

  @override
  String get stats_recentWeek => 'Last 7 days';

  @override
  String get stats_recentPlays => 'Recent plays';

  @override
  String get stats_noData => 'No playback history yet';

  @override
  String stats_hourValue(Object hour) {
    return '$hour:00';
  }

  @override
  String get stats_noFavoriteHour => 'No data';

  @override
  String get lyric_specifyManually => 'Specify manually';

  @override
  String get lyric_manualTitle => 'Specify subtitles manually';

  @override
  String get lyric_urlHint => 'Enter subtitle URL (.lrc / .vtt)';

  @override
  String get lyric_load => 'Load';

  @override
  String get lyric_emptyUrl => 'Please enter a URL';

  @override
  String get lyric_invalidUrl => 'Enter a valid http(s) URL';

  @override
  String get lyric_unsupportedFormat => 'Supported formats: .lrc / .vtt';

  @override
  String get lyric_fileList => 'Subtitle files in the same folder';

  @override
  String get lyric_noCandidates => 'No subtitle files in the same folder';

  @override
  String lyric_loadFailed(Object error) {
    return 'Failed to load subtitles: $error';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupDescription =>
      'Save and restore settings, history, and ratings as JSON';

  @override
  String get backupExport => 'Export (save file)';

  @override
  String get backupExportDone => 'Backup saved';

  @override
  String backupExportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get backupImportFile => 'Import (from file)';

  @override
  String get backupImportClipboard => 'Import (from clipboard)';

  @override
  String get backupImportDone => 'Backup restored';

  @override
  String backupImportFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get backupFileNotFound => 'Backup file not found';

  @override
  String get backupClipboardTitle => 'Import from clipboard';

  @override
  String get backupClipboardHint => 'Paste backup JSON';

  @override
  String get widget_resumeTitle => 'Resume playback';

  @override
  String get widget_resumeSubtitle => 'Continue from where you left off';

  @override
  String get widget_resumeEmpty => 'Nothing to resume yet';
}
