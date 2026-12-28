import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/follow_provider.dart';
import '../providers/post_provider.dart';
import '../models/music_item.dart';
import '../models/post_model.dart';
import 'detail_screen.dart';
import 'blog_detail_screen.dart';
import 'friends_screen.dart';
import 'privacy_policy_screen.dart';
import 'widgets/comment_bottom_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  final String? userId; // nullの場合は自分自身のプロフィールを表示

  const ProfileScreen({super.key, this.userId});

  Future<void> _showDeleteAccountDialog(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
            SizedBox(width: 8),
            Text('アカウントの削除'),
          ],
        ),
        content: const Text(
          'アカウントを完全に削除しますか？\n\nこれまでに投稿した曲やブログ、コメント、フォロー、プロフィール情報など、すべてのデータが完全に消去され、元に戻すことはできません。',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('削除する', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Colors.redAccent),
      ),
    );

    try {
      await ref.read(authProvider).deleteAccount();
      if (context.mounted) {
        Navigator.pop(context); // ローディングを閉じる
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('アカウントを完全に削除しました')),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // ローディングを閉じる
      }
      if (e.code == 'requires-recent-login' && context.mounted) {
        _showReauthPasswordDialog(context, ref);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: ${e.message}'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // ローディングを閉じる
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Future<void> _showReauthPasswordDialog(BuildContext context, WidgetRef ref) async {
    String password = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('セキュリティ確認'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '安全にアカウントを削除するため、現在のパスワードを入力してください。',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'パスワード',
                filled: true,
                fillColor: Colors.black,
              ),
              onChanged: (val) => password = val,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('確認して削除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && password.isNotEmpty && context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
      );

      try {
        await ref.read(authProvider).deleteAccount(password: password);
        if (context.mounted) {
          Navigator.pop(context); // ローディング閉じる
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('アカウントを完全に削除しました')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context); // ローディング閉じる
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除失敗: $e'), backgroundColor: Colors.redAccent),
          );
        }
      }
    }
  }

  Future<void> _confirmDeletePost(BuildContext context, WidgetRef ref, String postId, String postType) async {
    final title = postType == 'blog' ? 'ブログの削除' : '投稿の削除';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(title),
        content: const Text('この投稿を削除してもよろしいですか？\n紐づくコメントも削除されます。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('削除する', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await ref.read(postServiceProvider).deletePost(postId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$titleを完了しました')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除失敗: $e'), backgroundColor: Colors.redAccent),
          );
        }
      }
    }
  }

  void _showSongOfTheDayDetail(BuildContext context, WidgetRef ref, PostModel post, bool isAuthor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text('今日の一曲', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const Spacer(),
                  if (isAuthor)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      tooltip: '投稿を削除',
                      onPressed: () async {
                        Navigator.pop(context);
                        await _confirmDeletePost(context, ref, post.id, post.type);
                      },
                    ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // 曲情報
              InkWell(
                onTap: () {
                  final item = MusicItem(
                    id: post.musicItemId,
                    name: post.musicItemName,
                    type: post.musicItemType,
                    imageUrl: post.musicItemImageUrl,
                    artistName: post.musicItemArtist,
                  );
                  Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(item: item)));
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      if (post.musicItemImageUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(post.musicItemImageUrl, width: 60, height: 60, fit: BoxFit.cover),
                        )
                      else
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.music_note, color: Colors.grey),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(post.musicItemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(post.musicItemArtist, style: const TextStyle(color: Colors.grey, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              if (post.comment.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('投稿時のコメント', style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(post.comment, style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  CommentBottomSheet.show(context, post);
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(post.commentCount > 0 ? 'コメント (${post.commentCount}) を見る' : 'コメントを書く'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, String currentUserId, String currentName, String currentBio) {
    String newName = currentName;
    String newBio = currentBio;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('プロフィールを編集'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: '名前', filled: true, fillColor: Colors.black),
                controller: TextEditingController(text: currentName),
                onChanged: (val) => newName = val,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: '自己紹介', filled: true, fillColor: Colors.black),
                maxLines: 3,
                controller: TextEditingController(text: currentBio),
                onChanged: (val) => newBio = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(userProfileUpdateProvider).updateProfile(
                  userId: currentUserId,
                  name: newName,
                  bio: newBio,
                );
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authStateChangesProvider).value;
    final isCurrentUser = userId == null || (currentUser != null && userId == currentUser.uid);
    final targetUserId = userId ?? currentUser?.uid ?? '';

    final profileState = isCurrentUser 
        ? ref.watch(currentUserProfileProvider) 
        : ref.watch(userProfileProvider(targetUserId));
        
    final followingState = isCurrentUser ? const AsyncValue.data(false) : ref.watch(isFollowingProvider(targetUserId));
    final userPostsState = ref.watch(userPostsProvider(targetUserId));

    return Scaffold(
      appBar: AppBar(
        title: Text(isCurrentUser ? 'マイページ' : 'プロフィール'),
        actions: [
          if (isCurrentUser)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => ref.read(authProvider).signOut(),
            )
        ],
      ),
      body: profileState.when(
        data: (profile) {
          if (profile == null) return const Center(child: Text('プロフィールが見つかりません'));

          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.deepPurple.shade700,
                child: Text(
                  profile.name.isNotEmpty ? profile.name.substring(0, 1).toUpperCase() : '?',
                  style: const TextStyle(fontSize: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (profile.bio.isNotEmpty)
                Text(
                  profile.bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn('フォロー中', profile.followingCount),
                  _buildStatColumn('フォロワー', profile.followerCount),
                ],
              ),
              const SizedBox(height: 24),
              
              if (isCurrentUser)
                ElevatedButton(
                  onPressed: () => _showEditProfileDialog(context, ref, profile.id, profile.name, profile.bio),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('プロフィールを編集'),
                )
              else
                followingState.when(
                  data: (isFollowing) => ElevatedButton(
                    onPressed: () => ref.read(followServiceProvider).toggleFollow(targetUserId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFollowing ? Colors.grey[800] : Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(isFollowing ? 'フォロー解除' : 'フォローする'),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('エラー: $e'),
                ),
              if (isCurrentUser) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FriendsScreen()),
                  ),
                  icon: const Icon(Icons.person_add),
                  label: const Text('フレンドを追加・管理'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.deepPurpleAccent,
                    side: const BorderSide(color: Colors.deepPurple),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => openPrivacyPolicy(context),
                  icon: const Icon(Icons.policy_outlined, size: 18, color: Colors.grey),
                  label: const Text('プライバシーポリシー', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () => _showDeleteAccountDialog(context, ref),
                  icon: const Icon(Icons.person_remove_outlined, size: 18, color: Colors.redAccent),
                  label: const Text('アカウントを削除（退会）', style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                ),
              ],
              const SizedBox(height: 32),
              const Divider(color: Colors.grey),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('過去の投稿', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              userPostsState.when(
                data: (posts) {
                  if (posts.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0), 
                        child: Text('まだ投稿がありません', style: TextStyle(color: Colors.grey))
                      )
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      final post = posts[index];
                      final isPostAuthor = currentUser?.uid == post.userId;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                        leading: post.musicItemImageUrl.isNotEmpty 
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(post.musicItemImageUrl, width: 48, height: 48, fit: BoxFit.cover),
                            )
                          : Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(4)),
                              child: const Icon(Icons.music_note, color: Colors.grey),
                            ),
                        title: Text(
                          post.type == 'blog' ? post.title : post.musicItemName, 
                          maxLines: 1, 
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Row(
                          children: [
                            Text(
                              post.type == 'blog' ? 'ブログ' : '今日の一曲', 
                              style: const TextStyle(color: Colors.deepPurpleAccent, fontSize: 12),
                            ),
                            if (post.commentCount > 0) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.chat_bubble_outline, size: 12, color: Colors.grey),
                              const SizedBox(width: 3),
                              Text('${post.commentCount}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                            ],
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chat_bubble_outline, size: 20, color: Colors.grey),
                              tooltip: 'コメントを見る',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => CommentBottomSheet.show(context, post),
                            ),
                            if (isPostAuthor) ...[
                              const SizedBox(width: 8),
                              PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onSelected: (val) {
                                  if (val == 'delete') {
                                    _confirmDeletePost(context, ref, post.id, post.type);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                        SizedBox(width: 8),
                                        Text('削除', style: TextStyle(color: Colors.redAccent)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        onTap: () {
                          if (post.type == 'blog') {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => BlogDetailScreen(post: post)));
                          } else {
                            _showSongOfTheDayDetail(context, ref, post, isPostAuthor);
                          }
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())),
                error: (e, st) => Center(child: Text('エラー: $e')),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('エラー: $e')),
      ),
    );
  }

  Widget _buildStatColumn(String label, int count) {
    return Column(
      children: [
        Text(count.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
