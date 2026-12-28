class UserProfile {
  final String id;
  final String name;
  final String bio;
  final String profileImageUrl;
  final int followerCount;
  final int followingCount;

  UserProfile({
    required this.id,
    required this.name,
    this.bio = '',
    this.profileImageUrl = '',
    this.followerCount = 0,
    this.followingCount = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      bio: json['bio'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      followerCount: json['followerCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bio': bio,
      'profileImageUrl': profileImageUrl,
      'followerCount': followerCount,
      'followingCount': followingCount,
    };
  }

  UserProfile copyWith({
    String? name,
    String? bio,
    String? profileImageUrl,
    int? followerCount,
    int? followingCount,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}
