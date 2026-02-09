import 'package:flutter/material.dart';
import 'package:polyling_app/legal/legal_content.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/legal_screen.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCard(
                      context,
                      title: 'Account',
                      items: const [
                        'Profile',
                        'Language preferences',
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCard(
                      context,
                      title: 'Legal',
                      items: const [
                        'Copyright',
                        'Privacy Policy',
                        'Security Policy',
                      ],
                      onItemTap: (item) {
                        final locale = Localizations.localeOf(context);
                        final type = _legalTypeFor(item);
                        final content = getLegalContent(type, locale);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LegalScreen(
                              title: content.title,
                              body: content.body,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildDevPayCard(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    void Function(String item)? onItemTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item),
              trailing: const Icon(Icons.chevron_right),
              onTap: onItemTap == null ? null : () => onItemTap(item),
            ),
        ],
      ),
    );
  }

  LegalType _legalTypeFor(String title) {
    if (title == 'Privacy Policy') {
      return LegalType.privacy;
    }
    if (title == 'Security Policy') {
      return LegalType.security;
    }
    return LegalType.copyright;
  }

  Widget _buildDevPayCard(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment (Dev)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            appState.isProUser ? 'Status: Paid' : 'Status: Not paid',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => appState.setProUser(true),
                  child: const Text('Mock pay'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => appState.setProUser(false),
                  child: const Text('Reset pay'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
