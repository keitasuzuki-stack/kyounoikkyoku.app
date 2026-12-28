import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/music_item.dart';
import '../../providers/tag_provider.dart';
import '../../providers/post_provider.dart';

class DetailScreen extends ConsumerWidget {
  final MusicItem item;

  const DetailScreen({super.key, required this.item});

  void _showPostDialog(BuildContext context, WidgetRef ref) {
    String comment = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('今日の一曲として投稿'),
          content: TextField(
            decoration: const InputDecoration(
              hintText: 'おすすめの理由やコメントを入力...',
              filled: true,
              fillColor: Colors.black,
            ),
            maxLines: 4,
            onChanged: (val) => comment = val,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(postServiceProvider).createPost(item, comment);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('タイムラインに投稿しました！')));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: const Text('投稿する', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showTagEditDialog(BuildContext context, WidgetRef ref, List<String> currentTags, String currentDecade) {
    List<String> selectedTags = List.from(currentTags);
    String selectedDecade = currentDecade;
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final allTags = ref.read(sortedTagsProvider);
            final filteredTags = allTags
                .where((tag) => tag.toLowerCase().contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('タグと年代の編集', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  const Text('年代', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedDecade.isNotEmpty ? selectedDecade : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    hint: const Text('年代を選択'),
                    items: decadesList.map((decade) {
                      return DropdownMenuItem(value: decade, child: Text(decade));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDecade = value ?? '';
                      });
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  const Text('ジャンルタグ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'タグを検索...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: filteredTags.map((tag) {
                          final isSelected = selectedTags.contains(tag);
                          return FilterChip(
                            label: Text(tag),
                            selected: isSelected,
                            selectedColor: Colors.deepPurple,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  selectedTags.add(tag);
                                } else {
                                  selectedTags.remove(tag);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await ref.read(tagUpdateProvider).updateTags(item, selectedTags, selectedDecade);
                      if (context.mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('保存する', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagState = ref.watch(tagFutureProvider(item.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'post') {
                _showPostDialog(context, ref);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'post',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text('今日の一曲として投稿'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // カバー画像
            if (item.imageUrl.isNotEmpty)
              Image.network(
                item.imageUrl,
                height: 300,
                fit: BoxFit.cover,
              )
            else
              Container(
                height: 300,
                color: Colors.grey[800],
                child: const Icon(Icons.music_note, size: 100, color: Colors.grey),
              ),
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.type == 'track' ? '楽曲 • ${item.artistName}' : item.type.toUpperCase(),
                    style: TextStyle(fontSize: 16, color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 24),
                  
                  // Firestoreからのデータ表示
                  tagState.when(
                    data: (tagModel) {
                      final tags = tagModel?.tags ?? [];
                      final decade = tagModel?.decade ?? '';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'ジャンルタグ・年代',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.deepPurple),
                                onPressed: () => _showTagEditDialog(context, ref, tags, decade),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (decade.isEmpty && tags.isEmpty)
                            const Text('まだタグや年代が設定されていません。右上の編集ボタンから追加してください。', style: TextStyle(color: Colors.grey)),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (decade.isNotEmpty)
                                Chip(
                                  label: Text(decade),
                                  backgroundColor: Colors.deepPurple.withOpacity(0.4),
                                  side: BorderSide.none,
                                ),
                              ...tags.map((tag) => Chip(
                                label: Text(tag),
                                backgroundColor: Colors.grey[800],
                                side: BorderSide.none,
                              )),
                            ],
                          ),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Text('エラー: $err', style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
