class MusicItem {
  final String id;
  final String name;
  final String type; // 'track', 'artist', 'album'
  final String imageUrl;
  final String artistName;

  MusicItem({
    required this.id,
    required this.name,
    required this.type,
    this.imageUrl = '',
    this.artistName = '',
  });

  factory MusicItem.fromJson(Map<String, dynamic> json) {
    final type = json['type'] ?? '';
    String imageUrl = '';
    
    if (json.containsKey('album') && json['album']['images'] != null && json['album']['images'].isNotEmpty) {
      imageUrl = json['album']['images'][0]['url'];
    } else if (json.containsKey('images') && json['images'] != null && json['images'].isNotEmpty) {
      imageUrl = json['images'][0]['url'];
    }

    String artistName = '';
    if (json.containsKey('artists') && json['artists'] != null && json['artists'].isNotEmpty) {
      artistName = json['artists'][0]['name'];
    }

    return MusicItem(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown',
      type: type,
      imageUrl: imageUrl,
      artistName: artistName,
    );
  }
}
