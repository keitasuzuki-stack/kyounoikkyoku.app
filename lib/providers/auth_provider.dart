import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(firebaseAuthProvider));
});

class AuthService {
  final FirebaseAuth _auth;

  AuthService(this._auth);

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> createUserWithEmailAndPassword(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('ログインしていません');
    final uid = user.uid;

    // パスワードが提供されていれば再認証
    if (password != null && user.email != null) {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    }

    try {
      // 1. ユーザーが作成した投稿および紐づくコメントをFirestoreから削除
      final postsQuery = await FirebaseFirestore.instance
          .collection('Posts')
          .where('userId', isEqualTo: uid)
          .get();

      for (final postDoc in postsQuery.docs) {
        final comments = await postDoc.reference.collection('Comments').get();
        final commentBatch = FirebaseFirestore.instance.batch();
        for (final c in comments.docs) {
          commentBatch.delete(c.reference);
        }
        await commentBatch.commit();
        await postDoc.reference.delete();
      }

      // 2. フォロー・フォロワーのサブコレクションおよびプロフィールを削除
      final userRef = FirebaseFirestore.instance.collection('Users').doc(uid);
      final followingDocs = await userRef.collection('Following').get();
      final followerDocs = await userRef.collection('Followers').get();

      final userBatch = FirebaseFirestore.instance.batch();
      for (final f in followingDocs.docs) {
        userBatch.delete(f.reference);
      }
      for (final f in followerDocs.docs) {
        userBatch.delete(f.reference);
      }
      userBatch.delete(userRef);
      await userBatch.commit();

      // 3. Firebase Authentication のアカウントを完全削除
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        rethrow;
      }
      throw Exception('アカウント削除に失敗しました: ${e.message}');
    }
  }
}
