import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile_model.dart';
import 'auth_provider.dart';

// 任意のユーザーのプロフィールを取得するProvider
final userProfileProvider = FutureProvider.family<UserProfile?, String>((ref, userId) async {
  final doc = await FirebaseFirestore.instance.collection('Users').doc(userId).get();
  if (doc.exists && doc.data() != null) {
    return UserProfile.fromJson(doc.data()!);
  }
  return null;
});

// ログイン中の自身のプロフィールを取得するProvider
final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) return null;
  
  final doc = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
  if (doc.exists && doc.data() != null) {
    return UserProfile.fromJson(doc.data()!);
  } else {
    // 初回ログイン時は、メールアドレスから仮の名前を作ってDBに保存する
    final name = user.email?.split('@')[0] ?? 'ユーザー';
    final newProfile = UserProfile(id: user.uid, name: name);
    await FirebaseFirestore.instance.collection('Users').doc(user.uid).set(newProfile.toJson());
    return newProfile;
  }
});

// プロフィールを更新するサービス
final userProfileUpdateProvider = Provider((ref) => UserProfileUpdateService(ref));

class UserProfileUpdateService {
  final Ref ref;
  UserProfileUpdateService(this.ref);

  Future<void> updateProfile({required String userId, String? name, String? bio}) async {
    final docRef = FirebaseFirestore.instance.collection('Users').doc(userId);
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (bio != null) updates['bio'] = bio;
    
    await docRef.set(updates, SetOptions(merge: true));
    
    // キャッシュを無効化して再取得させる
    ref.invalidate(userProfileProvider(userId));
    ref.invalidate(currentUserProfileProvider);
  }
}
