class ItemTagModel {
  final String itemId;
  final String name;
  final String type;
  final List<String> tags;
  final String decade;
  final DateTime updatedAt;

  ItemTagModel({
    required this.itemId,
    required this.name,
    required this.type,
    required this.tags,
    required this.decade,
    required this.updatedAt,
  });

  factory ItemTagModel.fromJson(Map<String, dynamic> json) {
    return ItemTagModel(
      itemId: json['itemId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      decade: json['decade'] as String? ?? '',
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'name': name,
      'type': type,
      'tags': tags,
      'decade': decade,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
