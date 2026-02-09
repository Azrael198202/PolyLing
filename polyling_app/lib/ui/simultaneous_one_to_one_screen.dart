import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/simultaneous_one_to_one_live_screen.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';

enum OneToOneLayout { chat, split }

class SimultaneousOneToOneScreen extends StatefulWidget {
  const SimultaneousOneToOneScreen({super.key});

  @override
  State<SimultaneousOneToOneScreen> createState() =>
      _SimultaneousOneToOneScreenState();
}

class _SimultaneousOneToOneScreenState
    extends State<SimultaneousOneToOneScreen> {
  Language? _languageA;
  Language? _languageB;
  OneToOneLayout _layout = OneToOneLayout.chat;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    _languageA ??= appState.defaultTarget;
    _languageB ??= appState.supportedLanguages
        .firstWhere((language) => language != _languageA);
    return GradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, '1-to-1 interpretation'),
            const SizedBox(height: 12),
            _buildLanguageRow(context, appState.supportedLanguages),
            const SizedBox(height: 12),
            _buildLayoutPicker(context),
            const SizedBox(height: 16),
            Expanded(child: _buildPreview(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String title) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Widget _buildLanguageRow(BuildContext context, List<Language> languages) {
    return Row(
      children: [
        Expanded(
          child: _buildLanguageTile(
            context,
            label: 'Language A',
            value: _languageA,
            onTap: () => _showLanguagePicker(
              context,
              languages,
              (language) => setState(() => _languageA = language),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildLanguageTile(
            context,
            label: 'Language B',
            value: _languageB,
            onTap: () => _showLanguagePicker(
              context,
              languages,
              (language) => setState(() => _languageB = language),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageTile(
    BuildContext context, {
    required String label,
    required Language? value,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value?.name ?? 'Select',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const Icon(Icons.swap_vert, color: Color(0xFF1A3C88)),
          ],
        ),
      ),
    );
  }

  Widget _buildLayoutPicker(BuildContext context) {
    return SegmentedButton<OneToOneLayout>(
      segments: const [
        ButtonSegment(
          value: OneToOneLayout.chat,
          label: Text('Chat'),
          icon: Icon(Icons.chat_bubble_outline),
        ),
        ButtonSegment(
          value: OneToOneLayout.split,
          label: Text('Split'),
          icon: Icon(Icons.view_agenda_outlined),
        ),
      ],
      selected: {_layout},
      onSelectionChanged: (value) {
        setState(() {
          _layout = value.first;
        });
      },
    );
  }

  Widget _buildPreview(BuildContext context) {
    if (_layout == OneToOneLayout.chat) {
      return _buildChatPreview(context);
    }
    return _buildSplitPreview(context);
  }

  Widget _buildChatPreview(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: const [
                _PreviewBubble(
                  fromLeft: true,
                  primary: 'How are you?',
                  secondary: '안녕? 잘 지내?',
                  time: '8:34',
                ),
                SizedBox(height: 12),
                _PreviewBubble(
                  fromLeft: false,
                  primary: 'I am very good! What about you?',
                  secondary: '나는 매우 좋다! 당신은?',
                  time: '8:49',
                ),
                SizedBox(height: 12),
                _PreviewBubble(
                  fromLeft: true,
                  primary: 'I feel very fine, thanks.',
                  secondary: '기분이 아주 좋아요, 감사합니다.',
                  time: '9:02',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: const Color(0xFF2B5BFF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2B5BFF).withOpacity(0.35),
                  blurRadius: 18,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(Icons.mic, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitPreview(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.96),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Align(
              alignment: Alignment.bottomRight,
              child: Transform.rotate(
                angle: 3.14159,
                child: Text(
                  _languageB?.name ?? 'Language B',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF1A3C88),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.96),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                _languageA?.name ?? 'Language A',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF1A3C88),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SimultaneousOneToOneLiveScreen(
                    languageA: _languageA!,
                    languageB: _languageB!,
                    layout: _layout,
                  ),
                ),
              );
            },
            child: const Text('Start'),
          ),
        ),
      ],
    );
  }

  Future<void> _showLanguagePicker(
    BuildContext context,
    List<Language> languages,
    ValueChanged<Language> onSelected,
  ) async {
    final selected = await showModalBottomSheet<Language>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListView.separated(
          itemCount: languages.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final language = languages[index];
            return ListTile(
              title: Text(language.name),
              onTap: () => Navigator.pop(context, language),
            );
          },
        );
      },
    );
    if (selected != null) {
      onSelected(selected);
    }
  }
}

class _PreviewBubble extends StatelessWidget {
  const _PreviewBubble({
    required this.fromLeft,
    required this.primary,
    required this.secondary,
    required this.time,
  });

  final bool fromLeft;
  final String primary;
  final String secondary;
  final String time;

  @override
  Widget build(BuildContext context) {
    final bubbleColor =
        fromLeft ? const Color(0xFFEAF2FF) : const Color(0xFF2B5BFF);
    final textColor = fromLeft ? const Color(0xFF1A3C88) : Colors.white;
    final align = fromLeft ? Alignment.centerLeft : Alignment.centerRight;
    return Align(
      alignment: align,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment:
              fromLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              primary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              secondary,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: textColor.withOpacity(0.85),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              time,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: textColor.withOpacity(0.7),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
