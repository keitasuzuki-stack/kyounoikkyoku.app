import 'dart:io';

void main() async {
  final file = File('E:/kyouno1kyokuapp/lib/providers/tag_provider.dart');
  var content = await file.readAsString();
  
  final regex = RegExp(r'final predefinedTags = \[(.*?)\];', dotAll: true);
  final match = regex.firstMatch(content);
  
  if (match != null) {
    final listStr = match.group(1)!;
    final currentTags = listStr.split(',')
        .map((e) => e.trim().replaceAll("'", ""))
        .where((e) => e.isNotEmpty)
        .toSet();
    
    final essentials = [
      'J-POP', 'K-POP', 'Anime', 'Vocaloid', 'Enka', 'Pop', 'Rock', 
      'Hard Rock', 'Heavy Metal', 'Punk', 'Hip-Hop', 'R&B', 'Soul', 
      'Funk', 'Jazz', 'Blues', 'Classical', 'Electronic', 'Techno', 
      'House', 'Trance', 'Dance', 'Indie', 'Alternative', 'Folk', 
      'Country', 'Reggae', 'Latin', 'Bossa Nova', 'Acoustic', 'Instrumental', 
      'Lo-Fi', 'Ambient', 'アニソン', 'ボカロ', '歌謡曲', '邦ロック'
    ];
    
    currentTags.addAll(essentials);
    
    final sortedTags = currentTags.toList()..sort();
    final formatted = sortedTags.map((t) => "'$t'").join(', ');
    
    content = content.replaceFirst(regex, 'final predefinedTags = [$formatted];');
    await file.writeAsString(content);
    print('Added missing tags. Total: ${sortedTags.length}');
  }
}
