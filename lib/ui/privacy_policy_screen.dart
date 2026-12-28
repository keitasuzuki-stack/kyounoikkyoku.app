import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const String privacyPolicyUrl =
    'https://sites.google.com/sapporo-sh.jp/digseed-privacypolicy/%E3%83%9B%E3%83%BC%E3%83%A0';

/// プライバシーポリシーのWebサイトを開く関数
/// （開けない場合はフォールバックとしてアプリ内画面に遷移）
Future<void> openPrivacyPolicy(BuildContext context) async {
  final uri = Uri.parse(privacyPolicyUrl);
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
      );
    }
  } catch (e) {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
      );
    }
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('プライバシーポリシー', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            tooltip: 'Webサイトで開く',
            onPressed: () async {
              final uri = Uri.parse(privacyPolicyUrl);
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Webサイトへの案内バナー
            InkWell(
              onTap: () async {
                final uri = Uri.parse(privacyPolicyUrl);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.deepPurpleAccent.withOpacity(0.5)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.language, color: Colors.deepPurpleAccent, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('公式Webサイトで閲覧する', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          SizedBox(height: 2),
                          Text('ブラウザで最新のポリシーを表示します', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.open_in_new, color: Colors.grey, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'プライバシーポリシー',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '本プライバシーポリシー（以下「本ポリシー」といいます）は、Digseed（ディグシード）（以下「当サービス」といいます）における、ユーザーの個人情報の取扱いおよび保護方針について定めるものです。',
              style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            
            _buildSectionTitle('1. 取得する情報およびその取得方法'),
            _buildParagraph('当サービスは、本アプリの提供・改善・適正な運用のために、以下のユーザー情報を取得することがあります。'),
            _buildSubTitle('(1) ユーザーから直接ご提供いただく情報'),
            _buildBulletList([
              'アカウント登録情報: メールアドレス、暗号化されたパスワード',
              'プロフィール情報: ユーザー名、自己紹介文、アイコン画像',
              'ユーザー投稿コンテンツ: 「今日の一曲」投稿、「ブログ」記事（タイトル・本文・タグ・引用情報）、投稿に対するコメント',
              'ソーシャル連携データ: フォロー・フォロワーの関係性情報',
              'ジャンルタグ・年代情報: アーティストやアルバムに対するタグ・年代付与データ',
              'お問い合わせ情報: サポート連絡時のメールアドレスや問い合わせ内容',
            ]),
            _buildSubTitle('(2) サービスの利用に伴い自動的に取得される情報'),
            _buildBulletList([
              '端末モデル、OSバージョン、言語設定等の端末・ネットワーク情報',
              'アクセスログ、アプリ起動履歴、エラーログ、クラッシュレポート情報',
            ]),
            _buildSubTitle('(3) 外部サービス連携によって取得する情報'),
            _buildBulletList([
              '音楽配信サービス（Spotify / Apple Music）の公開データ（楽曲名、アーティスト名、ジャケット画像URL、ジャンル情報等）',
            ]),
            const SizedBox(height: 24),

            _buildSectionTitle('2. 情報の利用目的'),
            _buildBulletList([
              '本アプリの機能・サービスの提供および管理（認証、投稿・コメント機能、タイムライン配信、ルーツ情報の管理等）',
              'サービスの品質向上、新機能開発、利用動向の分析、不具合の調査・修正',
              'スパム行為、誹謗中傷、不正利用の調査・防止・対応',
              'お問い合わせへの対応、重要なお知らせの通知',
            ]),
            const SizedBox(height: 24),

            _buildSectionTitle('3. 外部サービスの利用および第三者提供'),
            _buildParagraph('当サービスは、法令に基づく場合を除き、あらかじめユーザーの同意を得ることなく個人情報を第三者に提供することはありません。ただし、機能提供やインフラ運用のために以下の外部サービスを利用しています。'),
            _buildBulletList([
              'Firebase（提供者: Google LLC）: 認証、データベース管理、ログ解析等',
              'Spotify Web API（提供者: Spotify AB）: 楽曲メタデータの検索・取得',
              'Apple Music API / iTunes Search API（提供者: Apple Inc.）: 楽曲メタデータの検索・取得',
            ]),
            const SizedBox(height: 24),

            _buildSectionTitle('4. 個人情報の安全管理措置'),
            _buildParagraph('当サービスは、取り扱う個人情報の漏えい、滅失または毀損の防止その他の安全管理のために、通信の暗号化（SSL/TLS）、アクセス制御、認証トークンの保護などの適切なセキュリティ措置を講じています。'),
            const SizedBox(height: 24),

            _buildSectionTitle('5. ユーザーの権利・アカウントおよびデータの削除'),
            _buildBulletList([
              'アプリ内での編集・削除: プロフィール情報はマイページからいつでも変更可能です。投稿・コメントは各画面の削除ボタンから即座に削除できます。',
              'アカウントの完全削除: アプリ内設定またはお問い合わせ窓口よりアカウント削除をお申し出いただけます。削除後は関連する個人データは復元不可能な形で消去されます。',
            ]),
            const SizedBox(height: 24),

            _buildSectionTitle('6. 免責事項'),
            _buildParagraph('外部サービスの中断や仕様変更により生じた損害について、当サービスに故意または重過失がある場合を除き責任を負いません。また、公開設定された投稿やコメントは他のユーザーにも閲覧可能となるため、個人情報の掲載等には十分ご注意ください。'),
            const SizedBox(height: 24),

            _buildSectionTitle('7. プライバシーポリシーの改定'),
            _buildParagraph('法令の改正やサービス内容の変更等に応じて、本ポリシーを改定することがあります。重要な改定がある場合には、アプリ内等を通じて通知します。'),
            const SizedBox(height: 24),

            _buildSectionTitle('8. お問い合わせ窓口'),
            _buildBulletList([
              'サービス名: Digseed（ディグシード）',
              '運営者: Digseed 開発チーム',
              '連絡先メールアドレス: keita_suzuki@sapporo-sh-jp',
            ]),
            const SizedBox(height: 32),
            const Divider(color: Colors.white24),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                '制定日: 2026年11月21日',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent),
      ),
    );
  }

  Widget _buildSubTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.white),
      ),
    );
  }

  Widget _buildBulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(color: Colors.deepPurpleAccent, fontSize: 14, fontWeight: FontWeight.bold)),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.white70),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
