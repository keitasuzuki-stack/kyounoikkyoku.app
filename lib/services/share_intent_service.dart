import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../ui/widgets/shared_music_action_sheet.dart';
import '../ui/today_song_screen.dart';
import '../ui/blog_editor_screen.dart';
import 'music_url_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class ShareIntentService {
  final WidgetRef ref;
  StreamSubscription? _intentSub;
  bool _isProcessing = false;

  ShareIntentService(this.ref);

  void init() {
    // 1. アプリ起動中（バックグラウンドから復帰時など）の共有を監視
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen((value) {
      if (value.isNotEmpty) {
        _handleSharedMedia(value.first.path);
      }
    }, onError: (err) {
      debugPrint("getMediaStream error: $err");
    });

    // 2. アプリ終了状態から共有で新規起動された時
    ReceiveSharingIntent.instance.getInitialMedia().then((value) {
      if (value.isNotEmpty) {
        _handleSharedMedia(value.first.path);
      }
      ReceiveSharingIntent.instance.reset();
    }).catchError((err) {
      debugPrint("getInitialMedia error: $err");
    });
  }

  Future<void> _handleSharedMedia(String text) async {
    if (_isProcessing || text.trim().isEmpty) return;
    _isProcessing = true;

    try {
      // ナビゲーターの Context が準備できるまで待機（コールドスタート時対策）
      BuildContext? context = navigatorKey.currentContext;
      int retries = 0;
      while (context == null && retries < 20) {
        await Future.delayed(const Duration(milliseconds: 200));
        context = navigatorKey.currentContext;
        retries++;
      }

      if (context == null || !context.mounted) return;

      // ローディング通知
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 12),
              Text('共有された音楽の情報を取得中...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );

      final musicUrlService = ref.read(musicUrlServiceProvider);
      final item = await musicUrlService.parseAndFetch(text);

      final activeContext = navigatorKey.currentContext;
      if (activeContext == null || !activeContext.mounted) return;

      if (item != null) {
        // アクションシートを表示して、選択されたアクションを受け取る
        final action = await SharedMusicActionSheet.show(activeContext, item);

        // シートが閉じた後のアクティブな Context で次の画面・ダイアログを表示
        final targetContext = navigatorKey.currentContext;
        if (targetContext == null || !targetContext.mounted) return;

        if (action == 'today_song') {
          TodaySongScreen.showPostDialog(targetContext, ref, item);
        } else if (action == 'blog') {
          Navigator.push(
            targetContext,
            MaterialPageRoute(
              builder: (context) => BlogEditorScreen(initialCitedItem: item),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(activeContext).showSnackBar(
          const SnackBar(
            content: Text('Spotify または Apple Music の有効な曲・アルバムURLが見つかりませんでした'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      debugPrint('ShareIntentService error: $e');
    } finally {
      _isProcessing = false;
      ReceiveSharingIntent.instance.reset();
    }
  }

  void dispose() {
    _intentSub?.cancel();
  }
}
