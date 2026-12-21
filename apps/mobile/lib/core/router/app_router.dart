import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai/presentation/guide_call_screen.dart';
import '../../features/ai/presentation/guide_screen.dart';
import '../../features/ai/presentation/planner_screen.dart';
import '../../features/auth/data/session_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/bookings/presentation/cab_screen.dart';
import '../../features/bookings/presentation/experience_screens.dart';
import '../../features/bookings/presentation/food_screens.dart';
import '../../features/bookings/presentation/hotels_screens.dart';
import '../../features/bookings/presentation/orders_screens.dart';
import '../../features/bookings/presentation/ride/ride_screen.dart';
import '../../features/catalog/presentation/temple_detail_screen.dart';
import '../../features/catalog/presentation/temples_screen.dart';
import '../../features/chadhava/presentation/chadhava_screen.dart';
import '../../features/chant/presentation/chant_counter_screen.dart';
import '../../features/chant/presentation/chant_hub_screen.dart';
import '../../features/chant/presentation/chant_list_screen.dart';
import '../../features/chant/presentation/my_japa_screen.dart';
import '../../features/content/presentation/aarti_screen.dart';
import '../../features/crowd/presentation/live_crowd_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/legal/legal_screens.dart';
import '../../features/live/presentation/live_darshan_screen.dart';
import '../../features/live/presentation/live_player_screen.dart';
import '../../features/nearby/presentation/nearby_temples_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/walkthrough_screen.dart';
import '../../features/panchang/presentation/panchang_screen.dart';
import '../../features/pandit/presentation/pandit_book_screen.dart';
import '../../features/pandit/presentation/pandit_screen.dart';
import '../../features/profile/presentation/contacts_screen.dart';
import '../../features/profile/presentation/create_creator_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/reels/presentation/my_reels_screen.dart';
import '../../features/reels/presentation/reel_composer_screen.dart';
import '../../features/reels/presentation/reels_screen.dart';
import '../../features/rewards/presentation/wallet_screen.dart';
import '../../features/safety/presentation/sos_screen.dart';
import '../../features/sankalp/presentation/abhishek_screen.dart';
import '../../features/sankalp/presentation/sankalp_screen.dart';
import '../../features/store/presentation/cart_screen.dart';
import '../../features/store/presentation/store_screen.dart';
import '../../features/travel/presentation/weather_screen.dart';
import '../../features/trips/presentation/family_screen.dart';
import '../../features/trips/presentation/trips_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Keeps the splash on screen briefly at launch so it is seen, not flashed.
final _splashHoldProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(milliseconds: 3200)),
);

