import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/panchang.dart';

/// Daily Panchang for Braj: tithi with a moon-phase dial, the five limbs,
/// sunrise/sunset and the muhurat windows. Computed on the phone.
class PanchangScreen extends StatefulWidget {
  const PanchangScreen({super.key});

  @override
  State<PanchangScreen> createState() => _PanchangScreenState();
}

class _PanchangScreenState extends State<PanchangScreen> {
  late DateTime _day = _todayIst();

  static DateTime _todayIst() {
    final n = toIst(DateTime.now().toUtc());
    return DateTime(n.year, n.month, n.day);
  }

  void _shift(int days) => setState(() => _day = _day.add(Duration(days: days)));

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _day = d);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hi = Localizations.localeOf(context).languageCode == 'hi';
    String n(Name x) => hi ? x.$2 : x.$1;
    final p = panchangFor(_day);
    final isToday = _day == _todayIst();
    String until(DateTime t) {
      final ist = toIst(t);
      final sameDay = ist.day == _day.day;
      return l.panchangUntil(
        sameDay ? formatIstTime(t) : '${formatIstTime(t)}, ${DateFormat('d MMM').format(ist)}',
      );
    }

    return Scaffold(
      backgroundColor: TnColors.paper,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: TnColors.night,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l.panchangTitle,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/panchang_banner.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x330C1A30), Color(0xCC0C1A30)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _shift(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pick,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            Text(
                              DateFormat('EEEE, d MMMM y', hi ? 'hi' : 'en').format(_day),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l.panchangMonth(n(monthNames[p.monthIndex]), p.samvat),
                              style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _shift(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
          ),
          if (!isToday)
            SliverToBoxAdapter(
              child: Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => _day = _todayIst()),
                  icon: const Icon(Icons.today_rounded, size: 18),
                  label: Text(l.panchangToday),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            sliver: SliverList.list(
              children: [
                _TithiCard(
                  phase: p.moonPhase,
                  paksha: p.shukla ? l.panchangShukla : l.panchangKrishna,
                  tithi: n(tithiName(p.tithi.index)),
                  until: until(p.tithi.endsAt),
                  label: l.panchangTithi,
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.75,
                  children: [
                    _Limb(
                      icon: Icons.auto_awesome_rounded,
                      color: const Color(0xFF5F3DC4),
                      label: l.panchangNakshatra,
                      value: n(nakshatraNames[p.nakshatra.index]),
                      sub: until(p.nakshatra.endsAt),
                    ),
                    _Limb(
                      icon: Icons.join_inner_rounded,
                      color: const Color(0xFF0B7285),
                      label: l.panchangYoga,
                      value: n(yogaNames[p.yoga.index]),
                      sub: until(p.yoga.endsAt),
                    ),
                    _Limb(
                      icon: Icons.contrast_rounded,
                      color: const Color(0xFFC2410C),
                      label: l.panchangKarana,
                      value: n(karanaNames[p.karana.index]),
                      sub: until(p.karana.endsAt),
                    ),
                    _Limb(
                      icon: Icons.calendar_view_week_rounded,
                      color: TnColors.navy,
                      label: l.panchangVara,
                      value: n(varaNames[p.weekday]),
                      sub: '',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SunRow(
                  rise: formatIstTime(p.sunrise),
                  set: formatIstTime(p.sunset),
                  riseLabel: l.panchangSunrise,
                  setLabel: l.panchangSunset,
                ),
                const SizedBox(height: 18),
                _Section(
                  title: l.panchangGood,
                  color: TnColors.success,
                  rows: [(l.panchangBrahma, p.brahma), (l.panchangAbhijit, p.abhijit)],
                ),
                const SizedBox(height: 12),
                _Section(
                  title: l.panchangAvoid,
                  color: TnColors.sos,
                  rows: [
                    (l.panchangRahu, p.rahu),
                    (l.panchangYama, p.yamaganda),
                    (l.panchangGulika, p.gulika),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: TnColors.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l.panchangNote,
                        style: const TextStyle(fontSize: 12, color: TnColors.muted, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TithiCard extends StatelessWidget {
  const _TithiCard({
    required this.phase,
    required this.paksha,
    required this.tithi,
    required this.until,
    required this.label,
  });
  final double phase;
  final String paksha;
  final String tithi;
  final String until;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TnColors.night, TnColors.navy],
      ),
      boxShadow: const [BoxShadow(color: Color(0x331C3C6B), blurRadius: 16, offset: Offset(0, 6))],
    ),
    child: Row(
      children: [
        SizedBox(width: 78, height: 78, child: CustomPaint(painter: _MoonPainter(phase))),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: TnColors.saffron,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  paksha,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12)),
              Text(
                tithi,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cormorant',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                until,
                style: const TextStyle(
                  color: Color(0xFFFFD8A8),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  fontFeatures: liningFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Lit part of the moon for `phase` (0 new, 0.5 full).
class _MoonPainter extends CustomPainter {
  _MoonPainter(this.phase);
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas
      ..drawCircle(
        c,
        r + 6,
        Paint()
          ..color = const Color(0x33FFD8A8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawCircle(c, r, Paint()..color = const Color(0xFF26385A))
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0x66FFE8C2),
      );
    final lit = Paint()..color = const Color(0xFFFFE8C2);
    final k = math.cos(phase * 2 * math.pi); // 1 new, -1 full
    final waxing = phase < 0.5;
    final disc = Rect.fromCircle(center: c, radius: r);
    final half = Path()
      ..addRect(
        waxing
            ? Rect.fromLTRB(c.dx, disc.top, disc.right, disc.bottom)
            : Rect.fromLTRB(disc.left, disc.top, c.dx, disc.bottom),
      );
    final halfDisc = Path.combine(PathOperation.intersect, Path()..addOval(disc), half);
    final ellipse = Path()
      ..addOval(Rect.fromCenter(center: c, width: 2 * r * k.abs(), height: 2 * r));
    final path = Path.combine(
      k > 0 ? PathOperation.difference : PathOperation.union,
      halfDisc,
      ellipse,
    );
    canvas.drawPath(path, lit);
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.phase != phase;
}

class _Limb extends StatelessWidget {
  const _Limb({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.sub,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEDE7DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: TnColors.muted)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: TnColors.ink),
        ),
        if (sub.isNotEmpty)
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: TnColors.muted,
              fontFeatures: liningFigures,
            ),
          ),
      ],
    ),
  );
}

class _SunRow extends StatelessWidget {
  const _SunRow({
    required this.rise,
    required this.set,
    required this.riseLabel,
    required this.setLabel,
  });
  final String rise;
  final String set;
  final String riseLabel;
  final String setLabel;

  @override
  Widget build(BuildContext context) {
    Widget cell(IconData i, String label, String time) => Expanded(
      child: Row(
        children: [
          Icon(i, color: TnColors.saffron, size: 26),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: TnColors.muted)),
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  fontFeatures: liningFigures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [Color(0xFFFFF4E6), Color(0xFFFFE8CC)]),
      ),
      child: Row(
        children: [
          cell(Icons.wb_twilight_rounded, riseLabel, rise),
          cell(Icons.nights_stay_rounded, setLabel, set),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.color, required this.rows});
  final String title;
  final Color color;
  final List<(String, Window)> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEDE7DC)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 14.5),
              ),
            ],
          ),
        ),
        for (final (label, w) in rows)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
                Text(
                  '${formatIstTime(w.start)} – ${formatIstTime(w.end)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    fontFeatures: liningFigures,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
      ],
    ),
  );
}
