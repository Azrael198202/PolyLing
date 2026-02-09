import 'legal_content.dart';

LegalContent privacyContentFor(String lang) {
  switch (lang) {
    case 'ja':
      return const LegalContent(
        title: 'プライバシー',
        body: '''
当社はユーザーの個人情報保護を重視しています。
本サービス利用時、以下の情報を取得する場合があります：

・基本情報（氏名、メール、アカウント等）
・利用ログ、操作履歴
・端末・IP情報
・ユーザー入力データ

利用目的：

・サービス提供・改善
・本人確認・セキュリティ
・サポート対応
・法令遵守

法令に基づく場合を除き、ユーザーの同意なく第三者へ販売することはありません。
''',
      );
    case 'zh':
      return const LegalContent(
        title: '隐私政策',
        body: '''
我们重视用户的个人信息保护。
在使用本系统时，可能会收集以下信息：

・基本信息（姓名、邮箱、账号等）
・使用记录（访问日志、操作记录）
・设备信息（IP地址、浏览器、OS）
・用户主动输入的数据

信息用途：

・提供与优化服务
・身份认证与安全管理
・客户支持与通知
・法律法规要求

我们不会在未经用户同意的情况下向第三方出售个人信息。
但在以下情况除外：

・法律要求
・用户同意
・服务必要的委托合作方（云服务等）
''',
      );
    default:
      return const LegalContent(
        title: 'Privacy Policy',
        body: '''
We respect and protect users’ personal information.
The following data may be collected:

・Basic information (name, email, account)
・Usage logs and activity history
・Device and IP information
・User-submitted content

Purpose of use:

・Service provision and improvement
・Authentication and security
・Customer support
・Legal compliance

We do not sell personal data to third parties without user consent,
except where required by law or necessary for service operation.
''',
      );
  }
}
