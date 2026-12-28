import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/spotify_service.dart';
import '../models/music_item.dart';

import '../services/music_url_service.dart';

final searchProvider = AsyncNotifierProvider<SearchNotifier, List<MusicItem>>(() {
  return SearchNotifier();
});

class SearchNotifier extends AsyncNotifier<List<MusicItem>> {
  @override
  FutureOr<List<MusicItem>> build() {
    return [];
  }

  Future<void> search(String query, {String type = 'artist,album'}) async {
    if (query.isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    try {
      // 1. Spotify または Apple Music の共有URL判定
      if (query.contains('http') || query.startsWith('spotify:')) {
        final musicUrlService = ref.read(musicUrlServiceProvider);
        final directItem = await musicUrlService.parseAndFetch(query);
        if (directItem != null) {
          state = AsyncValue.data([directItem]);
          return;
        }
      }

      // 2. 通常のキーワード検索
      final spotifyService = ref.read(spotifyServiceProvider);
      final results = await spotifyService.search(query, type);
      
      List<MusicItem> items = [];
      if (results.containsKey('artists') && results['artists'] != null) {
        items.addAll((results['artists']['items'] as List).map((i) => MusicItem.fromJson(i)));
      }
      if (results.containsKey('albums') && results['albums'] != null) {
        items.addAll((results['albums']['items'] as List).map((i) => MusicItem.fromJson(i)));
      }
      if (results.containsKey('tracks') && results['tracks'] != null) {
        items.addAll((results['tracks']['items'] as List).map((i) => MusicItem.fromJson(i)));
      }
      
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
