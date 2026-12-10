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
      appBar: AppBar(title: Text(l.liveCrowd)),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [TnColors.navy, Color(0xFF27508A)]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: Colors.white, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.crowdTotalNow('~${_people(total)}'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${live ? l.crowdLive : l.crowdEstimate} · ${l.crowdUpdatedAt(formatIstTime(DateTime.parse(overview.updatedAt)))}',
                  style: const TextStyle(color: Color(0xFFDCE4F2), fontSize: 12),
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
    // Approx people range for this band at a typical busy temple (peak ≈ 5,000).
    final lo = (band.minPercent * 50).round();
    final hi = (band.maxPercent * 50).round();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? c.withValues(alpha: 0.14) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.withValues(alpha: selected ? 1 : 0.4), width: 1.3),
        ),
        child: Column(
          children: [
            Text(
              _bandName(context, band.level),
              style: TextStyle(color: c, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              '${band.temples}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: TnColors.ink,
              ),
            ),
            Text(
              '${band.minPercent}–${band.maxPercent}%',
              style: const TextStyle(fontSize: 11, color: TnColors.muted),
            ),
            Text(
              '~${_people(lo)}–${_people(hi)}',
              style: const TextStyle(fontSize: 11, color: TnColors.muted),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/temples/${t.slug}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(templeImage(t.slug), width: 64, height: 64, fit: BoxFit.cover),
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
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    if (t.city != null)
                      Text(t.city!, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: t.busyPercent / 100,
                        minHeight: 6,
                        color: c,
                        backgroundColor: c.withValues(alpha: 0.15),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.crowdPeopleApprox(
                        '~${_people(t.approxPeople)}',
                        '${t.busyPercent.round()}',
                      ),
                      style: const TextStyle(fontSize: 12, color: TnColors.ink),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _bandName(context, t.level),
                  style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
