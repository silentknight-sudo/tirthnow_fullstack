import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../chant/data/community_chants.dart';
import '../../chant/data/japa_store.dart';

/// Home jaap banner: Radhe Radhe / Ram tabs with the community total, your total and
/// today's count. Start chants aloud with the phone's voice and counts each recitation
/// automatically (a steady timer keeps counting if the device has no voice); Stop ends it.
class ChantBanner extends ConsumerStatefulWidget {
  const ChantBanner({super.key});

  @override
  ConsumerState<ChantBanner> createState() => _ChantBannerState();
}

class _Mode {
  const _Mode(this.key, this.chantId, this.art, this.place, this.spoken);
  final String key;
  final String spoken;
  final String chantId;
  final String art;
  final String place;
}

const _modes = [
  _Mode('radhe', 'radhe-radhe', 'assets/images/chant/radha-krishna.jpg', 'वृंदावन', 'राधे राधे'),
  _Mode('ram', 'ram-ram', 'assets/images/chant/ram.jpg', 'अयोध्या', 'राम राम'),
];

class _ChantBannerState extends ConsumerState<ChantBanner> with SingleTickerProviderStateMixin {
  int _tab = 0;
  bool _active = false;
  bool _paused = false;

  bool get _running => _active && !_paused;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    lowerBound: 0.92,
    upperBound: 1,
    value: 1,
  );

  final _tts = FlutterTts();
  Timer? _fallback;
  Timer? _watchdog;

  @override
  void initState() {
    super.initState();
    _tts
      ..setCompletionHandler(_recited)
      ..setErrorHandler((_) => _useTimer());
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _watchdog?.cancel();
    unawaited(_tts.stop());
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    _watchdog?.cancel();
    // No completion within 5 s means the device cannot speak: keep counting on a timer.
    _watchdog = Timer(const Duration(seconds: 5), _useTimer);
    try {
      await _tts.speak(_modes[_tab].spoken);
    } on Object {
      _useTimer();
    }
  }

  void _recited() {
    if (!mounted || !_running || _fallback != null) return;
    _watchdog?.cancel();
    _chant();
    Future<void>.delayed(const Duration(milliseconds: 200), () {
      if (mounted && _running && _fallback == null) unawaited(_speak());
    });
  }

  void _useTimer() {
    if (!mounted || !_running || _fallback != null) return;
    _watchdog?.cancel();
    _fallback = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (mounted && _running) _chant();
    });
  }

  Future<void> _start() async {
    setState(() {
      _active = true;
      _paused = false;
    });
    try {
      final ok = await _tts.isLanguageAvailable('hi-IN');
      await _tts.setLanguage(ok == true ? 'hi-IN' : 'en-IN');
      await _tts.setSpeechRate(0.45);
    } on Object {
      // Default voice.
    }
    await _speak();
  }

  void _stop() {
    _fallback?.cancel();
    _fallback = null;
    _watchdog?.cancel();
    unawaited(_tts.stop());
    if (mounted) {
      setState(() {
        _active = false;
        _paused = false;
      });
    }
    unawaited(ref.read(communityChantsProvider.notifier).flush());
  }

  /// Pause keeps the session (and today's count); Play continues where it stopped.
  void _pauseOrPlay() {
    if (_paused) {
      setState(() => _paused = false);
      unawaited(_speak());
      return;
    }
    _fallback?.cancel();
    _fallback = null;
    _watchdog?.cancel();
    unawaited(_tts.stop());
    setState(() => _paused = true);
    unawaited(ref.read(communityChantsProvider.notifier).flush());
  }

  /// Switches between Radhe Radhe and Ram; a running session carries on with the new chant.
  void _switchChant() {
    unawaited(ref.read(communityChantsProvider.notifier).flush());
    setState(() => _tab = (_tab + 1) % _modes.length);
    if (_running && _fallback == null) {
      unawaited(_tts.stop().then((_) => _speak()));
    }
  }

  void _chant() {
    final m = _modes[_tab];
    ref.read(japaProvider.notifier).step(m.chantId, 108);
    ref.read(communityChantsProvider.notifier).add(m.key);
    unawaited(HapticFeedback.selectionClick());
    unawaited(_pulse.reverse().then((_) => _pulse.forward()));
  }

  void _toggle() => _active ? _stop() : unawaited(_start());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final community = ref.watch(communityChantsProvider);
    final japa = ref.watch(japaProvider);
    final m = _modes[_tab];
    final mine = japa.of(m.chantId, 108);
    final names = [l.chantRadhe, l.chantRam];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [TnColors.navy, TnColors.night],
            ),
            border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.45)),
            boxShadow: const [
              BoxShadow(color: Color(0x331C3C6B), blurRadius: 12, offset: Offset(0, 5)),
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
                          onTap: () {
                            if (i != _tab) _switchChant();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == _tab ? TnColors.saffron : Colors.transparent,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Text(
                              '${names[i]} (${compactCount(community[_modes[i].key] ?? 0)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 104,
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
                                  colors: [Color(0x00000000), Color(0xB30C1A30)],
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
                                  fontSize: 20,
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
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          Text(
                            !_active
                                ? l.chantTodays
                                : _paused
                                ? l.chantPaused
                                : l.chantAutoOn,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 11.5),
                          ),
                          if (!_active)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _toggle,
                                style: FilledButton.styleFrom(
                                  backgroundColor: TnColors.saffron,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  minimumSize: const Size(0, 34),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  l.chantStartBtn,
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            )
                          else
                            Row(
                              children: [
                                _Ctl(
                                  icon: _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                  label: _paused ? l.chantResume : l.chantPause,
                                  primary: true,
                                  onTap: _pauseOrPlay,
                                ),
                                const SizedBox(width: 6),
                                _Ctl(
                                  icon: Icons.swap_horiz_rounded,
                                  label: l.chantSwitch,
                                  onTap: _switchChant,
                                ),
                                const SizedBox(width: 6),
                                _Ctl(icon: Icons.stop_rounded, label: l.chantStopBtn, onTap: _stop),
                              ],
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

/// Compact control under the count while a session runs.
class _Ctl extends StatelessWidget {
  const _Ctl({required this.icon, required this.label, required this.onTap, this.primary = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Tooltip(
      message: label,
      child: Material(
        color: primary ? TnColors.saffron : const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(height: 34, child: Icon(icon, color: Colors.white, size: 22)),
        ),
      ),
    ),
  );
}
