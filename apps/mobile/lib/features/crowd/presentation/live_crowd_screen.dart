import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/place_images.dart';
import '../../catalog/data/catalog_repository.dart';

const _high = Color(0xFFD9363E);
const _moderate = Color(0xFFE8890C);
const _low = Color(0xFF2F9E44);

Color _bandColor(String level) => switch (level) {
  'high' => _high,
  'moderate' => _moderate,
  _ => _low,
};

/// Live crowd per temple (Google popular-times data via the API's crowd
/// provider): low / moderate / high with approximate people.
class LiveCrowdScreen extends ConsumerStatefulWidget {
  const LiveCrowdScreen({super.key});

  @override
  ConsumerState<LiveCrowdScreen> createState() => _LiveCrowdScreenState();
}

class _LiveCrowdScreenState extends ConsumerState<LiveCrowdScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(crowdProvider);
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(
        backgroundColor: TnColors.paper,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.liveCrowd,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(crowdProvider.future),
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [Padding(padding: const EdgeInsets.all(24), child: Text(l.errorGeneric))],
          ),
          data: (d) {
            final temples = _filter == null
                ? d.temples
                : d.temples.where((t) => t.level == _filter).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _Summary(overview: d),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final b in d.bands) ...[
                      Expanded(
                        child: _BandTile(
                          band: b,
                          selected: _filter == b.level,
                          onTap: () =>
                              setState(() => _filter = _filter == b.level ? null : b.level),
                        ),
                      ),
                      if (b != d.bands.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l.crowdTempleWise,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: TnColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                for (final t in temples) _TempleRow(t: t),
                const SizedBox(height: 12),
                Text(
                  d.source == 'mock' ? l.crowdNoteEstimate : l.crowdNoteGoogle,
                  style: const TextStyle(color: TnColors.muted, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.overview});
  final CrowdOverviewResponse overview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = overview.temples.fold<num>(0, (s, t) => s + t.approxPeople);
    final live = overview.temples.any((t) => t.live);
    final busiest = overview.temples.isEmpty
        ? null
        : overview.temples.reduce((a, b) => a.busyPercent >= b.busyPercent ? a : b);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TnColors.night, TnColors.navy, Color(0xFF2E5A96)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x401C3C6B), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Icon(
              Icons.groups_rounded,
              size: 160,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: live ? _high : TnColors.saffron,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, size: 8, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        (live ? l.crowdLive : l.crowdEstimate).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '~${_people(total)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    fontFeatures: liningFigures,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.crowdTotalNow('').replaceAll('~', '').trim(),
                  style: const TextStyle(
                    color: Color(0xFFDCE4F2),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (busiest != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: TnColors.accentSoft,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            busiest.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${busiest.busyPercent.round()}%',
                          style: TextStyle(
                            color: _bandColor(busiest.level),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  l.crowdUpdatedAt(formatIstTime(DateTime.parse(overview.updatedAt))),
                  style: const TextStyle(color: Color(0x99DCE4F2), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _people(num n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : n.round().toString();

String _bandName(BuildContext context, String level) {
  final l = context.l10n;
  return switch (level) {
    'high' => l.crowdHigh,
    'moderate' => l.crowdModerate,
    _ => l.crowdLow,
  };
}

class _BandTile extends StatelessWidget {
  const _BandTile({required this.band, required this.selected, required this.onTap});
  final CrowdBandResponse band;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = _bandColor(band.level);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: selected ? c : TnColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c : TnColors.line),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: c.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: selected ? Colors.white : c),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _bandName(context, band.level),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : c,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${band.temples}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                height: 1,
                color: selected ? Colors.white : TnColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${band.minPercent}–${band.maxPercent}%',
              style: TextStyle(fontSize: 11, color: selected ? Colors.white70 : TnColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TempleRow extends StatelessWidget {
  const _TempleRow({required this.t});
  final TempleCrowdResponse t;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = _bandColor(t.level);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/temples/${t.slug}'),
        child: Ink(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: TnColors.card,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Color(0x141C3C6B), blurRadius: 14, offset: Offset(0, 5)),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Image.asset(templeImage(t.slug), width: 78, height: 78, fit: BoxFit.cover),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        color: c,
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          _bandName(context, t.level).toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: TnColors.ink,
                      ),
                    ),
                    if (t.city != null)
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 12, color: TnColors.muted),
                          const SizedBox(width: 2),
                          Text(
                            t.city!,
                            style: const TextStyle(color: TnColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_alt_outlined, size: 14, color: TnColors.navy),
                        const SizedBox(width: 4),
                        Text(
                          l
                              .crowdPeopleApprox(
                                '~${_people(t.approxPeople)}',
                                '${t.busyPercent.round()}',
                              )
                              .split('·')
                              .first
                              .trim(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: TnColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: t.busyPercent / 100,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        color: c,
                        backgroundColor: c.withValues(alpha: 0.14),
                      ),
                    ),
                    Text(
                      '${t.busyPercent.round()}%',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: c),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
