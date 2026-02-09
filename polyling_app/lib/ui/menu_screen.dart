import 'package:flutter/material.dart';
import 'package:polyling_app/ui/document_screen.dart';
import 'package:polyling_app/ui/membership_screen.dart';
import 'package:polyling_app/ui/settings_screen.dart';
import 'package:polyling_app/ui/simultaneous_multi_screen.dart';
import 'package:polyling_app/ui/simultaneous_one_to_one_screen.dart';
import 'package:polyling_app/ui/text_screen.dart';
import 'package:polyling_app/ui/voice_screen.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';
import 'package:polyling_app/state/app_state_scope.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Choose a mode',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                  icon: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFF1A3C88)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _MenuCard(
                    title: 'Text',
                    icon: Icons.text_fields,
                    onTap: () => _push(context, const TextScreen()),
                  ),
                  _MenuCard(
                    title: 'Voice',
                    icon: Icons.mic_rounded,
                    onTap: () => _push(context, const VoiceScreen()),
                  ),
                  _MenuCard(
                    title: 'Document',
                    icon: Icons.description_outlined,
                    onTap: () => _pushPaid(
                      context,
                      const DocumentScreen(),
                    ),
                  ),
                  _MenuCard(
                    title: 'Multi receive',
                    icon: Icons.graphic_eq,
                    onTap: () => _pushPaid(
                      context,
                      const SimultaneousMultiScreen(),
                    ),
                  ),
                  _MenuCard(
                    title: '1-to-1 live',
                    icon: Icons.compare_arrows,
                    onTap: () => _pushPaid(
                      context,
                      const SimultaneousOneToOneScreen(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MembershipScreen()),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
              ),
              child: const Text('Membership'),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _pushPaid(BuildContext context, Widget screen) {
    final appState = AppStateScope.of(context);
    if (!appState.isProUser) {
      _showPaywall(context);
      return;
    }
    _push(context, screen);
  }

  void _showPaywall(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paid feature'),
        content: const Text(
          'This feature requires a paid account during development.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            child: const Text('Go to payment'),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: const Color(0xFF1A3C88)),
            const Spacer(),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
