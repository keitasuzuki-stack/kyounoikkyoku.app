import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_provider.dart';
import 'user_profile_provider.dart';
import '../models/user_profile_model.dart';

// 特定のユーザーをフォローしているかどうかを判定するProvider
final isFollowingProvider = FutureProvider.family<bool, String>((ref, targetUserId) async {
  final currentUser = ref.watch(authStateChangesProvider).value;
  if (currentUser == null) return false;

  final doc = await FirebaseFirestore.instance
      .collection('Users')
      .doc(currentUser.uid)
      .collection('Following')
      .doc(targetUserId)
      .get();
      
  return doc.exists;
});

// フォロー操作を行うサービス
final followServiceProvider = Provider((ref) => FollowService(ref));

class FollowService {
  final Ref ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FollowService(this.ref);

  Future<void> toggleFollow(String targetUserId) async {
    final currentUser = ref.read(authStateChangesProvider).value;
    if (currentUser == null) return;

    final currentUserId = currentUser.uid;
    final followingRef = _firestore.collection('Users').doc(currentUserId).collection('Following').doc(targetUserId);
    final followerRef = _firestore.collection('Users').doc(targetUserId).collection('Followers').doc(currentUserId);
    final targetUserRef = _firestore.collection('Users').doc(targetUserId);
    final currentUserRef = _firestore.collection('Users').doc(currentUserId);

    final doc = await followingRef.get();
    
    await _firestore.runTransaction((transaction) async {
      if (doc.exists) {
        // Unfollow
        transaction.delete(followingRef);
        transaction.delete(followerRef);
        transaction.update(currentUserRef, {'followingCount': FieldValue.increment(-1)});
        transaction.update(targetUserRef, {'followerCount': FieldValue.increment(-1)});
      } else {
        // Follow
        transaction.set(followingRef, {'createdAt': FieldValue.serverTimestamp()});
        transaction.set(followerRef, {'createdAt': FieldValue.serverTimestamp()});
        transaction.update(currentUserRef, {'followingCount': FieldValue.increment(1)});
        transaction.update(targetUserRef, {'followerCount': FieldValue.increment(1)});
      }
    });

    ref.invalidate(isFollowingProvider(targetUserId));
    ref.invalidate(userProfileProvider(targetUserId));
    ref.invalidate(currentUserProfileProvider);
  }
}

// ---- フレンド機能 (フォロー中 = フレンド) ----

// フレンド（フォロー中）のユーザーID一覧をリアルタイム監視
final followingIdsProvider = StreamProvider<Set<String>>((ref) {
  final currentUser = ref.watch(authStateChangesProvider).value;
  if (currentUser == null) return Stream.value(<String>{});

  return FirebaseFirestore.instance
      .collection('Users')
      .doc(currentUser.uid)
      .collection('Following')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((d) => d.id).toSet());
});

// フレンドのプロフィール一覧
final friendProfilesProvider = FutureProvider<List<UserProfile>>((ref) async {
  final ids = await ref.watch(followingIdsProvider.future);
  if (ids.isEmpty) return [];

  final docs = await Future.wait(
    ids.map((id) => FirebaseFirestore.instance.collection('Users').doc(id).get()),
  );
  final profiles = <UserProfile>[];
  for (final doc in docs) {
    final data = doc.data();
    if (doc.exists && data != null) {
      profiles.add(UserProfile.fromJson({...data, 'id': doc.id}));
    }
  }
  profiles.sort((a, b) => a.name.compareTo(b.name));
  return profiles;
});

// ユーザー名の前方一致検索（自分自身は除外）
final userSearchProvider = FutureProvider.family<List<UserProfile>, String>((ref, query) async {
  final q = query.trim();
  if (q.isEmpty) return [];

  final currentUser = ref.read(authStateChangesProvider).value;
  final snapshot = await FirebaseFirestore.instance
      .collection('Users')
      .where('name', isGreaterThanOrEqualTo: q)
      .where('name', isLessThan: '$q\uf8ff')
      .limit(20)
      .get();

  return snapshot.docs
      .where((doc) => doc.id != currentUser?.uid)
      .map((doc) => UserProfile.fromJson({...doc.data(), 'id': doc.id}))
      .toList();
});
