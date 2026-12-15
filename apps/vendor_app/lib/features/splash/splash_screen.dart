import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';

/// True once the welcome has been on screen long enough (3.2 s, once per launch).
class SplashDone extends Notifier<bool> {
  @override
  bool build() => false;

  void finish() => state = true;
}

final splashDoneProvider = NotifierProvider<SplashDone, bool>(SplashDone.new);

/// Same welcome as the pilgrim app: logo pops in, petals fall on folded hands
/// and a gentle "Radhe Radhe" plays once per launch.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.playSound = true});

  final bool playSound;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();
  late final AnimationController _petals = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();
  AudioPlayer? _player;
  Timer? _hold;
  static bool _greeted = false;

  @override
  void initState() {
    super.initState();
    _hold = Timer(const Duration(milliseconds: 3200), () {
      if (mounted) ref.read(splashDoneProvider.notifier).finish();
    });
    if (_greeted || !widget.playSound) return;
    _greeted = true;
    Future<void>.delayed(const Duration(milliseconds: 100), () async {
      if (!mounted) return;
      try {
        final p = _player = AudioPlayer();
        await p.play(AssetSource('audio/radhe_welcome.mp3'));
      } on Object {
        // Sound is a nicety; the splash works without it.
      }
    });
  }

  @override
  void dispose() {
    _hold?.cancel();
    _c.dispose();
    _petals.dispose();
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scale = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.7, curve: Curves.elasticOut),
    );
    final fade = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    final tag = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.45, 1, curve: Curves.easeOut),
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFBF4), Color(0xFFFFE7C2), Color(0xFFF7B267)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 56),
                FadeTransition(
                  opacity: fade,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.6, end: 1).animate(scale),
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) => DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: TnColors.saffron.withValues(alpha: 0.35 * fade.value),
                              blurRadius: 60,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                      child: Image.asset(
                        'assets/images/logo_full.png',
                        height: 170,
                        semanticLabel: 'TirthNow',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: tag,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(tag),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: TnColors.navy,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            l.splashPartnerBadge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '— सेवा ही धर्म —',
                          style: TextStyle(
                            color: TnColors.navy,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                FadeTransition(
                  opacity: tag,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.4, end: 1).animate(
                      CurvedAnimation(
                        parent: _c,
                        curve: const Interval(0.4, 1, curve: Curves.elasticOut),
                      ),
                    ),
                    child: ShaderMask(
                      shaderCallback: (r) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white, Colors.white, Colors.transparent],
                        stops: [0, 0.7, 1],
                      ).createShader(r),
                      blendMode: BlendMode.dstIn,
                      child: SizedBox(
                        height: 190,
                        width: 300,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Image.asset(
                              'assets/images/pranam.png',
                              height: 150,
                              semanticLabel: 'Pranam',
                            ),
                            Positioned.fill(child: CustomPaint(painter: _PetalsPainter(_petals))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: tag,
                  child: const Text(
                    'राधे राधे',
                    style: TextStyle(
                      color: TnColors.navy,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  l.splashPartnerSub,
                  style: const TextStyle(
                    color: TnColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                const SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      color: TnColors.saffron,
                      backgroundColor: Color(0x33000000),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PetalsPainter extends CustomPainter {
  _PetalsPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  static const _colors = [
    Color(0xFFFF9F1C),
    Color(0xFFFFB627),
    Color(0xFFE85D04),
    Color(0xFFFFD166),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const n = 14;
    for (var i = 0; i < n; i++) {
      final phase = (t.value + i / n) % 1.0;
      final seed = (i * 37 % 100) / 100;
      final startX = size.width * (0.15 + 0.7 * seed);
      final endX = size.width * (0.42 + 0.16 * ((i * 53 % 100) / 100));
      final x = startX + (endX - startX) * phase + math.sin((phase * 3 + seed) * math.pi * 2) * 10;
      final y = -10 + (size.height * 0.92) * Curves.easeIn.transform(phase);
      final opacity = phase < 0.1 ? phase * 10 : (phase > 0.85 ? (1 - phase) / 0.15 : 1.0);
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(phase * math.pi * 4 * (i.isEven ? 1 : -1));
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 7 + seed * 4, height: 11 + seed * 5),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalsPainter old) => false;
}
