import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../data/chants.dart';

/// Deity art for a chant (`assets/images/chant/<deity>.jpg`), with a navy-saffron Om tile
/// when a picture is missing.
class ChantArt extends StatelessWidget {
  const ChantArt({
    required this.chant,
    super.key,
    this.radius = 16,
    this.fit = BoxFit.cover,
    this.alignment = const Alignment(0, -0.5),
  });

  final Chant chant;
  final double radius;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      'assets/images/chant/${chant.deity}.jpg',
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, _, _) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [TnColors.navy, TnColors.night],
          ),
        ),
        child: Center(
          child: Text('ॐ', style: TextStyle(color: TnColors.accentSoft, fontSize: 40)),
        ),
      ),
    ),
  );
}

/// The mala: beads round a circle, lit in saffron as the round progresses.
class MalaRing extends StatelessWidget {
  const MalaRing({required this.progress, required this.child, super.key, this.size = 250});

  final double progress;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _MalaPainter(progress.clamp(0, 1).toDouble()),
      child: Center(child: child),
    ),
  );
}

class _MalaPainter extends CustomPainter {
  _MalaPainter(this.progress);

  final double progress;
  static const _beads = 54;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 12;
    // Thread
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0x33E9A15F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final lit = (progress * _beads).floor();
    for (var i = 0; i < _beads; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / _beads;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      final on = i < lit;
      final shader = RadialGradient(
        colors: on
            ? const [Color(0xFFFFD29A), TnColors.saffron, Color(0xFF8A3B0E)]
            : const [Color(0xFF8C6A52), Color(0xFF5A3E2B), Color(0xFF2E1E14)],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: p - const Offset(2, 2), radius: 9));
      if (on) {
        canvas.drawCircle(p, 10, Paint()..color = const Color(0x40E07A2E));
      }
      canvas.drawCircle(p, 7.5, Paint()..shader = shader);
    }
    // Guru bead and tassel at the bottom.
    final g = c + Offset(0, r + 4);
    canvas.drawCircle(g, 10, Paint()..color = TnColors.accent);
    final tassel = Path()
      ..moveTo(g.dx - 6, g.dy + 8)
      ..lineTo(g.dx + 6, g.dy + 8)
      ..lineTo(g.dx + 9, g.dy + 26)
      ..lineTo(g.dx - 9, g.dy + 26)
      ..close();
    canvas.drawPath(tassel, Paint()..color = const Color(0xFFC0392B));
  }

  @override
  bool shouldRepaint(_MalaPainter old) => old.progress != progress;
}

/// Round progress badge used on the hub (count of target).
class ProgressBadge extends StatelessWidget {
  const ProgressBadge({required this.count, required this.target, super.key, this.size = 58});

  final int count;
  final int target;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: target == 0 ? 0 : count / target,
            strokeWidth: 5,
            backgroundColor: TnColors.paper2,
            color: TnColors.saffron,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: TnColors.navy,
              ),
            ),
            Text('/$target', style: const TextStyle(fontSize: 9.5, color: TnColors.muted)),
          ],
        ),
      ],
    ),
  );
}
