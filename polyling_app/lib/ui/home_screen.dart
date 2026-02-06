import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/ui/widgets/translation_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F1E3A), Color(0xFF1A3C88)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 16),
                    _buildModeSelector(context),
                    const SizedBox(height: 16),
                    if (widget.appState.inputMode == InputMode.text)
                      _buildTextInput(context)
                    else if (widget.appState.inputMode == InputMode.voice)
                      _buildVoicePlaceholder(context)
                    else
                      _buildDocumentPlaceholder(context),
                    const SizedBox(height: 20),
                    _buildLanguageSelection(context),
                    const SizedBox(height: 12),
                    _buildResults(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PolyLing',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Detect language and compare translations side by side.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withOpacity(0.75),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector(BuildContext context) {
    return SegmentedButton<InputMode>(
      segments: const [
        ButtonSegment(value: InputMode.text, label: Text('Text')),
        ButtonSegment(value: InputMode.voice, label: Text('Voice')),
        ButtonSegment(value: InputMode.document, label: Text('Document')),
      ],
      selected: {widget.appState.inputMode},
      onSelectionChanged: (value) {
        widget.appState.setInputMode(value.first);
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFFFF7A2E);
          }
          return Colors.white.withOpacity(0.12);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.white70;
        }),
      ),
    );
  }

  Widget _buildTextInput(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFFFF7A2E)),
              const SizedBox(width: 8),
              Text(
                'Auto detect & translate',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            minLines: 3,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Type or paste text here...',
              filled: true,
              fillColor: const Color(0xFFF5F6FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.mic_none_rounded),
                onPressed: () {
                  _showComingSoon(context, 'Voice input');
                },
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A2E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: widget.appState.isLoading
                    ? null
                    : () => widget.appState.translateText(_textController.text),
                child: widget.appState.isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Translate'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.appState.detectedSource != null)
            Text(
              'Detected: ${widget.appState.detectedSource!.name}',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
        ],
      ),
    );
  }

  Widget _buildVoicePlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq, color: Color(0xFF2B5BFF)),
              const SizedBox(width: 8),
              Text(
                'Voice translate',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Icon(Icons.multitrack_audio_rounded, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tap to start recording. Real-time interpretation coming soon.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => _showComingSoon(context, 'Voice translate'),
              icon: const Icon(Icons.mic_rounded),
              label: const Text('Start'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: Color(0xFF2B5BFF)),
              const SizedBox(width: 8),
              Text(
                'Document translate',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Import PDF or Word files for batch translation.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _showComingSoon(context, 'Document import'),
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Import document'),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target languages',
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...widget.appState.selectedTargets.map(
              (language) => InputChip(
                label: Text(language.name),
                onDeleted: language == widget.appState.defaultTarget
                    ? null
                    : () => widget.appState.removeTarget(language),
              ),
            ),
            ActionChip(
              label: const Text('Add'),
              avatar: const Icon(Icons.add, size: 18),
              onPressed: () => _showLanguagePicker(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.appState.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (widget.appState.results.isEmpty) {
      return Text(
        'No translations yet. Enter text and tap translate.',
        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width > 900 ? 3 : width > 600 ? 2 : 1;
        return GridView.count(
          shrinkWrap: true,
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final result in widget.appState.results)
              TranslationCard(result: result),
          ],
        );
      },
    );
  }

  Future<void> _showLanguagePicker(BuildContext context) async {
    if (!widget.appState.canAddMoreTargets()) {
      _showLoginRequired(context);
      return;
    }
    final selected = await showModalBottomSheet<Language>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final available = widget.appState.availableTargets;
        return ListView.separated(
          itemCount: available.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final language = available[index];
            return ListTile(
              title: Text(language.name),
              onTap: () => Navigator.pop(context, language),
            );
          },
        );
      },
    );
    if (selected != null) {
      widget.appState.addTarget(selected);
    }
  }

  void _showLoginRequired(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login required'),
        content: const Text(
          'Free users can add up to 4 target languages. Log in to unlock more.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Log in'),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming soon'),
        content: Text('$feature will be available in the next version.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
