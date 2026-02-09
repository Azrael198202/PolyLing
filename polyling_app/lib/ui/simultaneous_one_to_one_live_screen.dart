import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:polyling_app/models/language.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/simultaneous_one_to_one_screen.dart';
import 'package:polyling_app/ui/widgets/gradient_scaffold.dart';

class SimultaneousOneToOneLiveScreen extends StatefulWidget {
  const SimultaneousOneToOneLiveScreen({
    super.key,
    required this.languageA,
    required this.languageB,
    required this.layout,
  });

  final Language languageA;
  final Language languageB;
  final OneToOneLayout layout;

  @override
  State<SimultaneousOneToOneLiveScreen> createState() =>
      _SimultaneousOneToOneLiveScreenState();
}

class _SimultaneousOneToOneLiveScreenState
    extends State<SimultaneousOneToOneLiveScreen> {
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      fromLeft: true,
      primary: 'Hello.',
      secondary: 'Sample translation',
      time: '8:34',
    ),
  ];
  String _partialTop = '';
  String _partialBottom = '';
  final List<String> _topLines = [];
  final List<String> _bottomLines = [];
  bool _isSwapped = false;
  bool _autoActive = false;
  bool _autoInProgress = false;
  AppState? _appState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _appState = AppStateScope.of(context);
      _autoActive = true;
      _startAutoListening();
    });
  }

  @override
  void dispose() {
    _autoActive = false;
    _appState?.stopListening();
    super.dispose();
  }

  void _startAutoListening() {
    if (!_autoActive || _autoInProgress) {
      return;
    }
    final appState = _appState;
    if (appState == null) {
      return;
    }
    _autoInProgress = true;
    if (widget.layout == OneToOneLayout.chat) {
      _listenForSpeaker(
        appState: appState,
        fromLeft: true,
        autoLoop: true,
      );
    } else {
      _listenForSplit(
        appState: appState,
        isTop: false,
        autoLoop: true,
      );
    }
  }

  void _toggleListening() {
    final appState = _appState ?? AppStateScope.of(context);
    if (appState.isListening) {
      _autoActive = false;
      _autoInProgress = false;
      appState.stopListening();
      return;
    }
    _autoActive = true;
    _startAutoListening();
  }

  Future<void> _listenForSpeaker({
    required AppState appState,
    required bool fromLeft,
    bool autoLoop = false,
  }) async {
    await appState.startListeningForSegment(
      onFinal: (text) async {
        if (!mounted) return;
        setState(() {
          if (fromLeft) {
            _partialBottom = '';
          } else {
            _partialTop = '';
          }
        });
        final target = fromLeft ? widget.languageB : widget.languageA;
        final translated = await appState.translateForTarget(text, target);
        if (!mounted) return;
        setState(() {
          if (fromLeft) {
            _bottomLines.add(text);
            _topLines.add(translated);
          } else {
            _topLines.add(text);
            _bottomLines.add(translated);
          }
          _messages.add(
            _ChatMessage(
              fromLeft: fromLeft,
              primary: translated,
              secondary: text,
              time: _timeLabel(DateTime.now()),
            ),
          );
        });
        if (autoLoop && _autoActive) {
          _autoInProgress = false;
          _startAutoListening();
        } else {
          _autoInProgress = false;
        }
      },
      onPartial: (text) {
        if (!mounted) return;
        setState(() {
          if (fromLeft) {
            _partialBottom = text;
          } else {
            _partialTop = text;
          }
        });
      },
    );
  }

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
            Expanded(
              child: widget.layout == OneToOneLayout.chat
                  ? _buildChatLayout(context)
                  : _buildSplitLayout(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return const SizedBox.shrink();
  }

  Widget _buildChatLayout(BuildContext context) {
    final appState = AppStateScope.of(context);
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.96),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ListView.separated(
              itemCount: _messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _messages[index].build(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildListeningIndicator(appState, tappable: true),
      ],
    );
  }

  Widget _buildSplitLayout(BuildContext context) {
    final appState = AppStateScope.of(context);
    final topLanguage = _isSwapped ? widget.languageA : widget.languageB;
    final bottomLanguage = _isSwapped ? widget.languageB : widget.languageA;
    return Column(
      children: [
        const SizedBox(height: 8),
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
              child: Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 12),
                child: Transform.rotate(
                  angle: math.pi,
                  alignment: Alignment.center,
                  child: SingleChildScrollView(
                    child: _buildCardContent(
                      context,
                      title: topLanguage.name,
                      primaryLines: _topLines,
                      secondary: _partialTop,
                      alignEnd: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildMiddleControls(context),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                child: _buildCardContent(
                  context,
                  title: bottomLanguage.name,
                  primaryLines: _bottomLines,
                  secondary: _partialBottom,
                  alignEnd: false,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildListeningIndicator(appState, tappable: true),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMiddleControls(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            setState(() {
              _isSwapped = !_isSwapped;
              final tempLines = List<String>.from(_topLines);
              _topLines
                ..clear()
                ..addAll(_bottomLines);
              _bottomLines
                ..clear()
                ..addAll(tempLines);
              final tempPartial = _partialTop;
              _partialTop = _partialBottom;
              _partialBottom = tempPartial;
            });
          },
          icon: const Icon(Icons.swap_vert, color: Colors.white),
        ),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _buildListeningIndicator(
    AppState appState, {
    bool tappable = false,
  }) {
    final icon = appState.isListening ? Icons.stop_rounded : Icons.mic_rounded;
    final color =
        appState.isListening ? const Color(0xFFEF4444) : const Color(0xFF2B5BFF);
    final box = Container(
      height: 56,
      width: 56,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 18,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white),
    );
    if (!tappable) {
      return box;
    }
    return GestureDetector(
      onTap: _toggleListening,
      child: box,
    );
  }

  Widget _roundMicButton({
    required VoidCallback onPressed,
    required bool isListening,
  }) {
    return Container(
      height: 56,
      width: 56,
      decoration: BoxDecoration(
        color: isListening ? const Color(0xFFEF4444) : const Color(0xFF2B5BFF),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (isListening
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF2B5BFF))
                .withOpacity(0.35),
            blurRadius: 18,
            spreadRadius: 4,
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          isListening ? Icons.stop_rounded : Icons.mic_rounded,
          color: Colors.white,
        ),
      ),
    );
  }

  String _timeLabel(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildCardContent(
    BuildContext context, {
    required String title,
    required List<String> primaryLines,
    required String secondary,
    required bool alignEnd,
  }) {
    final crossAxis =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxis,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF1A3C88),
                fontWeight: FontWeight.w700,
              ),
        ),
      if (primaryLines.isNotEmpty) ...[
        const SizedBox(height: 8),
        for (final line in primaryLines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              line,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF1A3C88),
                  ),
              textAlign: alignEnd ? TextAlign.right : TextAlign.left,
            ),
          ),
      ],
        if (secondary.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            secondary,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF1A3C88),
                ),
            textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          ),
        ],
      ],
    );
  }

  Future<void> _listenForSplit({
    required AppState appState,
    required bool isTop,
    bool autoLoop = false,
  }) async {
    final topLanguage = _isSwapped ? widget.languageA : widget.languageB;
    final bottomLanguage = _isSwapped ? widget.languageB : widget.languageA;
    final target = isTop ? bottomLanguage : topLanguage;
    await appState.startListeningForSegment(
      onFinal: (text) async {
        if (!mounted) return;
        setState(() {
          if (isTop) {
            _partialTop = '';
          } else {
            _partialBottom = '';
          }
        });
        final translated = await appState.translateForTarget(text, target);
        if (!mounted) return;
        setState(() {
          if (isTop) {
            _topLines.add(text);
            _bottomLines.add(translated);
          } else {
            _bottomLines.add(text);
            _topLines.add(translated);
          }
        });
        if (autoLoop && _autoActive) {
          _autoInProgress = false;
          _startAutoListening();
        } else {
          _autoInProgress = false;
        }
      },
      onPartial: (text) {
        if (!mounted) return;
        setState(() {
          if (isTop) {
            _partialTop = text;
          } else {
            _partialBottom = text;
          }
        });
      },
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.fromLeft,
    required this.primary,
    required this.secondary,
    required this.time,
  });

  final bool fromLeft;
  final String primary;
  final String secondary;
  final String time;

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
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment:
              fromLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              primary,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              secondary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
