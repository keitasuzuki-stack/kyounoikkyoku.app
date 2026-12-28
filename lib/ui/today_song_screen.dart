import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/post_provider.dart';
import '../models/music_item.dart';
import '../models/post_model.dart';
import 'profile_screen.dart';
import 'detail_screen.dart';
import 'music_picker_screen.dart';
import 'widgets/comment_bottom_sheet.dart';
import '../providers/auth_provider.dart';

class TodaySongScreen extends ConsumerWidget {
  const TodaySongScreen({super.key});

  String formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}年前';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}ヶ月前';
    if (diff.inDays > 0) return '${diff.inDays}日前';
    if (diff.inHours > 0) return '${diff.inHours}時間前';
    if (diff.inMinutes > 0) return '${diff.inMinutes}分前';
    return 'たった今';
  }

  static void showPostDialog(BuildContext context, WidgetRef ref, MusicItem item) {
    final container = ProviderScope.containerOf(context, listen: false);
    String comment = '';
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text('今日の一曲として投稿'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (item.imageUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(item.imageUrl, width: 40, height: 40, fit: BoxFit.cover),
                        )
                      else
                        const Icon(Icons.music_note, color: Colors.deepPurple),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item.name} / ${item.artistName}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'おすすめの理由やコメントを入力...',
                      filled: true,
                      fillColor: Colors.black,
                    ),
                    maxLines: 4,
                    onChanged: (val) => comment = val,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          setState(() => isSubmitting = true);
                          try {
                            await container.read(postServiceProvider).createPost(item, comment);
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('タイムラインに投稿しました！')),
                              );
                            }
                          } catch (e) {
                            if (dialogContext.mounted) {
                              setState(() => isSubmitting = false);
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text('投稿に失敗しました: $e'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('投稿する', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsState = ref.watch(todaySongProvider);
    final currentUser = ref.watch(authStateChangesProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('今日の一曲', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: postsState.when(
        data: (posts) {
          if (posts.isEmpty) {
            return const Center(child: Text('まだ投稿がありません', style: TextStyle(color: Colors.grey)));
          }
          return PageView.builder(
            controller: PageController(viewportFraction: 1.0),
            itemCount: posts.length,
            physics: posts.length <= 1
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
            itemBuilder: (context, index) {
              final post = posts[index];
              return TodaySongCard(
                post: post,
                currentUserUid: currentUser?.uid,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('エラー: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final selected = await Navigator.push<MusicItem>(
            context,
            MaterialPageRoute(builder: (context) => const MusicPickerScreen(
              allowedType: 'track',
              customTitle: '今日の一曲を検索',
            )),
          );
          if (selected != null && context.mounted) {
            showPostDialog(context, ref, selected);
          }
        },
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.music_note, color: Colors.white),
        label: const Text('曲を選ぶ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class TodaySongCard extends ConsumerWidget {
  final PostModel post;
  final String? currentUserUid;

  const TodaySongCard({super.key, required this.post, this.currentUserUid});

  String formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}年前';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}ヶ月前';
    if (diff.inDays > 0) return '${diff.inDays}日前';
    if (diff.inHours > 0) return '${diff.inHours}時間前';
    if (diff.inMinutes > 0) return '${diff.inMinutes}分前';
    return 'たった今';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      child: Card(
        margin: const EdgeInsets.all(0),
        color: Colors.grey[900],
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ユーザー情報ヘッダー
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfileScreen(userId: post.userId)),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        post.userName.isNotEmpty ? post.userName.substring(0, 1).toUpperCase() : '?',
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        post.userName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatTimeAgo(post.createdAt),
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    // コメントボタン
                    IconButton(
                      icon: Badge(
                        isLabelVisible: post.commentCount > 0,
                        label: Text('${post.commentCount}'),
                        backgroundColor: Colors.deepPurpleAccent,
                        child: const Icon(Icons.chat_bubble_outline, color: Colors.white70, size: 22),
                      ),
                      tooltip: 'コメントを見る',
                      onPressed: () => CommentBottomSheet.show(context, post),
                    ),
                    if (currentUserUid == post.userId)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                        tooltip: '投稿を削除',
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: Colors.grey[900],
                              title: const Text('投稿の削除'),
                              content: const Text('この投稿を削除してもよろしいですか？\n紐づくコメントも削除されます。'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル', style: TextStyle(color: Colors.grey))),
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
                              await ref.read(postServiceProvider).deletePost(post.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('投稿を削除しました')),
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
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // 曲情報（タップで詳細へ）を大きく表示
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: () {
                    final item = MusicItem(
                      id: post.musicItemId,
                      name: post.musicItemName,
                      type: post.musicItemType,
                      imageUrl: post.musicItemImageUrl,
                      artistName: post.musicItemArtist,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DetailScreen(item: item)),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (post.musicItemImageUrl.isNotEmpty)
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(post.musicItemImageUrl, fit: BoxFit.cover),
                            ),
                          )
                        else
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[800],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.music_note, color: Colors.grey, size: 100),
                            ),
                          ),
                        const SizedBox(height: 24),
                        Text(
                          post.musicItemName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          post.musicItemArtist,
                          style: const TextStyle(color: Colors.grey, fontSize: 18),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              // コメント
              if (post.comment.isNotEmpty)
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          post.comment, 
                          style: const TextStyle(fontSize: 18, height: 1.6, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => CommentBottomSheet.show(context, post),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.chat_bubble_outline, size: 16, color: Colors.deepPurpleAccent),
                                const SizedBox(width: 8),
                                Text(
                                  post.commentCount > 0 ? 'コメント ${post.commentCount}件を表示' : 'コメントを書く...',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                                const Spacer(),
                                const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                )
              else
                InkWell(
                  onTap: () => CommentBottomSheet.show(context, post),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 16, color: Colors.deepPurpleAccent),
                        const SizedBox(width: 8),
                        Text(
                          post.commentCount > 0 ? 'コメント ${post.commentCount}件を表示' : 'コメントを書く...',
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
