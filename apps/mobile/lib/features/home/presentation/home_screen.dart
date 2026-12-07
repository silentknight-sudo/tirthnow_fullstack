import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/config/app_config.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/session_controller.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/temples_screen.dart' show TempleCard, crowdLabel;
import '../../content/presentation/people_screen.dart' show DemoBadge;
import '../../reels/data/reels_repository.dart';
import '../../rewards/presentation/wallet_screen.dart';
import '../../trips/data/trips_repository.dart';
import 'chant_banner.dart';

/// Home: guide search, at-a-glance cards (weather, crowd, next aarti, darshan),
/// quick access grid, trip planner banner, popular temples and festivals.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final festivals = ref.watch(festivalsProvider);

    Future<void> refresh() async {
      ref
        ..invalidate(upcomingAartiProvider)
        ..invalidate(festivalsProvider)
        ..invalidate(templesProvider)
        ..invalidate(reelsFeedProvider(forYouFeed));
      await ref.read(upcomingAartiProvider.future);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              const _Header(),
              const _Greeting(),
              const _GuideSearch(),
              const _HeroCarousel(),
              const _GlanceCards(),
              _SectionHeader(l.quickAccess),
              const _QuickAccess(),
              const SizedBox(height: 8),
              const _GroupYatraCard(),
              const _JourneyCard(),
              _SectionHeader(
                l.reelsFromBraj,
                action: l.viewAll,
                onAction: () => context.push('/reels'),
              ),
              const _ReelsStrip(),
              _SectionHeader(
                l.popularTemples,
                action: l.viewAll,
                onAction: () => context.go('/temples'),
              ),
              const _PopularTemples(),
              festivals.whenOrNull(
                    data: (list) => list.isEmpty
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SectionHeader(l.festivals),
                              SizedBox(
                                height: 116,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: list.length,
                                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                                  itemBuilder: (_, i) => _FestivalCard(festival: list[i]),
                                ),
                              ),
                            ],
                          ),
                  ) ??
                  const SizedBox.shrink(),
              const SizedBox(height: 20),
              const _TrustStrip(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft card used across the home screen: white, rounded, hairline border.
BoxDecoration _softCard({Color color = Colors.white}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: TnColors.line),
  boxShadow: const [BoxShadow(color: Color(0x0F1C3C6B), blurRadius: 12, offset: Offset(0, 4))],
);

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Image.asset('assets/images/logo.png', height: 36),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Tirth',
                        style: TextStyle(color: TnColors.navy),
                      ),
                      TextSpan(
                        text: 'Now',
                        style: TextStyle(color: TnColors.saffron),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.1),
                ),
                Text(l.tagline, style: const TextStyle(color: TnColors.muted, fontSize: 13)),
              ],
            ),
          ),
          const CoinChip(),
          Tooltip(
            message: l.sosTitle,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push('/sos'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x33B3261E)),
                ),
                child: const Text(
                  'SOS',
                  style: TextStyle(
                    color: TnColors.sos,
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.notifications,
            icon: const Icon(Icons.notifications_none_rounded, color: TnColors.navy, size: 28),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
    );
  }
}

