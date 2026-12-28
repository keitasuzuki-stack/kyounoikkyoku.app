import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/music_item.dart';

final spotifyServiceProvider = Provider((ref) => SpotifyService());

class SpotifyService {
  final String _clientId = dotenv.env['SPOTIFY_CLIENT_ID'] ?? '';
  final String _clientSecret = dotenv.env['SPOTIFY_CLIENT_SECRET'] ?? '';
  String? _accessToken;
  DateTime? _tokenExpiry;

  Future<void> _authenticate() async {
    if (_accessToken != null && _tokenExpiry != null && DateTime.now().isBefore(_tokenExpiry!)) {
      return; // Token is still valid
    }

    final String credentials = base64Encode(utf8.encode('$_clientId:$_clientSecret'));
    final response = await http.post(
      Uri.parse('https://accounts.spotify.com/api/token'),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'grant_type': 'client_credentials',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _accessToken = data['access_token'];
      final expiresIn = data['expires_in'] as int;
      _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));
    } else {
      throw Exception('Failed to authenticate with Spotify: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> search(String query, String type) async {
    await _authenticate();
    
    final Map<String, dynamic> queryParams = {
      'q': query,
      'type': type,
    };
    
    // 曲(track)の検索時のみmarketを指定
    if (type == 'track') {
      queryParams['market'] = 'JP';
    }

    final uri = Uri.https('api.spotify.com', '/v1/search', queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $_accessToken',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to search Spotify: ${response.body}');
    }
  }

  /// トラックIDから曲情報を取得
  Future<MusicItem?> getTrack(String trackId) async {
    try {
      await _authenticate();
      final uri = Uri.https('api.spotify.com', '/v1/tracks/$trackId', {'market': 'JP'});
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return MusicItem.fromJson(data);
      }
    } catch (e) {
      // エラーログ
    }
    return null;
  }

  /// アルバムIDからアルバム情報を取得
  Future<MusicItem?> getAlbum(String albumId) async {
    try {
      await _authenticate();
      final uri = Uri.https('api.spotify.com', '/v1/albums/$albumId', {'market': 'JP'});
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return MusicItem.fromJson(data);
      }
    } catch (e) {
      // エラーログ
    }
    return null;
  }
}
