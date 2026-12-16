import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/place_images.dart';
import '../../auth/data/session_controller.dart';
import '../../bookings/presentation/checkout_flow.dart';
import '../../crowd/data/crowd_level.dart';
import '../../legal/legal_screens.dart';
import '../../live/data/live_darshan.dart';
import '../../live/presentation/live_darshan_screen.dart';
import '../../reviews/presentation/reviews_section.dart';
import '../data/catalog_repository.dart';
import 'aarti_widgets.dart';

/// Temples whose "aarti has started" push the signed-in user follows.
final aartiAlertsProvider = FutureProvider.autoDispose<Set<String>>((ref) async {
  final s = ref.watch(sessionProvider);
  if (!s.signedIn || s.isGuest) return <String>{};
  final res = AartiAlertsResponse.fromJson(
    asJson(await ref.watch(apiClientProvider).get('/aarti-alerts')),
  );
  return res.templeIds.toSet();
});

class TempleDetailScreen extends ConsumerWidget {
  const TempleDetailScreen({super.key, required this.idOrSlug});

  final String idOrSlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final temple = ref.watch(templeProvider(idOrSlug));
    return Scaffold(
      backgroundColor: TnColors.paper,
      body: AsyncView(
        value: temple,
        onRetry: () => ref.invalidate(templeProvider(idOrSlug)),
        builder: (t) => _Body(temple: t),
      ),
    );
  }
}

/// Live-first temple page: only the next aarti (no multi-day schedule — the
/// concept is live), a start-of-aarti push toggle, About facts and Prohibited.
class _Body extends ConsumerWidget {
  const _Body({required this.temple});

  final TempleDetailResponse temple;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final next = temple.nextAarti;
    final facts = temple.facts;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 300,
          backgroundColor: TnColors.navy,
          foregroundColor: Colors.white,
          title: _CollapsedTitle(name: temple.name),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                CoverImage(
                  temple.coverUrl,
                  height: 300,
                  radius: 0,
                  fallbackAsset: templeImage(temple.slug),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x880C1A30), Color(0x000C1A30), Color(0xEE0C1A30)],
                      stops: [0, 0.4, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (temple.tags.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: TnColors.saffron,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            temple.tags.first.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      Text(
                        temple.name,
                        style: const TextStyle(
                          fontFamily: 'Cormorant',
                          color: Colors.white,
                          fontSize: 30,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (facts?.famousFor != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          facts!.famousFor!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.3),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildListDelegate([
            _Header(temple: temple),
            if (next != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: NextAartiCard(aarti: next),
              ),
            _AlertToggle(templeId: temple.id),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Text(
                l.timesFromTemple,
                style: theme.textTheme.bodySmall?.copyWith(color: TnColors.muted),
              ),
            ),
            if (facts != null || temple.description != null) ...[
              SectionTitle(l.about),
              _About(temple: temple),
            ],
            if (facts != null && facts.prohibited.isNotEmpty) ...[
              SectionTitle(l.prohibited),
              _Prohibited(items: facts.prohibited),
            ],
            Disclaimer(l.disclaimerTemple),
            ReviewsSection(targetType: 'temple', targetId: temple.id),
            const SizedBox(height: 96),
          ]),
        ),
      ],
    );
  }
}

/// "Notify me when aarti starts" — a push even when the app is closed.
class _AlertToggle extends ConsumerStatefulWidget {
  const _AlertToggle({required this.templeId});
  final String templeId;

  @override
  ConsumerState<_AlertToggle> createState() => _AlertToggleState();
}

class _AlertToggleState extends ConsumerState<_AlertToggle> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    if (!requireSignedIn(context, ref)) return;
    setState(() => _busy = true);
    try {
      final api = ref.read(apiClientProvider);
      if (on) {
        await api.put('/aarti-alerts/${widget.templeId}');
      } else {
        await api.delete('/aarti-alerts/${widget.templeId}');
      }
      ref.invalidate(aartiAlertsProvider);
      if (mounted) showSnack(context, on ? context.l10n.aartiAlertOn : context.l10n.aartiAlertOff);
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = ref.watch(aartiAlertsProvider).value?.contains(widget.templeId) ?? false;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: on ? TnColors.saffron.withValues(alpha: 0.10) : TnColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: on ? TnColors.saffron : TnColors.line),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: TnColors.saffron.withValues(alpha: 0.14),
            child: Icon(
              on ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              color: TnColors.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.aartiAlertTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(l.aartiAlertSub, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
              ],
            ),
          ),
          Switch(value: on, activeThumbColor: TnColors.saffron, onChanged: _busy ? null : _toggle),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.temple});
  final TempleDetailResponse temple;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = temple.facts;
    Widget fact(IconData icon, String label, String value, Color color) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TnColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TnColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 0.6,
                color: TnColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 13, height: 1.35)),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (f?.famousFor != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [TnColors.night, TnColors.navy]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.whyFamous,
                    style: const TextStyle(
                      color: TnColors.saffron,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    f!.famousFor!,
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          if (f?.built != null || f?.visitorsPerYear != null) ...[
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (f?.built != null)
                    fact(Icons.account_balance_rounded, l.builtWhen, f!.built!, TnColors.navy),
                  if (f?.built != null && f?.visitorsPerYear != null) const SizedBox(width: 10),
                  if (f?.visitorsPerYear != null)
                    fact(
                      Icons.groups_rounded,
                      l.visitorsYear,
                      f!.visitorsPerYear!,
                      TnColors.saffron,
                    ),
                ],
              ),
            ),
          ],
          if (f != null && f.highlights.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l.specialities,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: TnColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            for (final h in f.highlights)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.auto_awesome_rounded, size: 16, color: TnColors.saffron),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(h, style: const TextStyle(height: 1.4))),
                  ],
                ),
              ),
          ],
          if (temple.description != null) ...[
            const SizedBox(height: 10),
            Text(
              [temple.description, temple.history].whereType<String>().join('\n\n'),
              style: const TextStyle(height: 1.5, color: TnColors.ink),
            ),
          ],
        ],
      ),
    );
  }
}

