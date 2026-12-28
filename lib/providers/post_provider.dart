import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import '../models/music_item.dart';
import 'auth_provider.dart';
import 'follow_provider.dart';

// タイムラインの投稿を取得するProvider（全件・新着順）
final timelineProvider = StreamProvider<List<PostModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('Posts')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => PostModel.fromJson(doc.data(), doc.id)).toList();
  });
});

// 投稿をフレンド優先に並び替える（フレンド → その他、それぞれ新着順を維持）
List<PostModel> _friendsFirst(List<PostModel> posts, Set<String> friendIds) {
  final friends = <PostModel>[];
  final others = <PostModel>[];
  for (final p in posts) {
    (friendIds.contains(p.userId) ? friends : others).add(p);
  }
  return [...friends, ...others];
}

// ブログのみのタイムライン（フレンド優先）
final blogTimelineProvider = Provider<AsyncValue<List<PostModel>>>((ref) {
  final friendIds = ref.watch(followingIdsProvider).value ?? <String>{};
  return ref.watch(timelineProvider).whenData(
        (posts) => _friendsFirst(posts.where((p) => p.type == 'blog').toList(), friendIds),
      );
});

// 今日の一曲のみのタイムライン (24時間以内のもの・フレンド優先)
final todaySongProvider = Provider<AsyncValue<List<PostModel>>>((ref) {
  final friendIds = ref.watch(followingIdsProvider).value ?? <String>{};
  return ref.watch(timelineProvider).whenData((posts) {
    final now = DateTime.now();
    final recent = posts.where((p) {
      if (p.type != 'song_of_the_day') return false;
      return now.difference(p.createdAt).inHours < 24;
    }).toList();
    return _friendsFirst(recent, friendIds);
  });
});

// 投稿用サービス
final postServiceProvider = Provider((ref) => PostService(ref));

final blogsByTagProvider = FutureProvider.family<List<PostModel>, String>((ref, tag) async {
  final querySnapshot = await FirebaseFirestore.instance
      .collection('Posts')
      .where('type', isEqualTo: 'blog')
      .where('tags', arrayContains: tag)
      .get();
      
  final posts = querySnapshot.docs.map((doc) => PostModel.fromJson(doc.data(), doc.id)).toList();
  posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return posts;
});

// 特定のユーザーの投稿を取得するProvider（マイページ用・リアルタイム購読）
final userPostsProvider = StreamProvider.family<List<PostModel>, String>((ref, userId) {
  return FirebaseFirestore.instance
      .collection('Posts')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) {
    final posts = snapshot.docs.map((doc) => PostModel.fromJson(doc.data(), doc.id)).toList();
    // 複合インデックスエラーを回避し即時動作させるため、アプリ側で新着順にソート
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  });
});

class PostService {
  final Ref ref;
  PostService(this.ref);

  Future<void> createPost(MusicItem item, String comment, {String type = 'song_of_the_day'}) async {
    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) throw Exception('ログインしていません');
    
    // プロフィール情報を取得して名前を含める（冗長化して高速な読み取りを実現）
    final profileDoc = await FirebaseFirestore.instance.collection('Users').doc(currentUser.uid).get();
    final userName = profileDoc.data()?['name'] ?? 'ユーザー';

    final post = PostModel(
      id: '', // 自動生成されるため空でOK
      userId: currentUser.uid,
      userName: userName,
      musicItemId: item.id,
      musicItemName: item.name,
      musicItemArtist: item.artistName,
      musicItemImageUrl: item.imageUrl,
      musicItemType: item.type,
      comment: comment,
      type: type,
      commentCount: 0,
      createdAt: DateTime.now(), // Local timestamp, overriden by serverTimestamp on save
    );

    await FirebaseFirestore.instance.collection('Posts').add(post.toJson());
    ref.invalidate(userPostsProvider(currentUser.uid));
  }

  Future<void> createBlogPost(String title, String content, List<String> tags, {MusicItem? citedItem}) async {
    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) throw Exception('ログインしていません');
    
    final profileDoc = await FirebaseFirestore.instance.collection('Users').doc(currentUser.uid).get();
    final userName = profileDoc.data()?['name'] ?? 'ユーザー';

    final post = PostModel(
      id: '',
      userId: currentUser.uid,
      userName: userName,
      musicItemId: citedItem?.id ?? '',
      musicItemName: citedItem?.name ?? '',
      musicItemArtist: citedItem?.artistName ?? '',
      musicItemImageUrl: citedItem?.imageUrl ?? '',
      musicItemType: citedItem?.type ?? '',
      comment: content, // ブログ本文をcommentに格納
      type: 'blog',
      title: title,
      tags: tags,
      commentCount: 0,
      createdAt: DateTime.now(),
    );

    await FirebaseFirestore.instance.collection('Posts').add(post.toJson());
    ref.invalidate(userPostsProvider(currentUser.uid));
  }

  Future<void> deletePost(String postId) async {
    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) throw Exception('ログインしていません');
    
    // 投稿者本人のみ削除可能
    final postRef = FirebaseFirestore.instance.collection('Posts').doc(postId);
    final doc = await postRef.get();
    if (doc.exists && doc.data()?['userId'] == currentUser.uid) {
      // 紐づくコメントもまとめて削除
      final comments = await postRef.collection('Comments').get();
      final batch = FirebaseFirestore.instance.batch();
      for (final commentDoc in comments.docs) {
        batch.delete(commentDoc.reference);
      }
      batch.delete(postRef);
      await batch.commit();

      // キャッシュを更新
      ref.invalidate(userPostsProvider(currentUser.uid));
    } else {
      throw Exception('削除する権限がありません');
    }
  }
}
