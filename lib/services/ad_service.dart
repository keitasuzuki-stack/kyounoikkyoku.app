import 'dart:async';
import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  // 本番運用時はこちらにご自身のAdMob広告ユニットIDを入力してください
  static const String _prodAndroidBannerId = '';
  static const String _prodIosBannerId = '';

  static final Completer<void> _initCompleter = Completer<void>();
  static bool _isInitializing = false;

  /// AdMobの初期化完了を待機するためのFuture
  static Future<void> get initialized => _initCompleter.future;

  /// プラットフォームに応じたバナー広告ユニットIDを取得（テスト時はGoogle公式テストIDを使用）
  static String get bannerAdUnitId {
    if (kIsWeb) return '';

    // 本番IDが指定されている場合はリリースビルド時に使用
    if (kReleaseMode) {
      if (Platform.isAndroid && _prodAndroidBannerId.isNotEmpty) {
        return _prodAndroidBannerId;
      }
      if (Platform.isIOS && _prodIosBannerId.isNotEmpty) {
        return _prodIosBannerId;
      }
    }

    // Google公式 テスト用バナー広告ユニットID
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    return '';
  }

  /// iOSのATT（トラッキング許可）をリクエストしてからAdMobを初期化する
  /// ※画面描画後（addPostFrameCallback）から呼び出すこと
  static Future<void> requestTrackingAndInitialize() async {
    if (_isInitializing || _initCompleter.isCompleted) return;
    _isInitializing = true;

    if (kIsWeb) {
      _initCompleter.complete();
      return;
    }

    try {
      // iOSではAdMob初期化前にATTトラッキング許可ダイアログを表示（Apple審査必須要件）
      if (Platform.isIOS) {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          // iOS 15+で画面表示直後にダイアログが無視されるのを防ぐため少し待機
          await Future.delayed(const Duration(milliseconds: 300));
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      }
    } catch (e) {
      debugPrint('ATTリクエストエラー: $e');
    }

    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('AdMob初期化エラー: $e');
    } finally {
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }
    }
  }

  /// 後方互換用の初期化メソッド
  static Future<void> initialize() => requestTrackingAndInitialize();
}
