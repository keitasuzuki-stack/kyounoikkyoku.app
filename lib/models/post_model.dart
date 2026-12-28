import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String musicItemId;
  final String musicItemName;
  final String musicItemArtist;
  final String musicItemImageUrl;
  final String musicItemType;
  final String comment;
  final String type; // 'song_of_the_day' or 'blog'
  final String title;
  final List<String> tags;
  final int commentCount;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.musicItemId,
    required this.musicItemName,
    required this.musicItemArtist,
    required this.musicItemImageUrl,
    required this.musicItemType,
    required this.comment,
    this.type = 'song_of_the_day',
    this.title = '',
    this.tags = const [],
    this.commentCount = 0,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json, String id) {
    return PostModel(
      id: id,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      musicItemId: json['musicItemId'] ?? '',
      musicItemName: json['musicItemName'] ?? '',
      musicItemArtist: json['musicItemArtist'] ?? '',
      musicItemImageUrl: json['musicItemImageUrl'] ?? '',
      musicItemType: json['musicItemType'] ?? '',
      comment: json['comment'] ?? '',
      type: json['type'] ?? 'song_of_the_day',
      title: json['title'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      commentCount: json['commentCount'] as int? ?? 0,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'musicItemId': musicItemId,
      'musicItemName': musicItemName,
      'musicItemArtist': musicItemArtist,
      'musicItemImageUrl': musicItemImageUrl,
      'musicItemType': musicItemType,
      'comment': comment,
      'type': type,
      'title': title,
      'tags': tags,
      'commentCount': commentCount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
