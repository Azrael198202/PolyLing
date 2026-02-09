import 'dart:math';

import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';
import 'package:polyling_app/ui/widgets/translation_card.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _voiceController = TextEditingController();
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _voiceController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        appState.ensureLocale(Localizations.localeOf(context));
        if (_voiceController.text != appState.inputText) {
          _voiceController.text = appState.inputText;
          _voiceController.selection = TextSelection.fromPosition(
            TextPosition(offset: _voiceController.text.length),
          );
        }
        return GradientScaffold(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, 'Voice translate'),
                const SizedBox(height: 16),
                _buildVoiceCard(context, appState),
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

  Widget _buildVoiceCard(BuildContext context, AppState appState) {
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
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: appState.isListening
                  ? _buildVoiceWave()
                  : const Icon(Icons.multitrack_audio_rounded, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            readOnly: true,
            maxLines: 4,
            controller: _voiceController,
            decoration: InputDecoration(
              hintText: 'Your voice transcription will appear here.',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: appState.isLoading
                      ? null
                      : () {
                          if (appState.selectedTargets.isEmpty) {
                            _showSelectLanguageAlert(context);
                            return;
                          }
                          appState.translateText(appState.inputText);
                        },
                  child: const Text('Translate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onLongPressStart: (_) async {
                    final available = await appState.checkSpeechAvailable();
                    if (!available && context.mounted) {
                      _showMicUnavailable(context);
                      return;
                    }
                    await appState.startListening();
                  },
                  onLongPressEnd: (_) async {
                    await appState.stopListening();
                  },
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: Icon(
                      appState.isListening
                          ? Icons.stop_circle
                          : Icons.mic_rounded,
                    ),
                    label: Text(
                      appState.isListening ? 'Listening' : 'Hold to talk',
                    ),
                  ),
                ),
              ),
            ],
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
          'No translations yet. Speak and tap translate.',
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

  Widget _buildVoiceWave() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, _) {
        final t = _waveController.value;
        final bars = List<double>.generate(7, (index) {
          final phase = (index / 7) * pi;
          return 12 + (24 * (0.5 + 0.5 * sin(t + phase)));
        });
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final height in bars)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 6,
                  height: height,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B5BFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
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

  void _showMicUnavailable(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Microphone unavailable'),
        content: const Text(
          'Please enable microphone access for the emulator and your system.',
        ),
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
