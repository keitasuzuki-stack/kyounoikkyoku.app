import 'package:flutter/material.dart';
import '../../models/music_item.dart';
import '../detail_screen.dart';

class MusicItemTile extends StatelessWidget {
  final MusicItem item;
  final VoidCallback? onTap;

  const MusicItemTile({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(item.type == 'artist' ? 25 : 4),
        child: item.imageUrl.isNotEmpty
            ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
            : Container(
                width: 50, height: 50, color: Colors.grey[800],
                child: const Icon(Icons.music_note, color: Colors.grey),
              ),
      ),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        item.type == 'track' ? '楽曲 • ${item.artistName}' : item.type.toUpperCase(),
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
      onTap: onTap ?? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(item: item),
          ),
        );
      },
    );
  }
}
