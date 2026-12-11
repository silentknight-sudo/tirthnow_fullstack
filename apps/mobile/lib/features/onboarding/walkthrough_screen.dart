import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';

/// Remembers that the feature tour was shown (once per install).
class WalkthroughStore {
  const WalkthroughStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _key = 'walkthrough_seen_v1';

  Future<bool> seen() async {
    try {
      return await _storage.read(key: _key) != null;
    } on Object {
      return true; // No storage (tests, odd devices): never block the app.
    }
  }

  Future<void> markSeen() async {
    try {
      await _storage.write(key: _key, value: '1');
    } on Object {
      // Ignore: worst case the tour shows again.
    }
  }
}

final walkthroughStoreProvider = Provider<WalkthroughStore>((_) => const WalkthroughStore());

/// Invisible widget on Home: opens the tour the first time a user lands there.
class WalkthroughLauncher extends ConsumerStatefulWidget {
  const WalkthroughLauncher({super.key});

  @override
  ConsumerState<WalkthroughLauncher> createState() => _WalkthroughLauncherState();
}

class _WalkthroughLauncherState extends ConsumerState<WalkthroughLauncher> {
  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    final store = ref.read(walkthroughStoreProvider);
    if (await store.seen() || !mounted) return;
    await store.markSeen();
    if (mounted) unawaited(context.push('/welcome'));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _Step {
  const _Step(this.art, this.icon, this.title, this.body, this.route);
  final String art;
  final IconData icon;
  final String title;
  final String body;
  final String? route;
}

List<_Step> _steps(AppLocalizations l) => [
  _Step(
    'assets/images/temples/banke-bihari.jpg',
    Icons.temple_hindu_rounded,
    l.tourTemplesTitle,
    l.tourTemplesBody,
    '/temples',
  ),
  _Step(
    'assets/images/temples/prem-mandir.jpg',
    Icons.groups_rounded,
    l.tourCrowdTitle,
    l.tourCrowdBody,
    '/crowd',
  ),
  _Step(
    'assets/images/canva/guide-avatar.jpg',
    Icons.auto_awesome_rounded,
    l.tourGuideTitle,
    l.tourGuideBody,
    '/guide',
  ),
  _Step(
    'assets/images/chant/radha-krishna.jpg',
    Icons.music_note_rounded,
    l.tourJaapTitle,
    l.tourJaapBody,
    '/aarti',
  ),
  _Step(
    'assets/images/chadhava/banner.jpg',
    Icons.local_florist_rounded,
    l.tourChadhavaTitle,
    l.tourChadhavaBody,
    '/chadhava',
  ),
  _Step(
    'assets/images/canva/stay.jpg',
    Icons.luggage_rounded,
    l.tourBookTitle,
    l.tourBookBody,
    '/book',
  ),
  _Step(
    'assets/images/pandit/puja.jpg',
    Icons.self_improvement_rounded,
    l.tourPanditTitle,
    l.tourPanditBody,
    '/pandit',
  ),
  _Step(
    'assets/images/canva/hero-travel.jpg',
    Icons.shield_rounded,
    l.tourSafetyTitle,
    l.tourSafetyBody,
    '/trips',
  ),
];

/// Full-screen tour of the main features, shown once after the first sign-in
/// (and from Profile → App tour).
class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  final _pages = PageController();
  int _i = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = _steps(l);
    final last = _i == steps.length - 1;
    return Scaffold(
      backgroundColor: TnColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', height: 34),
                  const SizedBox(width: 8),
                  Text(
                    '${_i + 1} / ${steps.length}',
                    style: const TextStyle(color: TnColors.muted, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  if (!last) TextButton(onPressed: _close, child: Text(l.tourSkip)),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: steps.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) => _Page(
                  step: steps[i],
                  onTry: steps[i].route == null
                      ? null
                      : () {
                          final r = steps[i].route!;
                          final router = GoRouter.of(context);
                          _close();
                          // Tabs of the bottom bar are switched with go(); other screens open on top.
                          if (const {'/temples', '/book', '/guide'}.contains(r)) {
                            router.go(r);
                          } else {
                            unawaited(router.push(r));
                          }
                        },
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var k = 0; k < steps.length; k++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: k == _i ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: k == _i ? TnColors.saffron : TnColors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: last
                    ? _close
                    : () => _pages.nextPage(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                      ),
                child: Text(last ? l.tourStart : l.tourNext, style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.step, required this.onTry});

  final _Step step;
  final VoidCallback? onTry;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final art = (box.maxHeight * 0.55).clamp(200.0, 380.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 12),
            SizedBox(
              height: art,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x331C3C6B),
                            blurRadius: 30,
                            offset: Offset(0, 14),
                          ),
                        ],
                        image: DecorationImage(image: AssetImage(step.art), fit: BoxFit.cover),
                      ),
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x00000000), Color(0x990C1A30)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -26,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: TnColors.saffron,
                        shape: BoxShape.circle,
                        border: Border.all(color: TnColors.paper, width: 4),
                        boxShadow: const [
                          BoxShadow(color: Color(0x40C9692A), blurRadius: 14, offset: Offset(0, 6)),
                        ],
                      ),
                      child: Icon(step.icon, color: Colors.white, size: 30),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 44),
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: TnColors.navy,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              step.body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.45, color: TnColors.muted),
            ),
            if (onTry != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onTry,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(context.l10n.tourTryIt),
              ),
            ],
          ],
        ),
      );
    },
  );
}
