import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../chant/data/community_chants.dart';
import '../../chant/data/japa_store.dart';

/// Home jaap banner: Radhe Radhe / Ram tabs with the community total, your total and
/// today's count. Start turns the banner into a counter (tap anywhere), Stop ends it.
class ChantBanner extends ConsumerStatefulWidget {
  const ChantBanner({super.key});

  @override
  ConsumerState<ChantBanner> createState() => _ChantBannerState();
}

class _Mode {
  const _Mode(this.key, this.chantId, this.art, this.place);
  final String key;
  final String chantId;
  final String art;
  final String place;
}

const _modes = [
  _Mode('radhe', 'radhe-radhe', 'assets/images/chant/radha-krishna.jpg', 'वृंदावन'),
  _Mode('ram', 'ram-ram', 'assets/images/chant/ram.jpg', 'अयोध्या'),
];

class _ChantBannerState extends ConsumerState<ChantBanner> with SingleTickerProviderStateMixin {
  int _tab = 0;
  bool _active = false;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    lowerBound: 0.92,
    upperBound: 1,
    value: 1,
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _chant() {
    final m = _modes[_tab];
    ref.read(japaProvider.notifier).step(m.chantId, 108);
    ref.read(communityChantsProvider.notifier).add(m.key);
    unawaited(HapticFeedback.selectionClick());
    unawaited(_pulse.reverse().then((_) => _pulse.forward()));
  }

  void _toggle() {
    setState(() => _active = !_active);
    if (!_active) unawaited(ref.read(communityChantsProvider.notifier).flush());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final community = ref.watch(communityChantsProvider);
    final goal = ref.read(communityChantsProvider.notifier).goal;
    final japa = ref.watch(japaProvider);
    final m = _modes[_tab];
    final mine = japa.of(m.chantId, 108);
    final names = [l.chantRadhe, l.chantRam];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: _active ? _chant : null,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF0A04B), TnColors.saffron, Color(0xFFC0561B)],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x40C0561B), blurRadius: 14, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tabs with community totals.
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0x66FFFFFF)),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _modes.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _tab = i;
                            _active = false;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == _tab ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Text(
                              '${names[i]} (${compactCount(community[_modes[i].key] ?? 0)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: i == _tab ? const Color(0xFFC0561B) : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.chantContribute(names[_tab], compactCount(goal)),
                style: const TextStyle(color: Colors.white, fontSize: 11.5),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  minHeight: 5,
                  value: goal == 0 ? 0 : ((community[m.key] ?? 0) / goal).clamp(0, 1).toDouble(),
                  backgroundColor: const Color(0x40FFFFFF),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 150,
                child: Row(
                  children: [
                    // Art with the place name.
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              m.art,
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.6),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0x00000000), Color(0xB3803010)],
                                  stops: [0.45, 1],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              bottom: 6,
                              child: Text(
                                m.place,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  shadows: [Shadow(color: Color(0x80000000), blurRadius: 6)],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Counts and Start / Stop.
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => context.push('/chant/c/${m.chantId}'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0x33FFFFFF),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0x66FFFFFF)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      l.chantYourTotal(mine.total),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.north_east_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ScaleTransition(
                            scale: _pulse,
                            child: Text(
                              '${mine.today}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                height: 1,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          Text(
                            _active ? l.chantTapAnywhere : l.chantTodays,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 11.5),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _toggle,
                              style: FilledButton.styleFrom(
                                backgroundColor: _active ? TnColors.navy : Colors.white,
                                foregroundColor: _active ? Colors.white : const Color(0xFFC0561B),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                _active ? l.chantStopBtn : l.chantStartBtn,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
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
