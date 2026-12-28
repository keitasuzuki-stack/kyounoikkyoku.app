import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://ja.wikipedia.org/w/api.php?action=parse&page=%E9%9F%B3%E6%A5%BD%E3%81%AE%E3%82%B8%E3%83%A3%E3%83%B3%E3%83%AB%E4%B8%80%E8%A6%A7&format=json');
  
  final response = await http.get(url);
  final data = jsonDecode(response.body);
  final html = data['parse']['text']['*'] as String;
  
  final genres = <String>{};
  
  // Very basic regex to match <li><a href="..." title="...">GenreName</a>
  final regex = RegExp(r'<li><a href="/wiki/[^"]*" title="[^"]*">([^<]+)</a>');
  final matches = regex.allMatches(html);
  
  for (final match in matches) {
    final genre = match.group(1)?.trim();
    if (genre != null && genre.length > 1 && genre.length < 30) {
      if (!['関連項目', '外部リンク', '脚注', 'カテゴリ', '編集', '特別', 'Wikipedia', '音楽', '一覧'].contains(genre)) {
        genres.add(genre);
      }
    }
  }
  
  final sortedGenres = genres.toList()..sort();
  print('Found ${sortedGenres.length} genres.');
  
  final formatted = sortedGenres.map((g) => "'$g'").join(', ');
  
  final file = File('E:/kyouno1kyokuapp/lib/providers/tag_provider.dart');
  var content = await file.readAsString();
  
  final replaceRegex = RegExp(r'final predefinedTags = \[\n?.*?\];', dotAll: true);
  content = content.replaceFirst(replaceRegex, 'final predefinedTags = [$formatted];');
  
  await file.writeAsString(content);
  print('Updated tag_provider.dart');
}
