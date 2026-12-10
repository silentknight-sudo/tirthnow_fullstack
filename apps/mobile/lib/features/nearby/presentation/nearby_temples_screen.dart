import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/place_images.dart';
import '../../crowd/data/crowd_level.dart';
import '../../safety/data/location_service.dart';

class NearbyResult {
  const NearbyResult(this.fix, this.temples);
  final Fix fix;
  final List<TempleSummaryResponse> temples;
}

/// Location (asked with permission) → temples within 50 km, nearest first.
final nearbyTemplesProvider = FutureProvider.autoDispose<NearbyResult>((ref) async {
  final fix = await ref.watch(locationServiceProvider).current();
  final raw = await ref
      .watch(apiClientProvider)
      .get('/temples', query: {'lat': fix.lat, 'lng': fix.lng, 'radiusKm': 50});
  final list = asJsonList(raw).map(TempleSummaryResponse.fromJson).toList()
    ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
  return NearbyResult(fix, list);
});

/// "Find Temples Near Me": photo, name, distance, crowd band, Google Maps directions.
class NearbyTemplesScreen extends ConsumerWidget {
  const NearbyTemplesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(nearbyTemplesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.nearbyTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(nearbyTemplesProvider.future),
        child: data.when(
          loading: () => ListView(
            children: [
              const SizedBox(height: 120),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              Center(child: Text(l.nearbyLocating)),
            ],
          ),
          error: (e, _) => ListView(
            children: [ErrorPanel(error: e, onRetry: () => ref.invalidate(nearbyTemplesProvider))],
          ),
          data: (r) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: r.fix.approximate ? const Color(0xFFFFF4E5) : const Color(0xFFEAF7EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      r.fix.approximate ? Icons.location_searching_rounded : Icons.my_location_rounded,
                      color: r.fix.approximate ? TnColors.saffron : crowdLowColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        r.fix.approximate ? l.nearbyApprox : l.nearbyFound(r.temples.length),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (r.temples.isEmpty)
                const EmptyState(icon: Icons.temple_hindu_outlined)
              else
                for (final t in r.temples) _NearbyCard(temple: t),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyCard extends ConsumerWidget {
  const _NearbyCard({required this.temple});
  final TempleSummaryResponse temple;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final band = liveCrowdBand(ref, temple.id, temple.crowdLevel);
    final color = crowdBandColor(band);
    final km = temple.distanceKm;
    final maps = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${temple.lat},${temple.lng}',
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/temples/${temple.slug}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: CoverImage(
                  temple.coverUrl,
                  height: 92,
                  radius: 12,
                  fallbackAsset: templeImage(temple.slug),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      temple.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.near_me_rounded, size: 15, color: TnColors.muted),
                        const SizedBox(width: 4),
                        Text(
                          km == null ? '' : l.kmAway(km < 10 ? km.toStringAsFixed(1) : km.round().toString()),
                          style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            crowdBandName(context, band),
                            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        icon: const Icon(Icons.directions_rounded, size: 18),
                        label: Text(l.directions, style: const TextStyle(fontSize: 13)),
                        onPressed: () => launchUrl(maps, mode: LaunchMode.externalApplication),
                      ),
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
