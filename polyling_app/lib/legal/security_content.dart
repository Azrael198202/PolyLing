import 'legal_content.dart';

LegalContent securityContentFor(String lang) {
  switch (lang) {
    case 'ja':
      return const LegalContent(
        title: 'セキュリティ',
        body: '''
当社は以下の安全対策を実施しています：

・SSL/HTTPS暗号化通信
・データベースアクセス制御
・ログ監査
・権限管理
・クラウドセキュリティ対策

ただし、インターネット通信の完全な安全性は保証できません。
アカウント管理はユーザー自身の責任となります。
''',
      );
    case 'zh':
      return const LegalContent(
        title: '安全与数据保护',
        body: '''
我们采取合理的技术与管理措施保护数据安全：

・HTTPS/SSL加密通信
・数据库访问控制
・日志与审计管理
・权限分级管理
・云服务安全策略

但请注意：
互联网通信无法保证100%绝对安全。
用户应妥善保管账号与密码。
''',
      );
    default:
      return const LegalContent(
        title: 'Security Policy',
        body: '''
We implement reasonable security measures:

・SSL/HTTPS encryption
・Database access control
・Logging and monitoring
・Role-based access control
・Cloud security policies

However, no internet transmission is 100% secure.
Users are responsible for safeguarding their account credentials.
''',
      );
  }
}
