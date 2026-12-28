import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tag_provider.dart';
import '../models/music_item.dart';
import 'widgets/music_item_tile.dart';
import '../providers/post_provider.dart';
import 'blog_detail_screen.dart';

class BrowseResultsScreen extends ConsumerWidget {
  final BrowseQuery query;
  final String title;

  const BrowseResultsScreen({
    super.key,
    required this.query,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If it's a tag (isList == true), we can search both Music and Blogs.
    // If it's a decade (isList == false), we only search Music.
    final showTabs = query.isList;

    if (!showTabs) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: _buildMusicResults(ref),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          bottom: const TabBar(
            tabs: [
              Tab(text: '音楽'),
              Tab(text: 'ブログ'),
            ],
            indicatorColor: Colors.deepPurple,
          ),
        ),
        body: TabBarView(
          children: [
            _buildMusicResults(ref),
            _buildBlogResults(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildMusicResults(WidgetRef ref) {
    final resultsState = ref.watch(browseProvider(query));

    return resultsState.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Text('この条件に一致する項目はありませんでした', style: TextStyle(color: Colors.grey)),
          );
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final tagModel = items[index];
            final musicItem = MusicItem(
              id: tagModel.itemId,
              name: tagModel.name,
              type: tagModel.type,
              imageUrl: '', 
              artistName: '',
            );
            return MusicItemTile(item: musicItem);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('エラーが発生しました: $err')),
    );
  }

  Widget _buildBlogResults(WidgetRef ref) {
    final resultsState = ref.watch(blogsByTagProvider(query.value));

    return resultsState.when(
      data: (posts) {
        if (posts.isEmpty) {
          return const Center(
            child: Text('このタグがついたブログはありません', style: TextStyle(color: Colors.grey)),
          );
        }
        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[900],
              child: ListTile(
                title: Text(post.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('by ${post.userName}'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => BlogDetailScreen(post: post)),
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('エラーが発生しました: $err')),
    );
  }
}
