import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile_model.dart';
import '../providers/follow_provider.dart';
import 'profile_screen.dart';

/// フレンド（= フォロー）の追加・管理画面
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    setState(() => _query = _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final friendIds = ref.watch(followingIdsProvider).value ?? <String>{};
    final friendsState = ref.watch(friendProfilesProvider);
    final searchState = _query.isEmpty ? null : ref.watch(userSearchProvider(_query));

    return Scaffold(
      appBar: AppBar(title: const Text('フレンド')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'ユーザー名で検索（前方一致）',
              filled: true,
              fillColor: Colors.grey[900],
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  setState(() => _query = '');
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _search,
              icon: const Icon(Icons.person_search),
              label: const Text('検索'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          if (searchState != null) ...[
            const SizedBox(height: 16),
            const Text('検索結果', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            searchState.when(
              data: (users) {
                if (users.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('該当するユーザーが見つかりません', style: TextStyle(color: Colors.grey)),
                    ),
                  );
                }
                return Column(
                  children: users
                      .map((u) => _UserTile(user: u, isFriend: friendIds.contains(u.id)))
                      .toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('エラー: $e'),
            ),
          ],
          const SizedBox(height: 24),
          const Divider(color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            'フレンド一覧（${friendIds.length}）',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          friendsState.when(
            data: (friends) {
              if (friends.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text('まだフレンドがいません', style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return Column(
                children: friends.map((u) => _UserTile(user: u, isFriend: true)).toList(),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('エラー: $e'),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  final UserProfile user;
  final bool isFriend;

  const _UserTile({required this.user, required this.isFriend});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.deepPurple.shade700,
        child: Text(
          user.name.isNotEmpty ? user.name.substring(0, 1).toUpperCase() : '?',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: user.bio.isNotEmpty
          ? Text(user.bio, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      trailing: ElevatedButton(
        onPressed: () => ref.read(followServiceProvider).toggleFollow(user.id),
        style: ElevatedButton.styleFrom(
          backgroundColor: isFriend ? Colors.grey[800] : Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        child: Text(isFriend ? '解除' : '追加'),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfileScreen(userId: user.id)),
      ),
    );
  }
}
