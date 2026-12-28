import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/search_provider.dart';
import '../models/music_item.dart';

class MusicPickerScreen extends ConsumerStatefulWidget {
  final String? allowedType; // e.g. 'track', 'artist', 'album'
  final String? customTitle;

  const MusicPickerScreen({super.key, this.allowedType, this.customTitle});

  @override
  ConsumerState<MusicPickerScreen> createState() => _MusicPickerScreenState();
}

class _MusicPickerScreenState extends ConsumerState<MusicPickerScreen> {
  final _searchController = TextEditingController();

  void _search() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      final type = widget.allowedType ?? 'artist,album';
      ref.read(searchProvider.notifier).search(query, type: type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customTitle ?? '引用する曲・アーティストを検索'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: widget.allowedType == 'track' ? '曲を検索...' : 'アーティストやアルバム名を入力...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.black,
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          Expanded(
            child: searchState.when(
              data: (items) {
                final filteredItems = widget.allowedType != null
                    ? items.where((item) => item.type == widget.allowedType).toList()
                    : items;

                if (filteredItems.isEmpty) {
                  return const Center(child: Text('検索結果がありません'));
                }
                return ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return ListTile(
                      leading: item.imageUrl.isNotEmpty
                          ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.music_note, size: 50),
                      title: Text(item.name),
                      subtitle: Text(item.artistName),
                      onTap: () {
                        Navigator.pop(context, item);
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('エラー: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