class _GuideSearch extends StatelessWidget {
  const _GuideSearch();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.white,
              shape: const StadiumBorder(side: BorderSide(color: TnColors.line)),
              elevation: 2,
              shadowColor: const Color(0x331C3C6B),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => context.go('/guide'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: TnColors.saffron, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.askGuide,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: TnColors.muted),
                        ),
                      ),
                      const Icon(Icons.mic_none_rounded, color: TnColors.navy),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [TnColors.navy, Color(0xFF27508A)]),
              ),
              child: InkWell(
                onTap: () => context.go('/guide'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: const BoxDecoration(
                          color: TnColors.saffron,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.mic, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.aiVoice,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live crowd (sample pilgrims, labelled demo), aarti with lyrics and audio,
/// and the traveller's trip status.
class _GlanceCards extends ConsumerWidget {
  const _GlanceCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final temples = ref.watch(templesProvider).value ?? const <TempleSummaryResponse>[];
    final busiest = temples.isEmpty
        ? null
        : temples.reduce((a, b) => b.crowdLevel > a.crowdLevel ? b : a);
    final trip = ref.watch(activeTripProvider).value;
    // Sample count for the demo build, derived from the temple's crowd level.
    final demoCount = 40 + ((busiest?.crowdLevel ?? 2) * 22).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
      child: SizedBox(
        height: 158,
        child: Row(
          children: [
            Expanded(
              child: _GlanceCard(
                border: const Color(0xFFF2D9A8),
                onTap: () => context.push(kDemoContent ? '/people' : '/temples'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.groups_rounded, color: Color(0xFFE8590C), size: 22),
                        const SizedBox(width: 5),
                        Expanded(child: _CardTitle(l.liveCrowd)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (kDemoContent)
                      SizedBox(
                        height: 34,
                        child: Stack(
                          children: [
                            for (var k = 0; k < 3; k++)
                              Positioned(
                                left: k * 20.0,
                                child: Container(
                                  padding: const EdgeInsets.all(1.5),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundImage: AssetImage(
                                      'assets/images/demo-people/p${k + 1}.jpg',
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              left: 60,
                              child: Container(
                                height: 33,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(17),
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x1A000000), blurRadius: 4),
                                  ],
                                ),
                                child: Text(
                                  '+$demoCount',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Spacer(),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2F9E44),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            l.atPlace(busiest?.name ?? 'Banke Bihari Ji'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          busiest == null ? '' : crowdLabel(context, busiest.crowdLevel),
                          style: const TextStyle(fontSize: 10, color: TnColors.muted),
                        ),
                        const Spacer(),
                        if (kDemoContent) const DemoBadge(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _GlanceCard(
                border: const Color(0xFFF5C9B0),
                tint: const Color(0xFFFFF6F1),
                onTap: () => context.push('/aarti'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🪔', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 4),
                        Expanded(child: _CardTitle(l.aartiTitle)),
                      ],
                    ),
                    Text(
                      l.liveLyricsAudio,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: TnColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset('assets/images/canva/banke-bihari.jpg', fit: BoxFit.cover),
                            const ColoredBox(color: Color(0x33000000)),
                            Center(
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  color: const Color(0x55000000),
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _GlanceCard(
                border: const Color(0xFFD7E3D2),
                onTap: () => context.push(trip == null ? '/guide/planner' : '/trips'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.route_rounded, color: Color(0xFF2F9E44), size: 22),
                        const SizedBox(width: 5),
                        Expanded(child: _CardTitle(l.myTrip)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (trip != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F9E44),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l.tripInProgress,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l.startedAt(formatIstTime(DateTime.parse(trip.startedAt))),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      if (trip.fromPlace != null)
                        Text(
                          l.fromPlace(trip.fromPlace!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                    ] else ...[
                      Text(
                        l.noActiveTrip,
                        style: const TextStyle(fontSize: 11.5, color: TnColors.muted),
                      ),
                      const Spacer(),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: TnColors.navy,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${l.heroPlanTrip}  →',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontFamily: 'Cormorant',
      fontSize: 16.5,
      fontWeight: FontWeight.w700,
      color: TnColors.ink,
      height: 1.1,
    ),
  );
}

class _GlanceCard extends StatelessWidget {
  const _GlanceCard({
    required this.child,
    required this.border,
    this.tint = Colors.white,
    this.onTap,
  });

  final Widget child;
  final Color border;
  final Color tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: tint,
    borderRadius: BorderRadius.circular(18),
    elevation: 0,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1.2),
          boxShadow: const [
            BoxShadow(color: Color(0x0F1C3C6B), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: child,
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 18, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: TnColors.ink,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
      ],
    ),
  );
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // (icon, label, route, icon colour, soft disc)
    final items = <(IconData, String, String, Color, Color)>[
      (
        Icons.radio_button_checked_rounded,
        l.chantTitle,
        '/chant',
        const Color(0xFFC9692A),
        const Color(0xFFFFF1E2),
      ),
      (
        Icons.temple_hindu_rounded,
        l.navTemples,
        '/temples',
        const Color(0xFFE8590C),
        const Color(0xFFFFEEDD),
      ),
      (
        Icons.local_florist_rounded,
        l.poojaItems,
        '/pooja',
        const Color(0xFFD9480F),
        const Color(0xFFFFF0E0),
      ),
      (
        Icons.self_improvement_rounded,
        l.quickPandit,
        '/pandit',
        const Color(0xFFC2410C),
        const Color(0xFFFFEDD5),
      ),
      (
        Icons.king_bed_rounded,
        l.stays,
        '/book/hotels',
        const Color(0xFF3B5BDB),
        const Color(0xFFE7EDFF),
      ),
      (
        Icons.restaurant_rounded,
        l.food,
        '/book/restaurants',
        const Color(0xFFE67700),
        const Color(0xFFFFF4D6),
      ),
      (Icons.train_rounded, l.trains, '/weather', const Color(0xFF4C3BCF), const Color(0xFFEDEBFF)),
      (
        Icons.local_taxi_rounded,
        l.cabs,
        '/book/cabs',
        const Color(0xFF2B8A3E),
        const Color(0xFFE3F5E6),
      ),
      (
        Icons.event_available_rounded,
        l.myBookings,
        '/book/orders',
        const Color(0xFF1C3C6B),
        const Color(0xFFE6EEF8),
      ),
      (
        Icons.movie_filter_rounded,
        l.reels,
        '/reels',
        const Color(0xFFE03131),
        const Color(0xFFFFE8E8),
      ),
      (
        Icons.person_add_alt_1_rounded,
        l.createProfile,
        '/creator/create',
        const Color(0xFF7048E8),
        const Color(0xFFF0EBFF),
      ),
      (
        Icons.groups_2_rounded,
        l.people,
        '/people',
        const Color(0xFF9C36B5),
        const Color(0xFFF8E9FB),
      ),
    ];
    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      mainAxisSpacing: 8,
      crossAxisSpacing: 7,
      childAspectRatio: 0.82,
      children: [
        for (final (icon, label, path, color, tint) in items)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => path == '/temples' ? context.go(path) : context.push(path),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDE7DC)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0D1C3C6B), blurRadius: 8, offset: Offset(0, 3)),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Colors.white, tint],
                          stops: const [0.15, 1],
                        ),
                      ),
                      child: Icon(icon, color: color, size: 25),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Cormorant',
                        fontSize: 13.5,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: TnColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PopularTemples extends ConsumerWidget {
  const _PopularTemples();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final temples = ref.watch(templesProvider);
    final cities = {
      for (final c in ref.watch(citiesProvider).value ?? const <CityResponse>[]) c.id: c.name,
    };
    return SizedBox(
      height: 190,
      child: temples.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const SizedBox.shrink(),
        data: (list) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          itemCount: list.length.clamp(0, 10),
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => SizedBox(
            width: 132,
            child: TempleCard(temple: list[i], city: cities[list[i].cityId], imageHeight: 88),
          ),
        ),
      ),
    );
  }
}

class _FestivalCard extends StatelessWidget {
  const _FestivalCard({required this.festival});

  final FestivalResponse festival;

  @override
  Widget build(BuildContext context) {
    final starts = DateTime.parse(festival.startsOn);
    return Container(
      width: 220,
      padding: const EdgeInsets.all(14),
      decoration: _softCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pill(formatIstDate(starts, locale: context.lang), icon: Icons.event),
          const SizedBox(height: 8),
          Text(
            festival.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          if (festival.crowdAdvisory != null)
            Text(
              festival.crowdAdvisory!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: TnColors.muted, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (Icons.schedule_rounded, l.trustAartiTitle, l.trustAartiBody, TnColors.accent),
      (Icons.verified_user_rounded, l.trustPayTitle, l.trustPayBody, const Color(0xFF3F7A3F)),
      (Icons.support_agent_rounded, l.trustSosTitle, l.trustSosBody, TnColors.navy),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: _softCard(color: const Color(0xFFFFFAF0)),
      child: Row(
        children: [
          for (final (icon, title, body, color) in items)
            Expanded(
              child: Column(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10, color: TnColors.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Radhe Radhe, Ramesh 🙏" with a time-of-day line.
class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final name = ref.watch(sessionProvider).user?.displayName;
    final h = toIst(DateTime.now().toUtc()).hour;
    final part = h < 12 ? l.goodMorning : (h < 17 ? l.goodAfternoon : l.goodEvening);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name == null || name.isEmpty
                ? l.radheRadhe
                : '${l.radheRadhe}, ${name.split(' ').first}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: TnColors.ink),
          ),
          Text(part, style: const TextStyle(color: TnColors.muted, fontSize: 13)),
        ],
      ),
    );
  }
}

/// A label shown inside a home banner. Display only: neither it nor the
/// banner opens anything (client brief, Nov 2026).
class _HeroTile {
  const _HeroTile(this.icon, this.label, this.route, this.color, {this.art});
  final IconData icon;
  final String label;
  final String route;
  final Color color;

  /// Optional round photo used instead of [icon] (e.g. diya, poshak, mala).
  final String? art;
}

class _HeroTab {
  const _HeroTab({
    required this.tab,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.cta,
    required this.route,
    required this.tiles,
    required this.icon,
    required this.photos,
    this.artAlign = Alignment.centerRight,
  });
  final String tab;
  final String title;
  final String subtitle;
  final String image;
  final String cta;
  final String route;
  final List<_HeroTile> tiles;
  final IconData icon;
  final List<String> photos;

  /// Which part of the art stays in view (the art box is narrower than the picture).
  final Alignment artAlign;
}

/// Four tabs under the AI Voice bar (Traveling, Pooja, Place, Temple), each
/// with its own banner, shortcut tiles and a call to action. Swipe or tap.
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel();

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _pages = PageController();
  int _index = 0;
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    _startAuto();
  }

  /// Banners slide on their own every few seconds.
  void _startAuto() {
    _auto?.cancel();
    _auto = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pages.hasClients) return;
      final next = (_index + 1) % 5;
      unawaited(
        _pages.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        ),
      );
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const blue = Color(0xFF1C3C6B);
    const orange = TnColors.saffron;
    const purple = Color(0xFF7B4FC9);
    const green = Color(0xFF2E8B57);
    final tabs = [
      _HeroTab(
        tab: l.heroTabTravel,
        title: l.heroTravelTitle,
        subtitle: l.heroTravelSub,
        image: 'assets/images/canva/hero-travel.jpg',
        icon: Icons.flight_takeoff_rounded,
        photos: const ['prem-mandir', 'banke-bihari', 'radha-kund'],
        cta: l.heroTravelCta,
        route: '/guide/planner',
        tiles: [
          _HeroTile(Icons.hotel_rounded, l.stay, '/book/hotels', blue),
          _HeroTile(Icons.restaurant_rounded, l.food, '/book/restaurants', orange),
          _HeroTile(Icons.support_agent_rounded, l.heroBrajGuide, '/guide', blue),
          _HeroTile(Icons.local_taxi_rounded, l.heroPickupDrop, '/book/cabs', orange),
          _HeroTile(Icons.movie_filter_rounded, l.reels, '/reels', orange),
          _HeroTile(Icons.videocam_rounded, l.heroTravelVideo, '/reels/new', orange),
        ],
      ),
      _HeroTab(
        tab: l.heroTabPooja,
        title: l.heroPoojaTitle,
        subtitle: l.heroPoojaSub,
        image: 'assets/images/canva/hero-pooja.jpg',
        icon: Icons.local_fire_department_rounded,
        photos: const ['banke-bihari', 'iskcon', 'shriji'],
        cta: l.heroPoojaCta,
        route: '/aarti',
        tiles: [
          _HeroTile(Icons.local_fire_department_rounded, l.heroAarti, '/aarti', orange),
          _HeroTile(Icons.lyrics_rounded, l.heroLyrics, '/aarti', purple),
          _HeroTile(Icons.headphones_rounded, l.heroAudio, '/aarti', blue),
          _HeroTile(Icons.event_available_rounded, l.heroDarshan, '/book/experiences', blue),
          _HeroTile(Icons.temple_hindu_rounded, l.heroTemples, '/temples', orange),
          _HeroTile(Icons.celebration_rounded, l.festivals, '/aarti', purple),
        ],
      ),
      _HeroTab(
        tab: l.heroTabPlace,
        title: l.heroPlaceTitle,
        subtitle: l.heroPlaceSub,
        image: 'assets/images/canva/hero-place.jpg',
        icon: Icons.place_rounded,
        photos: const ['govardhan', 'janmabhoomi', 'radha-kund'],
        cta: l.heroPlaceCta,
        route: '/journey',
        tiles: [
          _HeroTile(Icons.place_rounded, l.placeMathura, '/journey', orange),
          _HeroTile(Icons.place_rounded, l.placeVrindavan, '/journey', purple),
          _HeroTile(Icons.place_rounded, l.placeGovardhan, '/journey', green),
          _HeroTile(Icons.place_rounded, l.placeBarsana, '/journey', orange),
          _HeroTile(Icons.place_rounded, l.placeGokul, '/journey', blue),
          _HeroTile(Icons.place_rounded, l.placeNandgaon, '/journey', purple),
        ],
      ),
      _HeroTab(
        tab: l.heroTabTemple,
        title: l.poojaItems,
        subtitle: l.heroStoreSub,
        image: 'assets/images/canva/hero-store.jpg',
        icon: Icons.storefront_rounded,
        photos: const ['temple', 'banke-bihari', 'prem-mandir'],
        cta: l.heroStoreCta,
        route: '/pooja',
        tiles: [
          _HeroTile(
            Icons.cookie_rounded,
            l.heroPrasad,
            '/pooja',
            orange,
            art: 'assets/images/pooja/prasad.jpg',
          ),
          _HeroTile(
            Icons.checkroom_rounded,
            l.heroPoshak,
            '/pooja',
            purple,
            art: 'assets/images/pooja/poshak.jpg',
          ),
          _HeroTile(
            Icons.light_mode_rounded,
            l.heroDiya,
            '/pooja',
            orange,
            art: 'assets/images/pooja/diya.jpg',
          ),
          _HeroTile(
            Icons.spa_rounded,
            l.poojaTilak,
            '/pooja',
            green,
            art: 'assets/images/pooja/mala.jpg',
          ),
          _HeroTile(
            Icons.flutter_dash_rounded,
            l.heroMorpankh,
            '/pooja',
            purple,
            art: 'assets/images/store/morpankh.jpg',
          ),
          _HeroTile(
            Icons.temple_hindu_rounded,
            l.heroMurti,
            '/pooja',
            orange,
            art: 'assets/images/store/idols.jpg',
          ),
        ],
      ),
      _HeroTab(
        tab: l.heroTabPandit,
        title: l.heroPanditTitle,
        subtitle: l.heroPanditSub,
        image: 'assets/images/pandit/hero.jpg',
        artAlign: const Alignment(-0.15, 0),
        icon: Icons.self_improvement_rounded,
        photos: const ['temple', 'banke-bihari', 'prem-mandir'],
        cta: l.panditJi,
        route: '/pandit',
        tiles: [
          _HeroTile(
            Icons.local_fire_department_rounded,
            l.panditPuja,
            '/pandit',
            orange,
            art: 'assets/images/pandit/puja.jpg',
          ),
          _HeroTile(
            Icons.menu_book_rounded,
            l.panditPath,
            '/pandit',
            purple,
            art: 'assets/images/pandit/path.jpg',
          ),
          _HeroTile(
            Icons.whatshot_rounded,
            l.heroHavan,
            '/pandit',
            orange,
            art: 'assets/images/store/havan.jpg',
          ),
          _HeroTile(
            Icons.auto_awesome_rounded,
            l.heroKundli,
            '/pandit',
            blue,
            art: 'assets/images/pandit/jyotish.jpg',
          ),
          _HeroTile(
            Icons.back_hand_rounded,
            l.panditPalmistry,
            '/pandit',
            green,
            art: 'assets/images/pandit/palmistry.jpg',
          ),
          _HeroTile(
            Icons.brightness_4_rounded,
            l.panditAstrology,
            '/pandit',
            purple,
            art: 'assets/images/pandit/astrology.jpg',
          ),
        ],
      ),
    ];
    return Column(
      children: [
        const ChantBanner(),
        const SizedBox(height: 10),
        SizedBox(
          height: 236,
          child: PageView.builder(
            controller: _pages,
            itemCount: tabs.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _HeroPanel(tab: tabs[i]),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < tabs.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _index ? TnColors.saffron : TnColors.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.tab});
  final _HeroTab tab;

  @override
  Widget build(BuildContext context) {
    Widget photo(String name, double angle, double left, double bottom) => Positioned(
      left: left,
      bottom: bottom,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 52,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(color: Color(0x401C3C6B), blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
          padding: const EdgeInsets.all(2.5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset('assets/images/canva/$name.jpg', fit: BoxFit.cover),
          ),
        ),
      ),
    );
    // Showcase only (client brief): neither the banner nor its tiles open anything.
    // Swiping still changes banners because the PageView handles the drag.
    return IgnorePointer(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: TnColors.line),
          boxShadow: const [
            BoxShadow(color: Color(0x1F1C3C6B), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, box) {
            final art = box.maxWidth * 0.46;
            return Stack(
              children: [
                // Every banner's art fades into the white card on its left edge, so no
                // picture shows a hard square border whatever its own background is.
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: art,
                  child: Image.asset(tab.image, fit: BoxFit.cover, alignment: tab.artAlign),
                ),
                // White wash from the card's colour to clear over the art's left part. It
                // starts a few pixels left of the art so no edge line shows on any renderer.
                Positioned(
                  left: box.maxWidth - art - 3,
                  top: 0,
                  bottom: 0,
                  width: art * 0.42,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white, Colors.white, Color(0x66FFFFFF), Color(0x00FFFFFF)],
                        stops: [0, 0.18, 0.55, 1],
                      ),
                    ),
                  ),
                ),
                photo(tab.photos[0], -0.14, box.maxWidth - art + 38, 8),
                photo(tab.photos[1], 0, box.maxWidth - art + 76, 4),
                photo(tab.photos[2], 0.14, box.maxWidth - art + 112, 10),
                Padding(
                  padding: EdgeInsets.fromLTRB(14, 12, art - 30, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and subtitle stop where the art begins, so text never runs
                      // over the picture.
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    tab.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Cormorant',
                                      color: TnColors.navy,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(tab.icon, color: TnColors.saffron, size: 20),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tab.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Cormorant',
                                color: TnColors.ink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.zero,
                        child: GridView.count(
                          // Four tiles sit in a compact 2×2 of wide chips so they never run
                          // into the photos on the right.
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          mainAxisSpacing: 7,
                          crossAxisSpacing: 7,
                          childAspectRatio: 1.18,
                          children: [
                            for (final (i, t) in tab.tiles.take(6).indexed)
                              _HeroTileView(tile: t, index: i),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Display-only banner tile that gently floats; tiles bob out of phase so the
/// banner feels alive (client brief: "enko move me lekar aao").
class _HeroTileView extends StatefulWidget {
  const _HeroTileView({required this.tile, required this.index});
  final _HeroTile tile;
  final int index;

  @override
  State<_HeroTileView> createState() => _HeroTileViewState();
}

class _HeroTileViewState extends State<_HeroTileView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final icon = tile.art != null
        ? Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tile.color.withValues(alpha: 0.5), width: 1.5),
              image: DecorationImage(image: AssetImage(tile.art!), fit: BoxFit.cover),
            ),
          )
        : Icon(tile.icon, color: tile.color, size: 22);
    final label = Text(
      tile.label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontFamily: 'Cormorant',
        fontSize: 12,
        height: 1.0,
        fontWeight: FontWeight.w700,
        color: TnColors.navy,
      ),
    );
    final box = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TnColors.line),
        boxShadow: const [BoxShadow(color: Color(0x141C3C6B), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [icon, const SizedBox(height: 3), label],
      ),
    );
    // Not a button: taps fall through to the banner.
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 450 + widget.index * 120),
        curve: Curves.easeOutBack,
        builder: (_, appear, child) => Opacity(
          opacity: appear.clamp(0, 1),
          child: Transform.scale(scale: 0.8 + 0.2 * appear, child: child),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final t = (_c.value + widget.index * 0.17) * 2 * math.pi;
            return Transform.translate(
              offset: Offset(0, math.sin(t) * 2.5),
              child: Transform.rotate(angle: math.sin(t) * 0.012, child: child),
            );
          },
          child: box,
        ),
      ),
    );
  }
}

/// Planner entry point: "Plan Your Yatra" card with the six things the planner asks for.
class _GroupYatraCard extends StatelessWidget {
  const _GroupYatraCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final feats = <(IconData, String, Color)>[
      (Icons.groups_rounded, l.planTravellers, const Color(0xFF7B4FC9)),
      (Icons.event_available_rounded, l.planDateDays, const Color(0xFF1C6FD1)),
      (Icons.hotel_rounded, l.stay, TnColors.navy),
      (Icons.directions_bus_rounded, l.planTravel, const Color(0xFF7B4FC9)),
      (Icons.tune_rounded, l.planPace, TnColors.saffron),
      (Icons.place_rounded, l.planStops, const Color(0xFF2E8B57)),
    ];
    return GestureDetector(
      onTap: () => context.push('/guide/planner'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: TnColors.line),
          boxShadow: const [
            BoxShadow(color: Color(0x1F1C3C6B), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              width: 170,
              height: 120,
              child: ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  colors: [Colors.transparent, Colors.black],
                  stops: [0, 0.5],
                ).createShader(r),
                blendMode: BlendMode.dstIn,
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.transparent, Colors.black],
                    stops: [0, 0.4],
                  ).createShader(r),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset('assets/images/canva/prem-mandir.jpg', fit: BoxFit.cover),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF0FA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_month_rounded, color: TnColors.saffron, size: 15),
                        const SizedBox(width: 5),
                        Text(
                          l.aiTripPlanner,
                          style: const TextStyle(
                            fontFamily: 'Cormorant',
                            color: TnColors.navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.planYourYatra,
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      color: TnColors.ink,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: 70),
                    child: Text(
                      l.planYourYatraSub,
                      style: const TextStyle(
                        fontFamily: 'Cormorant',
                        color: TnColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final (i, f) in feats.indexed) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 64,
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: TnColors.line),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(f.$1, color: f.$3, size: 21),
                                const SizedBox(height: 3),
                                Text(
                                  f.$2,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Cormorant',
                                    fontSize: 11,
                                    height: 1.0,
                                    fontWeight: FontWeight.w700,
                                    color: TnColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: TnColors.navy,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          l.planYourYatra,
                          style: const TextStyle(
                            fontFamily: 'Cormorant',
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal strip of reel covers; tap opens the reels feed.
class _ReelsStrip extends ConsumerWidget {
  const _ReelsStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(reelsFeedProvider(forYouFeed)).value?.data ?? const <ReelResponse>[];
    if (reels.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: reels.length.clamp(0, 10),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final r = reels[i];
          return GestureDetector(
            onTap: () => context.push('/reels'),
            child: Container(
              width: 112,
              decoration: BoxDecoration(
                color: TnColors.night,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (r.posterUrl != null)
                    Image(
                      image: CachedNetworkImageProvider(r.posterUrl!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0, 0.2),
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 22),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@${r.creator.displayName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.favorite_rounded, color: Colors.white70, size: 12),
                            const SizedBox(width: 3),
                            Text(
                              '${r.likeCount >= 1000 ? '${(r.likeCount / 1000).toStringAsFixed(1)}K' : r.likeCount}',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Entry to the Yatra Journey: ride a yatra stop by stop with a voice guide.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GestureDetector(
      onTap: () => context.push('/journey'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        height: 112,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x261C3C6B), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/canva/krishna-planner.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xF20C1A30), Color(0x990C1A30), Color(0x000C1A30)],
                  stops: [0, 0.45, 0.7],
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: 14,
              right: 140,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.yatraJourney,
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.yatraJourneySub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.25),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Text('🛺 🛕 🪔', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 8),
                      Text(
                        '${l.journeyStart} →',
                        style: const TextStyle(
                          color: TnColors.accentSoft,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
