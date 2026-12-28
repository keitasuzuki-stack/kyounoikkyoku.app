import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_tag_model.dart';
import '../models/music_item.dart';

final tagFutureProvider = FutureProvider.family<ItemTagModel?, String>((ref, itemId) async {
  final doc = await FirebaseFirestore.instance.collection('ItemTags').doc(itemId).get();
  if (doc.exists && doc.data() != null) {
    return ItemTagModel.fromJson(doc.data()!);
  }
  return null;
});

final tagUpdateProvider = Provider((ref) => TagUpdateService(ref));

class TagUpdateService {
  final Ref ref;
  TagUpdateService(this.ref);

  Future<void> updateTags(MusicItem item, List<String> tags, String decade) async {
    final model = ItemTagModel(
      itemId: item.id,
      name: item.name,
      type: item.type,
      tags: tags,
      decade: decade,
      updatedAt: DateTime.now(),
    );
    await FirebaseFirestore.instance.collection('ItemTags').doc(item.id).set(model.toJson());
    
    // データを更新した後、FutureProviderを再読み込みさせる
    ref.invalidate(tagFutureProvider(item.id));
  }
}

// 運営側で用意した代表的なタグリスト
final predefinedTags = [
  'ポップス',
  'ジャズ',
  'クラシック音楽',
  'ヒップホップ',
  'ヘヴィメタル',
  'パンクロック',
  'ブルース',
  'ソウルミュージック',
  'ファンク',
  'レゲエ',
  'ハウス',
  'テクノ',
  'トランス',
  'EDM',
  '電子音楽',
  'クラブミュージック',
  'ダンスミュージック',
  'グランジ',
  'シューゲイザー',
  'ポストロック',
  'ドリームポップ',
  'マスロック（マスコア含む）',
  'インディーロック',
  'ブリットポップ',
  'マッドチェスター',
  'ロックンロールリバイバル',
  'ガレージロック（リバイバル含む）',
  'サイケデリックロック',
  'サザンロック',
  'スワンプロック',
  'パブロック',
  'クラウトロック',
  'ロカビリー',
  'エモ（エモーショナルハードコア）',
  'スクリーモ',
  'ポップパンク',
  'メロディックハードコア（メロコア）',
  '青春パンク',
  'カオティックハードコア',
  'オイパンク',
  'ファストコア',
  'クラストコア',
  'スカコア（スカパンク）',
  'プログレッシブロック',
  'ポストパンク',
  'ノイズロック',
  'デジタルロック',
  'ミクスチャーロック',
  'ピアノロック',
  'パワーポップ',
  'バロックポップ',
  'デスメタル',
  'メロディックデスメタル',
  'スウェディッシュデスメタル',
  'ブラックメタル',
  'ブラックゲイズ',
  'グラインドコア',
  'スラッシュメタル',
  'ベイエリアスラッシュメタル',
  'デスラッシュ',
  'ドゥームメタル',
  'スラッジメタル',
  'ドローンメタル',
  'ストーナーロック',
  'モダンヘヴィネス',
  'パワーメタル',
  'メロディックスピードメタル',
  'ネオクラシカルメタル',
  'シンフォニックメタル',
  '北欧メタル',
  'フォークメタル',
  'ケルティックメタル',
  'ヴァイキングメタル',
  'メタルコア',
  'ニューメタル（ラウドロック）',
  'ラップメタル',
  'ファンクメタル',
  'プログレッシブメタル',
  'LAメタル',
  'アシッドハウス',
  'シカゴハウス',
  'ディープハウス',
  'テックハウス',
  'プログレッシブハウス',
  'エレクトロハウス',
  'アフロハウス',
  'フィルターハウス',
  'バレアリックハウス',
  'サイケデリックトランス',
  'ゴアトランス',
  'ダッチトランス',
  'エピックトランス',
  'ユーフォリックトランス',
  'テックトランス',
  'ハードトランス',
  'ガバ（ニュースタイルガバ含む）',
  'シュランツ',
  'スピードコア',
  'テラーコア',
  'エクストラトーン',
  'ハッピーハードコア',
  'マキナ',
  'UKハードコア',
  'デジタルハードコア',
  'ドラムンベース',
  'ドリルンベース',
  'ダブステップ',
  'ブロステップ',
  'トリップホップ',
  'グライム',
  '2ステップ（ガラージ）',
  'ビッグビート',
  'ブレイクコア',
  'ジャングル',
  'ヴェイパーウェイヴ',
  'シンセウェイヴ',
  'チルウェイヴ',
  'ウィッチハウス',
  'チップチューン',
  'ナイトコア',
  'フューチャーベース',
  'エレクトロスイング',
  'IDM（インテリジェントダンスミュージック）',
  'ビバップ',
  'ハードバップ',
  'クールジャズ',
  'モードジャズ',
  'フリージャズ',
  'スムーズジャズ',
  'アシッドジャズ',
  'ジャズファンク',
  'ディキシーランドジャズ',
  'スウィングジャズ',
  'ネオソウル',
  'ニューソウル',
  'モータウン',
  'フィラデルフィア（フィリー）ソウル',
  'シカゴソウル',
  'ディープソウル',
  'Pファンク',
  'ブーガルー',
  'ドゥーワップ',
  'トラップ',
  'Gファンク',
  'ギャングスタラップ',
  'チカーノラップ',
  'ブームバップ',
  'シティポップ',
  '渋谷系',
  'ギターポップ',
  'ネオアコースティック',
  'ソフトロック',
  'ニューロマンティック',
  'シンセポップ / テクノポップ',
  'チルアウト',
  'ボサノヴァ',
  'ショーロ',
  'マンボ',
  'ルンバ',
  'チャチャ',
  'ソン',
  'タンゴ',
  'クンビア',
  'レゲトン',
  'ダンスホールレゲエ',
  'ロックステディ',
  'ソカ',
  'カリプソ',
  'ファド',
  'カンツォーネ',
  'ミュゼット',
  'ジプシーブラス',
  'チャルガ',
  'ターボフォーク',
  'ケズマー',
  'ケルト音楽（リールジグ等）',
  'ヨーデル',
  'ブルーグラス',
  'ケイジャン',
  'ザディコ',
  'デルタブルース',
  'アフロビート',
  'ハイライフ',
  'ライ',
  'ガムラン',
  'ホーミー',
  'ドドンパ',
];

