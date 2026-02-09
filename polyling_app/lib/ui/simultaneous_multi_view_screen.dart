import 'package:flutter/material.dart';
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';

class SimultaneousMultiViewScreen extends StatefulWidget {
  const SimultaneousMultiViewScreen({
    super.key,
    required this.target,
  });

  final Language target;

  @override
  State<SimultaneousMultiViewScreen> createState() =>
      _SimultaneousMultiViewScreenState();
}

class _SimultaneousMultiViewScreenState
    extends State<SimultaneousMultiViewScreen> {
  final List<_LiveSegment> _segments = [];
  String _partial = '';

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            Text(
              'Target: ${widget.target.name}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.96),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _segments.isEmpty && _partial.isEmpty
                    ? Text(
                        'Waiting for live transcription...',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF1A3C88),
                              height: 1.5,
                            ),
                      )
                    : ListView.separated(
                        itemCount: _segments.length + (_partial.isEmpty ? 0 : 1),
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index >= _segments.length) {
                            return Text(
                              _partial,
                              style:
                                  Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: const Color(0xFF1A3C88),
                                        height: 1.5,
                                      ),
                            );
                          }
                          final segment = _segments[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                segment.text,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: const Color(0xFF1A3C88),
                                      height: 1.5,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                segment.timeLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: Colors.black45),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            _buildMicButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          'Live view',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Widget _buildMicButton(BuildContext context) {
    final appState = AppStateScope.of(context);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          if (appState.isListening) {
            await appState.stopListening();
            return;
          }
          await _startListening(context, appState);
        },
        icon: Icon(
          appState.isListening ? Icons.stop_rounded : Icons.mic_rounded,
        ),
        label: Text(appState.isListening ? 'Stop' : 'Tap to listen'),
      ),
    );
  }

  Future<void> _startListening(
    BuildContext context,
    AppState appState,
  ) async {
    await appState.startListeningForSegment(
      onFinal: (text) async {
        if (!mounted) return;
        setState(() => _partial = '');
        final translated =
            await appState.translateForTarget(text, widget.target);
        if (!mounted) return;
        setState(() {
          _segments.add(_LiveSegment(
            text: translated,
            timeLabel: _timeLabel(DateTime.now()),
          ));
        });
      },
      onPartial: (text) {
        if (!mounted) return;
        setState(() => _partial = text);
      },
    );
  }

  String _timeLabel(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _LiveSegment {
  const _LiveSegment({
    required this.text,
    required this.timeLabel,
  });

  final String text;
  final String timeLabel;
}
