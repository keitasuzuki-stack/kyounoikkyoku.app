import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/post_provider.dart';
import '../models/music_item.dart';
import 'music_picker_screen.dart';
import 'tag_picker_dialog.dart';

class BlogEditorScreen extends ConsumerStatefulWidget {
  final MusicItem? initialCitedItem;

  const BlogEditorScreen({super.key, this.initialCitedItem});

  @override
  ConsumerState<BlogEditorScreen> createState() => _BlogEditorScreenState();
}

class _BlogEditorScreenState extends ConsumerState<BlogEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  List<String> _selectedTags = [];
  bool _isSubmitting = false;
  MusicItem? _citedItem;

  @override
  void initState() {
    super.initState();
    _citedItem = widget.initialCitedItem;
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('タイトルと本文を入力してください')));
      return;
    }

    setState(() { _isSubmitting = true; });
    try {
      await ref.read(postServiceProvider).createBlogPost(title, content, _selectedTags, citedItem: _citedItem);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ブログを投稿しました！')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('エラー: $e')));
    } finally {
      if (mounted) setState(() { _isSubmitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ブログを書く'),
        actions: [
          _isSubmitting
              ? const Center(child: Padding(padding: EdgeInsets.only(right: 16.0), child: CircularProgressIndicator(color: Colors.deepPurple)))
              : TextButton(
                  onPressed: _submit,
                  child: const Text('投稿', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16)),
                )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'タイトル',
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            
            // ジャンルタグ選択
            InkWell(
              onTap: () async {
                final tags = await showTagPickerDialog(context, ref, _selectedTags);
                if (tags != null) {
                  setState(() { _selectedTags = tags; });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.local_offer, size: 20, color: Colors.grey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _selectedTags.isEmpty
                          ? const Text('ジャンルタグを追加', style: TextStyle(color: Colors.grey))
                          : Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: _selectedTags.map((tag) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.deepPurple),
                                ),
                                child: Text(tag, style: const TextStyle(fontSize: 12)),
                              )).toList(),
                            ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const Divider(),
            
            // 引用機能
            InkWell(
              onTap: () async {
                final selected = await Navigator.push<MusicItem>(
                  context,
                  MaterialPageRoute(builder: (context) => const MusicPickerScreen()),
                );
                if (selected != null) {
                  setState(() { _citedItem = selected; });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    if (_citedItem != null && _citedItem!.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(_citedItem!.imageUrl, width: 40, height: 40, fit: BoxFit.cover),
                      )
                    else
                      const Icon(Icons.music_note, color: Colors.deepPurple),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _citedItem != null ? '${_citedItem!.name} / ${_citedItem!.artistName}' : 'アーティストやアルバムを引用する',
                        style: TextStyle(color: _citedItem != null ? Colors.white : Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_citedItem != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => setState(() => _citedItem = null),
                      )
                    else
                      const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                hintText: '自由に音楽について語りましょう...',
                border: InputBorder.none,
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
