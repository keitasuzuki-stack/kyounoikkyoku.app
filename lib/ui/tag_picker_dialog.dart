import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tag_provider.dart';

Future<List<String>?> showTagPickerDialog(BuildContext context, WidgetRef ref, List<String> initialTags) async {
  return showDialog<List<String>>(
    context: context,
    builder: (context) {
      return TagPickerDialog(initialTags: initialTags);
    },
  );
}

class TagPickerDialog extends ConsumerStatefulWidget {
  final List<String> initialTags;
  const TagPickerDialog({super.key, required this.initialTags});

  @override
  ConsumerState<TagPickerDialog> createState() => _TagPickerDialogState();
}

class _TagPickerDialogState extends ConsumerState<TagPickerDialog> {
  late List<String> _selectedTags;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedTags = List.from(widget.initialTags);
  }

  @override
  Widget build(BuildContext context) {
    // defined in tag_provider.dart
    final allTags = ref.watch(sortedTagsProvider);
    final filteredTags = _searchQuery.isEmpty 
        ? allTags 
        : allTags.where((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: const Text('ジャンルタグを選択'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'タグを検索...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.black,
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filteredTags.length,
                itemBuilder: (context, index) {
                  final tag = filteredTags[index];
                  return CheckboxListTile(
                    title: Text(tag),
                    value: _selectedTags.contains(tag),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                    activeColor: Colors.deepPurple,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, _selectedTags);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
          child: const Text('保存', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
