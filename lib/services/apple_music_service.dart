import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/music_item.dart';

final appleMusicServiceProvider = Provider((ref) => AppleMusicService());

class AppleMusicService {
  /// Apple Music（iTunes API）からトラック情報を取得
  Future<MusicItem?> getTrack(String trackId) async {
    try {
      final url = Uri.parse('https://itunes.apple.com/lookup?id=$trackId&country=JP');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['resultCount'] != null && data['resultCount'] > 0) {
          final item = data['results'][0];
          String artworkUrl = item['artworkUrl100'] ?? '';
          if (artworkUrl.isNotEmpty) {
            artworkUrl = artworkUrl.replaceAll('100x100bb', '600x600bb');
          }

          return MusicItem(
            id: trackId,
            name: item['trackName'] ?? item['collectionName'] ?? 'Unknown',
            type: 'track',
            imageUrl: artworkUrl,
            artistName: item['artistName'] ?? '',
          );
        }
      }
    } catch (e) {
      // エラーログ
    }
    return null;
  }

  /// Apple Music（iTunes API）からアルバム情報を取得
  Future<MusicItem?> getAlbum(String albumId) async {
    try {
      final url = Uri.parse('https://itunes.apple.com/lookup?id=$albumId&country=JP&entity=album');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['resultCount'] != null && data['resultCount'] > 0) {
          final item = data['results'][0];
          String artworkUrl = item['artworkUrl100'] ?? '';
          if (artworkUrl.isNotEmpty) {
            artworkUrl = artworkUrl.replaceAll('100x100bb', '600x600bb');
          }

          return MusicItem(
            id: albumId,
            name: item['collectionName'] ?? 'Unknown',
            type: 'album',
            imageUrl: artworkUrl,
            artistName: item['artistName'] ?? '',
          );
        }
      }
    } catch (e) {
      // エラーログ
    }
    return null;
  }
}
