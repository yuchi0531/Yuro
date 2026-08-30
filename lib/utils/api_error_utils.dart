import 'package:dio/dio.dart';

/// Dio例外をユーザー向けの日本語メッセージに変換する
String userFriendlyApiError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'ネットワークエラーが発生しました。接続を確認してください';
      case DioExceptionType.cancel:
        return 'リクエストがキャンセルされました';
      case DioExceptionType.badResponse:
        if (error.response?.statusCode == 401) {
          return 'ログインが必要です。画面左上のメニューからログインしてください';
        }
        return 'サーバーエラーが発生しました（${error.response?.statusCode}）';
      case DioExceptionType.badCertificate:
        return '証明書エラーが発生しました';
      case DioExceptionType.unknown:
        return '通信エラーが発生しました';
    }
  }
  return 'エラーが発生しました: $error';
}
