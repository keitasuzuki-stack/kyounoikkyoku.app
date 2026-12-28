import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/music_item.dart';
import 'spotify_service.dart';
import 'apple_music_service.dart';

final musicUrlServiceProvider = Provider((ref) {
  final spotify = ref.watch(spotifyServiceProvider);
  final appleMusic = ref.watch(appleMusicServiceProvider);
  return MusicUrlService(spotify: spotify, appleMusic: appleMusic);
});

class MusicUrlService {
  final SpotifyService spotify;
  final AppleMusicService appleMusic;

  MusicUrlService({required this.spotify, required this.appleMusic});

  /// 共有テキストやURLから MusicItem（曲またはアルバム）を解析・取得
  Future<MusicItem?> parseAndFetch(String text) async {
    final url = _extractUrl(text);
    if (url == null) return null;

    // 1. Spotify の判定
    if (url.contains('spotify.com') || url.startsWith('spotify:')) {
      return await _handleSpotifyUrl(url);
    }

    // 2. Apple Music の判定
    if (url.contains('music.apple.com')) {
      return await _handleAppleMusicUrl(url);
    }

    return null;
  }

  /// 文字列から最初の URL を抽出
  String? _extractUrl(String text) {
    final regExp = RegExp(r'https?://[^\s]+|spotify:[a-zA-Z0-9:]+');
    final match = regExp.firstMatch(text);
    return match?.group(0);
  }

  /// Spotify URL の解析とデータ取得
  Future<MusicItem?> _handleSpotifyUrl(String rawUrl) async {
    String url = rawUrl;

    // 短縮リンク（spotify.link）の場合はリダイレクト先を追跡
    if (url.contains('spotify.link')) {
      try {
        final client = http.Client();
        final request = http.Request('GET', Uri.parse(url))..followRedirects = false;
        final response = await client.send(request);
        final redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          url = redirectUrl;
        }
      } catch (_) {}
    }

    // トラック判定: .../track/xxxxxxxx または spotify:track:xxxxxxxx
    final trackMatch = RegExp(r'(?:spotify:track:|/track/)([a-zA-Z0-9]+)').firstMatch(url);
    if (trackMatch != null) {
      final trackId = trackMatch.group(1)!;
      return await spotify.getTrack(trackId);
    }

    // アルバム判定: .../album/xxxxxxxx または spotify:album:xxxxxxxx
    final albumMatch = RegExp(r'(?:spotify:album:|/album/)([a-zA-Z0-9]+)').firstMatch(url);
    if (albumMatch != null) {
      final albumId = albumMatch.group(1)!;
      return await spotify.getAlbum(albumId);
    }

    return null;
  }

  /// Apple Music URL の解析とデータ取得
  Future<MusicItem?> _handleAppleMusicUrl(String url) async {
    try {
      final uri = Uri.parse(url);

      // クエリパラメータ i= にトラックIDが含まれている場合（アルバム内の特定曲）
      // 例: https://music.apple.com/jp/album/pretender/1460338787?i=1460338792
      final trackId = uri.queryParameters['i'];
      if (trackId != null && trackId.isNotEmpty) {
        final trackItem = await appleMusic.getTrack(trackId);
        if (trackItem != null) return trackItem;
      }

      // パスから判定
      // 例: /song/.../{id} または /album/.../{id}
      final segments = uri.pathSegments;
      if (segments.contains('song')) {
        final songId = segments.last;
        if (RegExp(r'^\d+$').hasMatch(songId)) {
          final trackItem = await appleMusic.getTrack(songId);
          if (trackItem != null) return trackItem;
        }
      }

      if (segments.contains('album')) {
        final albumId = segments.last;
        if (RegExp(r'^\d+$').hasMatch(albumId)) {
          final albumItem = await appleMusic.getAlbum(albumId);
          if (albumItem != null) return albumItem;
        }
      }
    } catch (_) {}

    return null;
  }
}
