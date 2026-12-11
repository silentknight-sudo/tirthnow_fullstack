import 'dart:async';

import 'package:elevenlabs_agents/elevenlabs_agents.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/ai_repository.dart';

/// Live voice call with the TirthNow guide (ElevenLabs agent): full duplex,
/// the pilgrim can interrupt at any time. The API hands out a short-lived
/// token; the ElevenLabs key never reaches the app.
class GuideCallScreen extends ConsumerStatefulWidget {
  const GuideCallScreen({super.key});

  @override
  ConsumerState<GuideCallScreen> createState() => _GuideCallScreenState();
}

class _GuideCallScreenState extends ConsumerState<GuideCallScreen>
    with SingleTickerProviderStateMixin {
  final _lines = <({bool user, String text})>[];
  final _scroll = ScrollController();
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);
  bool _starting = false;

  late final ConversationClient _client = ConversationClient(
    callbacks: ConversationCallbacks(
      onMessage: ({required message, required source}) {
        if (!mounted || message.trim().isEmpty) return;
        setState(() => _lines.add((user: source == Role.user, text: message.trim())));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            unawaited(
              _scroll.animateTo(
                _scroll.position.maxScrollExtent,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
              ),
            );
          }
        });
      },
      onError: (message, [_]) {
        if (mounted) showSnack(context, context.l10n.guideCallFailed);
      },
    ),
  )..addListener(_changed);

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    if (_starting || _client.status != ConversationStatus.disconnected) return;
    setState(() => _starting = true);
    try {
      final recorder = AudioRecorder();
      final allowed = await recorder.hasPermission();
      await recorder.dispose();
      if (!allowed) {
        if (mounted) showSnack(context, context.l10n.micPermission);
        return;
      }
      final session = await ref.read(aiRepositoryProvider).agentSession();
      await _client.startSession(conversationToken: session.token);
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _end() async {
    if (_client.status != ConversationStatus.disconnected) await _client.endSession();
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _client
      ..removeListener(_changed)
      ..dispose();
    _pulse.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = _client.status;
    final live = status == ConversationStatus.connected;
    final label = _starting || status == ConversationStatus.connecting
        ? l.guideCallConnecting
        : live
        ? (_client.isSpeaking ? l.guideCallSpeaking : l.guideCallListening)
        : l.guideCallHint;
    return PopScope(
      onPopInvokedWithResult: (_, _) {
        if (_client.status != ConversationStatus.disconnected) unawaited(_client.endSession());
      },
      child: Scaffold(
        backgroundColor: TnColors.navy,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          title: Text(l.guideCallTitle),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) {
                  final t = live && _client.isSpeaking ? _pulse.value : 0.0;
                  return Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: TnColors.accent.withValues(alpha: 0.35 + 0.4 * t),
                          blurRadius: 24 + 30 * t,
                          spreadRadius: 4 + 10 * t,
                        ),
                      ],
                    ),
                    child: child,
                  );
                },
                child: Image.asset('assets/images/logo.png', height: 90),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _lines.length,
                  itemBuilder: (_, i) {
                    final m = _lines[i];
                    return Align(
                      alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: m.user
                              ? TnColors.accent.withValues(alpha: 0.9)
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(m.text, style: const TextStyle(color: Colors.white)),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (live)
                      _RoundButton(
                        icon: _client.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                        label: _client.isMuted ? l.guideCallUnmute : l.guideCallMute,
                        color: Colors.white24,
                        onTap: () => unawaited(_client.toggleMute()),
                      ),
                    if (!live && !_starting && status == ConversationStatus.disconnected)
                      _RoundButton(
                        icon: Icons.call_rounded,
                        label: l.guideCallStart,
                        color: Colors.green,
                        onTap: () => unawaited(_start()),
                      ),
                    _RoundButton(
                      icon: Icons.call_end_rounded,
                      label: l.guideCallEnd,
                      color: Colors.red,
                      onTap: () => unawaited(_end()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ],
  );
}
