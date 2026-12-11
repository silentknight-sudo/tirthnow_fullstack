import 'dart:async';

import 'package:elevenlabs_agents/elevenlabs_agents.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';

import '../../../core/api/api_exception.dart';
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
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  /// The agent greets first. If it never says anything, the call did not really start
  /// (e.g. the voice service is out of credits) even though the audio room connected.
  Timer? _watchdog;
  bool _agentHeard = false;

  late final ConversationClient _client = ConversationClient(
    callbacks: ConversationCallbacks(
      onMessage: ({required message, required source}) {
        if (source != Role.user) _agentHeard = true;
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
        if (mounted) showSnack(context, '${context.l10n.guideCallFailed} ($message)');
      },
    ),
  )..addListener(_changed);

  void _changed() {
    if (!mounted) return;
    final live = _client.status == ConversationStatus.connected;
    if (_client.isSpeaking) _agentHeard = true;
    if (live && _watchdog == null && !_agentHeard) {
      _watchdog = Timer(const Duration(seconds: 10), _noAgent);
    }
    if (live && _ticker == null) {
      final started = DateTime.now();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed = DateTime.now().difference(started));
      });
    } else if (!live && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
    setState(() {});
  }

  Future<void> _noAgent() async {
    if (!mounted || _agentHeard) return;
    if (_client.status != ConversationStatus.disconnected) await _client.endSession();
    if (!mounted) return;
    showSnack(context, context.l10n.guideCallUnavailable);
    context.pop();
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
    } on ApiException catch (e) {
      if (mounted) showSnack(context, '${context.l10n.guideCallFailed} (${e.code})');
    } on Object catch (e) {
      debugPrint('voice call start failed: $e');
      final why = e.toString().split('\n').first;
      if (mounted) {
        showSnack(
          context,
          '${context.l10n.guideCallFailed} (${why.length > 80 ? why.substring(0, 80) : why})',
        );
      }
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
    _ticker?.cancel();
    _watchdog?.cancel();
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
    final speaking = live && _client.isSpeaking;
    final muted = live && _client.isMuted;
    final connecting = _starting || status == ConversationStatus.connecting;
    final mins = _elapsed.inMinutes.toString().padLeft(2, '0');
    final secs = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return PopScope(
      onPopInvokedWithResult: (_, _) {
        if (_client.status != ConversationStatus.disconnected) unawaited(_client.endSession());
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1630),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.55),
              radius: 1.1,
              colors: [Color(0xFF2A3F7A), TnColors.navy, Color(0xFF0B1630)],
              stops: [0, 0.45, 1],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header: back, name and call state.
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                        color: Colors.white,
                        onPressed: () => unawaited(_end()),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l.guideCallName,
                              style: const TextStyle(
                                fontFamily: 'Cormorant',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (live) ...[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4ADE80),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  live ? '${l.guideCallLive} · $mins:$secs' : l.guideCallTitle,
                                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                // Orb: rings breathe while the guide speaks.
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, child) {
                    final t = speaking ? _pulse.value : (live ? 0.25 * _pulse.value : 0.0);
                    final ring = speaking ? TnColors.accent : Colors.white;
                    return SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          for (final (i, size) in [(0, 250.0), (1, 210.0), (2, 172.0)])
                            Container(
                              width: size - 18 * (1 - t) * (3 - i),
                              height: size - 18 * (1 - t) * (3 - i),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ring.withValues(alpha: 0.04 + 0.05 * i + 0.06 * t),
                                border: Border.all(color: ring.withValues(alpha: 0.10 + 0.08 * i)),
                              ),
                            ),
                          child!,
                        ],
                      ),
                    );
                  },
                  child: Container(
                    width: 136,
                    height: 136,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: TnColors.accent.withValues(alpha: 0.45),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.asset('assets/images/logo.png'),
                  ),
                ),
                const SizedBox(height: 22),
                // Status pill.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey(label),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (connecting)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        else
                          Icon(
                            speaking
                                ? Icons.graphic_eq_rounded
                                : live
                                ? Icons.mic_rounded
                                : Icons.auto_awesome_rounded,
                            size: 16,
                            color: speaking ? TnColors.accent : Colors.white,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          connecting
                              ? l.guideCallConnecting
                              : live
                              ? label
                              : l.guideCallReady,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Transcript, or ideas to ask before the first words.
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: _lines.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(18),
                            children: [
                              Text(
                                l.guideCallHint,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l.guideCallTry,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final q in [l.guideCallQ1, l.guideCallQ2, l.guideCallQ3])
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: TnColors.accent.withValues(alpha: 0.6),
                                        ),
                                      ),
                                      child: Text(
                                        '“$q”',
                                        style: const TextStyle(color: Colors.white, fontSize: 13),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          )
                        : ShaderMask(
                            shaderCallback: (r) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.white],
                              stops: [0, 0.12],
                            ).createShader(r),
                            blendMode: BlendMode.dstIn,
                            child: ListView.builder(
                              controller: _scroll,
                              padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                              itemCount: _lines.length,
                              itemBuilder: (_, i) {
                                final m = _lines[i];
                                return Align(
                                  alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    constraints: BoxConstraints(
                                      maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                                    ),
                                    decoration: BoxDecoration(
                                      color: m.user
                                          ? TnColors.accent
                                          : Colors.white.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(18),
                                        topRight: const Radius.circular(18),
                                        bottomLeft: Radius.circular(m.user ? 18 : 4),
                                        bottomRight: Radius.circular(m.user ? 4 : 18),
                                      ),
                                    ),
                                    child: Text(
                                      m.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ),
                // Controls.
                Container(
                  margin: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _RoundButton(
                        icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                        label: muted ? l.guideCallUnmute : l.guideCallMute,
                        color: muted ? Colors.white : Colors.white24,
                        iconColor: muted ? TnColors.navy : Colors.white,
                        onTap: live ? () => unawaited(_client.toggleMute()) : null,
                      ),
                      if (live || connecting)
                        _RoundButton(
                          icon: Icons.call_end_rounded,
                          label: l.guideCallEnd,
                          color: const Color(0xFFE5484D),
                          big: true,
                          onTap: () => unawaited(_end()),
                        )
                      else
                        _RoundButton(
                          icon: Icons.call_rounded,
                          label: l.guideCallStart,
                          color: const Color(0xFF22C55E),
                          big: true,
                          onTap: () => unawaited(_start()),
                        ),
                    ],
                  ),
                ),
              ],
            ),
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
    this.iconColor = Colors.white,
    this.big = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final bool big;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.4 : 1,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          elevation: big ? 6 : 0,
          shadowColor: color,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(big ? 20 : 14),
              child: Icon(icon, color: iconColor, size: big ? 32 : 24),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    ),
  );
}