// 年代リスト
final decadesList = [
  '1960s', '1970s', '1980s', '1990s', '2000s', '2010s', '2020s'
];

final tagFrequencyProvider = FutureProvider<Map<String, int>>((ref) async {
  final snapshot = await FirebaseFirestore.instance.collection('ItemTags').get();
  final counts = <String, int>{};
  for (final doc in snapshot.docs) {
    final tags = doc.data()['tags'] as List<dynamic>?;
    if (tags != null) {
      for (final tag in tags) {
        final tagStr = tag.toString();
        counts[tagStr] = (counts[tagStr] ?? 0) + 1;
      }
    }
  }
  return counts;
});

final sortedTagsProvider = Provider<List<String>>((ref) {
  final counts = ref.watch(tagFrequencyProvider).value ?? {};
  final tags = List<String>.from(predefinedTags);
  tags.sort((a, b) {
    final countA = counts[a] ?? 0;
    final countB = counts[b] ?? 0;
    if (countA != countB) {
      return countB.compareTo(countA);
    }
    return predefinedTags.indexOf(a).compareTo(predefinedTags.indexOf(b));
  });
  return tags;
});

final browseProvider = FutureProvider.family<List<ItemTagModel>, BrowseQuery>((ref, query) async {
  Query collection = FirebaseFirestore.instance.collection('ItemTags');
  if (query.isList) {
    collection = collection.where(query.field, arrayContains: query.value);
  } else {
    collection = collection.where(query.field, isEqualTo: query.value);
  }
  
  final querySnapshot = await collection.get();
  return querySnapshot.docs.map((doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ItemTagModel.fromJson(data);
  }).toList();
});

class BrowseQuery {
  final String field; // 'decade' or 'tags'
  final String value;
  final bool isList;
  const BrowseQuery(this.field, this.value, this.isList);

  @override
  bool operator ==(Object other) => identical(this, other) || other is BrowseQuery && field == other.field && value == other.value && isList == other.isList;
  
  @override
  int get hashCode => field.hashCode ^ value.hashCode ^ isList.hashCode;
}