/// Re-runs redirects when the session changes or the splash hold ends.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref
      ..listen(sessionProvider, (_, _) => notifyListeners())
      ..listen(_splashHoldProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionListenable(ref);
  ref.onDispose(refresh.dispose);
  String? afterSplash;
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final s = ref.read(sessionProvider);
      final atLogin = state.matchedLocation == '/login';
      if (s.restoring || ref.read(_splashHoldProvider).isLoading) {
        if (state.matchedLocation == '/splash') return null;
        // Remember a deep link so it opens after the splash.
        afterSplash = state.uri.toString();
        return '/splash';
      }
      // SOS must always be reachable, signed in or not.
      if (!s.signedIn && state.matchedLocation == '/sos') return null;
      if (!s.signedIn) return atLogin ? null : '/login';
      if (atLogin || state.matchedLocation == '/splash') {
        final target = afterSplash;
        afterSplash = null;
        return target != null && target != '/login' ? target : '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const _Splash()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/sos', builder: (_, _) => const SosScreen()),
      // Screens opened on top of any tab. Kept outside the shell so a push from
      // another full-screen page never lands on an empty branch.
      GoRoute(path: '/guide/planner', builder: (_, _) => const PlannerScreen()),
      GoRoute(path: '/guide/call', builder: (_, _) => const GuideCallScreen()),
      GoRoute(path: '/profile/contacts', builder: (_, _) => const ContactsScreen()),
      GoRoute(
        path: '/temples',
        builder: (_, _) => const TemplesScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => TempleDetailScreen(idOrSlug: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/book',
        // The Book hub screen was removed; its pages open on their own.
        redirect: (_, s) => s.uri.path == '/book' ? '/' : null,
        routes: [
          GoRoute(
            path: 'hotels',
            builder: (_, _) => const HotelsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => HotelDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(path: 'cabs', builder: (_, _) => const CabScreen()),
          GoRoute(
            path: 'ride/:id',
            builder: (_, st) => RideScreen(orderId: st.pathParameters['id']!),
          ),
          GoRoute(
            path: 'restaurants',
            builder: (_, _) => const RestaurantsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => RestaurantDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'experiences',
            builder: (_, _) => const ExperiencesScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => ExperienceDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'orders',
            builder: (_, _) => const OrdersScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => OrderDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/guide', builder: (_, _) => const GuideScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
        routes: [GoRoute(path: 'settings', builder: (_, _) => const NotificationSettingsScreen())],
      ),
      GoRoute(
        path: '/reels',
        builder: (_, _) => const _CreatorGate(child: ReelsScreen()),
        routes: [
          GoRoute(path: 'saved', builder: (_, _) => const ReelsScreen(saved: true)),
          GoRoute(
            path: 'new',
            builder: (_, _) => const _CreatorGate(child: ReelComposerScreen()),
          ),
          GoRoute(path: 'mine', builder: (_, _) => const MyReelsScreen()),
          GoRoute(
            path: 'creator',
            builder: (_, st) => MyReelsScreen(userId: st.uri.queryParameters['id']),
          ),
          GoRoute(
            path: 'tag',
            builder: (_, st) => ReelsScreen(hashtag: st.uri.queryParameters['t'] ?? 'braj'),
          ),
        ],
      ),
      GoRoute(
        path: '/live',
        builder: (_, _) => const LiveDarshanScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => LivePlayerScreen(channelId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/aarti',
        builder: (_, _) => const AartiListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => AartiDetailScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: '/pooja', builder: (_, _) => const StoreScreen()),
      GoRoute(path: '/chadhava', builder: (_, _) => const ChadhavaScreen()),
      GoRoute(path: '/sankalp', builder: (_, _) => const SankalpScreen()),
      GoRoute(path: '/abhishek', builder: (_, _) => const AbhishekScreen()),
      GoRoute(path: '/panchang', builder: (_, _) => const PanchangScreen()),
      GoRoute(path: '/chant', builder: (_, _) => const ChantHubScreen()),
      GoRoute(path: '/wallet', builder: (_, _) => const WalletScreen()),
      GoRoute(path: '/legal', builder: (_, _) => const LegalScreen()),
      GoRoute(
        path: '/legal/:doc',
        builder: (_, s) => LegalDocScreen(docKey: s.pathParameters['doc']!),
      ),
      GoRoute(
        path: '/chant/all',
        builder: (_, s) => ChantListScreen(favourites: s.uri.queryParameters['fav'] == '1'),
      ),
      GoRoute(path: '/chant/mine', builder: (_, _) => const MyJapaScreen()),
      GoRoute(
        path: '/chant/c/:id',
        builder: (_, s) => ChantCounterScreen(chantId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/pandit-ai', builder: (_, _) => const GuideCallScreen(pandit: true)),
      GoRoute(
        path: '/pandit',
        builder: (_, _) => const PanditScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => PanditBookScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/store',
        builder: (_, _) => const StoreScreen(),
        routes: [GoRoute(path: 'cart', builder: (_, _) => const CartScreen())],
      ),
      GoRoute(path: '/nearby', builder: (_, _) => const NearbyTemplesScreen()),
      GoRoute(path: '/journey', redirect: (_, _) => '/nearby'),
      GoRoute(path: '/crowd', builder: (_, _) => const LiveCrowdScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WalkthroughScreen()),
      GoRoute(path: '/people', redirect: (_, _) => '/crowd'),
      GoRoute(
        path: '/trips',
        builder: (_, _) => const TripsScreen(),
        routes: [GoRoute(path: 'family', builder: (_, _) => const FamilyScreen())],
      ),
      GoRoute(path: '/account/edit', builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: '/weather', builder: (_, _) => const WeatherScreen()),
      GoRoute(path: '/creator/create', builder: (_, _) => const CreateCreatorScreen()),
    ],
  );
});

class _Splash extends StatefulWidget {
  const _Splash();

  @override
  State<_Splash> createState() => _SplashState();
}

/// Logo pops in with a soft glow while a gentle "Radhe Radhe" welcome plays.
class _SplashState extends State<_Splash> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();
  // Marigold petals drifting down onto the joined hands (phool chadhana).
  late final AnimationController _petals = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();
  AudioPlayer? _player;

  /// The welcome greeting plays once per app launch, even if the splash is rebuilt.
  static bool _greeted = false;

  @override
  void initState() {
    super.initState();
    if (_greeted) return;
    _greeted = true;
    Future<void>.delayed(const Duration(milliseconds: 100), () async {
      if (!mounted) return;
      try {
        final p = _player = AudioPlayer();
        await p.play(AssetSource('audio/radhe_welcome.mp3'));
      } catch (_) {
        // Sound is a nicety; the splash works without it.
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    _petals.dispose();
    _player?.dispose();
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
                        height: 190,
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
                    child: Text(
                      '— ${l.brandTagline} —',
                      style: const TextStyle(
                        color: TnColors.navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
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
                      // Fade the cut-off wrists into the background.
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
                  l.splashSub,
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

/// Bottom navigation. SOS lives in the home header and the guide's app bar.
class _Shell extends ConsumerWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // New accounts (and guests) see Create Profile in the centre until they have a creator profile.
    final creator = ref.watch(hasCreatorProfileProvider).value ?? false;
    return Scaffold(
      body: shell,
      // Home · AI Guide · Reels · My Trips · Profile. Temples and Book
      // stay as branches, reached from Home's quick access.
      bottomNavigationBar: _BottomBar(
        index: switch (shell.currentIndex) {
          1 => 1,
          2 => 4,
          _ => 0,
        },
        onSelect: (i) {
          switch (i) {
            case 0:
              shell.goBranch(0, initialLocation: shell.currentIndex == 0);
            case 1:
              shell.goBranch(1, initialLocation: shell.currentIndex == 1);
            case 2:
              unawaited(context.push(creator ? '/reels' : '/creator/create'));
            case 3:
              unawaited(context.push('/trips'));
            default:
              shell.goBranch(2, initialLocation: shell.currentIndex == 2);
          }
        },
        items: [
          (Icons.home_outlined, Icons.home_rounded, l.navHome),
          (Icons.smart_toy_outlined, Icons.smart_toy_rounded, l.aiGuide),
          if (creator)
            (Icons.slow_motion_video_rounded, Icons.slow_motion_video_rounded, l.reels)
          else
            (Icons.person_add_alt_1_rounded, Icons.person_add_alt_1_rounded, l.createProfile),
          (Icons.luggage_outlined, Icons.luggage, l.myTrips),
          (Icons.person_outline_rounded, Icons.person_rounded, l.navProfile),
        ],
      ),
    );
  }
}

/// Bottom bar with a raised centre button (Book), as in the home design.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelect, required this.items});

  final int index;
  final ValueChanged<int> onSelect;
  final List<(IconData, IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final centre = items.length ~/ 2;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 16, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: items[i].$3,
                    child: InkResponse(
                      onTap: () => onSelect(i),
                      child: i == centre
                          ? _centre(items[i], selected: i == index)
                          : _item(items[i], selected: i == index),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item((IconData, IconData, String) item, {required bool selected}) {
    final color = selected ? TnColors.navy : TnColors.muted;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: selected ? TnColors.navy : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            selected ? item.$2 : item.$1,
            color: selected ? Colors.white : color,
            size: 22,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.$3,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _centre((IconData, IconData, String) item, {required bool selected}) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Transform.translate(
        offset: const Offset(0, -14),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [TnColors.navy, Color(0xFF27508A)]),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [
              BoxShadow(color: Color(0x401C3C6B), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: Icon(selected ? item.$2 : item.$1, color: Colors.white),
        ),
      ),
      Transform.translate(
        offset: const Offset(0, -10),
        child: Text(
          item.$3,
          style: TextStyle(
            fontSize: 11,
            color: selected ? TnColors.navy : TnColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

/// Reels (watching and posting) need a creator profile; until then show the create flow.
class _CreatorGate extends ConsumerWidget {
  const _CreatorGate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(hasCreatorProfileProvider)
      .when(
        data: (ok) => ok ? child : const CreateCreatorScreen(),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => const CreateCreatorScreen(),
      );
}

/// Petals fall from above, sway, spin and settle at the hands' base.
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
      // Start spread above, end gathered near the centre bottom (the offering).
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
