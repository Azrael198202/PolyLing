import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';
import 'package:polyling_app/ui/widgets/translation_card.dart';

class TextScreen extends StatefulWidget {
  const TextScreen({super.key});

  @override
  State<TextScreen> createState() => _TextScreenState();
}

class _TextScreenState extends State<TextScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        appState.ensureLocale(Localizations.localeOf(context));
        if (_textController.text != appState.inputText) {
          _textController.text = appState.inputText;
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: _textController.text.length),
          );
        }
        return GradientScaffold(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, 'Text translate'),
                const SizedBox(height: 16),
                _buildTextInput(context, appState),
                const SizedBox(height: 20),
                _buildLanguageSelection(context, appState),
                const SizedBox(height: 12),
                Expanded(child: _buildResults(context, appState)),
              ],
            ),
          ),
        );
      },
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

  Widget _buildTextInput(BuildContext context, AppState appState) {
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
            onChanged: appState.setInputText,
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
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A2E),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: appState.isLoading
                  ? null
                  : () {
                      appState.setInputText(_textController.text);
                      if (appState.selectedTargets.isEmpty) {
                        _showSelectLanguageAlert(context);
                        return;
                      }
                      appState.translateText(_textController.text);
                    },
              child: appState.isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Translate'),
            ),
          ),
          const SizedBox(height: 8),
          if (appState.detectedSource != null)
            Text(
              'Detected: ${appState.detectedSource!.name}',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelection(BuildContext context, AppState appState) {
    final theme = Theme.of(context);
    final visibleTargets = appState.selectedTargets
        .where((language) => language != appState.defaultTarget)
        .toList();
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
            ...visibleTargets.map(
              (language) => InputChip(
                label: Text(language.name),
                onDeleted: language == appState.defaultTarget
                    ? null
                    : () => appState.removeTarget(language),
              ),
            ),
            ActionChip(
              label: const Text('Add'),
              avatar: const Icon(Icons.add, size: 18),
              onPressed: () => _showLanguagePicker(context, appState),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context, AppState appState) {
    final theme = Theme.of(context);
    if (appState.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (appState.errorMessage != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
          ),
          child: Text(
            'Translation failed. ${appState.errorMessage}',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
        ),
      );
    }
    if (appState.results.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Text(
          'No translations yet. Enter text and tap translate.',
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width > 900 ? 3 : width > 600 ? 2 : 1;
        final spacing = 12.0;
        final totalSpacing = spacing * (columns - 1);
        final cardWidth = (width - totalSpacing) / columns;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final result in appState.results)
                SizedBox(
                  width: cardWidth,
                  child: TranslationCard(result: result),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showLanguagePicker(BuildContext context, AppState appState) async {
    if (!appState.canAddMoreTargets()) {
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
        final available = appState.availableTargets;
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
      appState.addTarget(selected);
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

  void _showSelectLanguageAlert(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select a language'),
        content: const Text('Please choose at least one target language.'),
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
