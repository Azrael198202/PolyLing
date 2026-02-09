import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/simultaneous_multi_view_screen.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';

class SimultaneousMultiScreen extends StatefulWidget {
  const SimultaneousMultiScreen({super.key});

  @override
  State<SimultaneousMultiScreen> createState() =>
      _SimultaneousMultiScreenState();
}

class _SimultaneousMultiScreenState extends State<SimultaneousMultiScreen> {
  Language? _targetLanguage;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    _targetLanguage ??= appState.defaultTarget;
    return GradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, 'Multi-language receive'),
            const SizedBox(height: 16),
            Text(
              'Translate all incoming speech to a single target language.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            _buildTargetPicker(context, appState.supportedLanguages),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final target = _targetLanguage ?? appState.defaultTarget;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SimultaneousMultiViewScreen(target: target),
                    ),
                  );
                },
                child: const Text('Start'),
              ),
            ),
            const Expanded(child: SizedBox.shrink()),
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

  Widget _buildTargetPicker(BuildContext context, List<Language> languages) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag, color: Color(0xFF1A3C88)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _targetLanguage?.name ?? 'Choose target language',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TextButton(
            onPressed: () => _showLanguagePicker(context, languages),
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLanguagePicker(
    BuildContext context,
    List<Language> languages,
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
      setState(() {
        _targetLanguage = selected;
      });
    }
  }
}