class _Prohibited extends StatelessWidget {
  const _Prohibited({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: TnColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: TnColors.line),
    ),
    child: Column(
      children: [
        for (final p in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: TnColors.sos.withValues(alpha: 0.10),
                  child: const Icon(Icons.block_rounded, color: TnColors.sos, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(p, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Shows the temple name in the app bar only once the photo has scrolled away.
class _CollapsedTitle extends StatelessWidget {
  const _CollapsedTitle({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final settings = context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    final collapsed = settings == null || settings.currentExtent <= settings.minExtent + 24;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: collapsed ? 1 : 0,
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Cormorant',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Quick actions, address, live crowd and tags in one card.
class _Header extends ConsumerWidget {
  const _Header({required this.temple});

  final TempleDetailResponse temple;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${temple.lat},${temple.lng}';
    final feed = ref.watch(crowdProvider).value;
    TempleCrowdResponse? live;
    for (final t in feed?.temples ?? const <TempleCrowdResponse>[]) {
      if (t.templeId == temple.id) live = t;
    }
    final band = live?.level ?? crowdBandOf(temple.crowdLevel);
    final color = crowdBandColor(band);
    Widget action(IconData icon, String label, Color bg, Color fg, VoidCallback onTap) => Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: fg, size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TnColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
      decoration: BoxDecoration(
        color: TnColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              action(
                Icons.directions_rounded,
                l.directions,
                TnColors.navy,
                TnColors.paper,
                () => launchUrl(Uri.parse(mapsUrl), mode: LaunchMode.externalApplication),
              ),
              action(
                Icons.local_taxi_rounded,
                l.cabs,
                TnColors.saffron.withValues(alpha: 0.14),
                TnColors.accent,
                () => context.push('/book/cabs'),
              ),
              action(
                Icons.groups_rounded,
                l.crowd,
                color.withValues(alpha: 0.14),
                color,
                () => context.push('/crowd'),
              ),
              if (liveChannelForTemple(temple.slug) case final live?)
                action(
                  Icons.live_tv_rounded,
                  l.liveTempleAction,
                  TnColors.sos.withValues(alpha: 0.12),
                  TnColors.sos,
                  () => openLiveChannel(live),
                ),
              action(
                Icons.ios_share_rounded,
                l.share,
                TnColors.paper2,
                TnColors.navy,
                () => SharePlus.instance.share(ShareParams(text: '${temple.name}\n$mapsUrl')),
              ),
            ],
          ),
          if (temple.address != null) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(6, 10, 6, 10),
              child: Divider(height: 1, color: TnColors.line),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.place_rounded, size: 18, color: TnColors.saffron),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      temple.address!,
                      style: const TextStyle(color: TnColors.ink, fontSize: 13, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.push('/crowd'),
              child: Ink(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42,
                      height: 42,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value:
                                  (live?.busyPercent ??
                                      (band == 'high'
                                          ? 80
                                          : band == 'moderate'
                                          ? 50
                                          : 20)) /
                                  100,
                              strokeWidth: 4,
                              strokeCap: StrokeCap.round,
                              color: color,
                              backgroundColor: color.withValues(alpha: 0.15),
                            ),
                          ),
                          Icon(Icons.people_alt_rounded, size: 18, color: color),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l.crowd}: ${crowdBandName(context, band)}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            live == null
                                ? l.crowdEstimate
                                : '${l.crowdPeopleApprox('~${live.approxPeople.round()}', '${live.busyPercent.round()}')} · ${live.live ? l.crowdLive : l.crowdEstimate}',
                            style: const TextStyle(color: TnColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: TnColors.muted),
                  ],
                ),
              ),
            ),
          ),
          if (temple.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tag in temple.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: TnColors.paper,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: TnColors.line),
                      ),
                      child: Text(
                        '#$tag',
                        style: const TextStyle(
                          fontSize: 12,
                          color: TnColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
