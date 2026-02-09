import 'legal_content.dart';

LegalContent copyrightContentFor(String lang) {
  switch (lang) {
    case 'ja':
      return const LegalContent(
        title: '著作権',
        body: '''
本サイト/システムに含まれるすべてのコンテンツ（文章、画像、UIデザイン、
プログラムコード、データベース、AI生成コンテンツ等）の著作権は、
当社または正当な権利者に帰属します。

当社の書面による許可なく、以下の行為を禁止します：

・複製、転載、改変、再配布
・商用利用
・AI学習データとしての利用

利用をご希望の場合は、事前に当社の書面許可を取得してください。
''',
      );
    case 'zh':
      return const LegalContent(
        title: '著作权',
        body: '''
本网站/系统中所包含的所有内容，包括但不限于：
文字、图片、图标、界面设计、软件代码、数据库、AI生成内容及其他资料，
其著作权均归本公司或相关权利人所有。

未经本公司书面许可，任何个人或组织不得：

・复制、转载、修改或再发布
・商业使用或二次分发
・用于训练其他AI或数据集

如需使用相关内容，请事先取得书面授权。
''',
      );
    default:
      return const LegalContent(
        title: 'Copyright',
        body: '''
All content provided on this website/system, including but not limited to
text, images, UI design, software code, databases, and AI-generated content,
is the property of the Company or respective rights holders.

Without prior written permission, users may not:

・Copy, reproduce, modify, or redistribute
・Use for commercial purposes
・Use for AI training or dataset creation

Please obtain written authorization before use.
''',
      );
  }
}
