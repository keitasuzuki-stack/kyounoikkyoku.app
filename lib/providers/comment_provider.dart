import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment_model.dart';
import 'auth_provider.dart';

// 特定の投稿に紐づくコメント一覧を取得するStreamProvider（古い順で会話順に並べる）
final postCommentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, postId) {
  return FirebaseFirestore.instance
      .collection('Posts')
      .doc(postId)
      .collection('Comments')
      .orderBy('createdAt', descending: false)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => CommentModel.fromJson(doc.data(), doc.id)).toList();
  });
});

final commentServiceProvider = Provider((ref) => CommentService(ref));

class CommentService {
  final Ref ref;
  CommentService(this.ref);

  Future<void> addComment(String postId, String content) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty) return;

    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) throw Exception('ログインしていません');

    // プロフィール情報を取得して名前を反映
    final profileDoc = await FirebaseFirestore.instance.collection('Users').doc(currentUser.uid).get();
    final userName = profileDoc.data()?['name'] ?? 'ユーザー';

    final comment = CommentModel(
      id: '',
      postId: postId,
      userId: currentUser.uid,
      userName: userName,
      content: trimmedContent,
      createdAt: DateTime.now(),
    );

    final postRef = FirebaseFirestore.instance.collection('Posts').doc(postId);
    final commentsRef = postRef.collection('Comments');

    // コメント作成と投稿のコメント数カウントをFirestoreバッチまたはトランザクションで実行
    final batch = FirebaseFirestore.instance.batch();
    final newCommentDoc = commentsRef.doc();
    batch.set(newCommentDoc, comment.toJson());
    batch.update(postRef, {
      'commentCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  Future<void> deleteComment({
    required String postId,
    required String commentId,
    required String postAuthorId,
  }) async {
    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) throw Exception('ログインしていません');

    final postRef = FirebaseFirestore.instance.collection('Posts').doc(postId);
    final commentDocRef = postRef.collection('Comments').doc(commentId);
    final commentDoc = await commentDocRef.get();

    if (!commentDoc.exists) {
      throw Exception('コメントが見つかりません');
    }

    final commentUserId = commentDoc.data()?['userId'];

    // コメント投稿者本人、もしくは投稿のオーナーのみ削除可能
    final canDelete = (currentUser.uid == commentUserId) || (currentUser.uid == postAuthorId);
    if (!canDelete) {
      throw Exception('コメントを削除する権限がありません');
    }

    final batch = FirebaseFirestore.instance.batch();
    batch.delete(commentDocRef);
    batch.update(postRef, {
      'commentCount': FieldValue.increment(-1),
    });

    await batch.commit();
  }
}
