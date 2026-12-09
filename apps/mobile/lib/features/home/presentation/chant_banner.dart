import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../chant/data/chants.dart';
import '../../chant/data/community_chants.dart';
import '../../chant/data/jaap_music.dart';
import '../../chant/data/japa_store.dart';
import '../../chant/presentation/chant_widgets.dart';

/// Home jaap banner: Radhe Radhe / Ram tabs with the community total, your total and
/// today's count. Start chants aloud with the phone's voice and counts each recitation
/// automatically (a steady timer keeps counting if the device has no voice); Stop ends it.
class ChantBanner extends ConsumerStatefulWidget {
  const ChantBanner({super.key});

  @override
  ConsumerState<ChantBanner> createState() => _ChantBannerState();
}

/// The banner's playlist: every jaap in the catalogue, Radhe Radhe and Ram first.
/// Previous / Next move through it like tracks in a music player.
final List<Chant> _playlist = [
  for (final id in ['radhe-radhe', 'ram-ram']) chants.firstWhere((c) => c.id == id),
  ...chants.where((c) => c.id != 'radhe-radhe' && c.id != 'ram-ram'),
];

/// Community totals exist for these two chants only.
const _communityKey = {'radhe-radhe': 'radhe', 'ram-ram': 'ram'};
const _place = {'radhe-radhe': 'वृंदावन', 'ram-ram': 'अयोध्या'};

class _ChantBannerState extends ConsumerState<ChantBanner> with SingleTickerProviderStateMixin {
  int _idx = 0;
  Chant get _cur => _playlist[_idx];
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

  /// Plays a chant's kirtan track when it has one (see jaap_music.dart).
  final _player = AudioPlayer();
  StreamSubscription<Duration>? _positionSub;
  double _lastPos = 0;
  String? _loaded;

  @override
  void initState() {
    super.initState();
    _tts
      ..setCompletionHandler(_recited)
      ..setErrorHandler((_) => _useTimer());
    unawaited(_player.setReleaseMode(ReleaseMode.loop));
    _positionSub = _player.onPositionChanged.listen(_onPosition);
  }

  /// Counts one recitation for each cue the track has passed since the last update,
  /// including across the loop back to the start.
  void _onPosition(Duration d) {
    final track = jaapTracks[_cur.id];
    if (track == null || !_running) return;
    final p = d.inMilliseconds / 1000;
    final from = _lastPos;
    _lastPos = p;
    final passed = p >= from
        ? track.cues.where((c) => c > from && c <= p).length
        : track.cues.where((c) => c > from).length + track.cues.where((c) => c <= p).length;
    for (var i = 0; i < passed; i++) {
      _chant();
    }
  }

  Future<void> _playMusic(JaapTrack track) async {
    _watchdog?.cancel();
    try {
      if (_loaded != track.asset) {
        await _player.stop();
        _lastPos = 0;
        await _player.setSource(AssetSource(track.asset));
        _loaded = track.asset;
      }
      await _player.resume();
    } on Object {
      _loaded = null;
      _useTimer();
    }
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _watchdog?.cancel();
    unawaited(_tts.stop());
    unawaited(_positionSub?.cancel());
    unawaited(_player.dispose());
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    final track = jaapTracks[_cur.id];
    if (track != null) return _playMusic(track);
    _watchdog?.cancel();
    // No completion within 5 s means the device cannot speak: keep counting on a timer.
    // Long mantras get more time before falling back.
    final spoken = _cur.text.replaceAll('\n', ' ');
    _watchdog = Timer(Duration(milliseconds: (spoken.length * 220).clamp(5000, 30000)), _useTimer);
    try {
      await _tts.speak(spoken);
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
    unawaited(_player.stop());
    _loaded = null;
    _lastPos = 0;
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
    unawaited(_player.pause());
    setState(() => _paused = true);
    unawaited(ref.read(communityChantsProvider.notifier).flush());
  }

  /// Moves to another chant in the playlist; a running session carries on with it.
  void _go(int index) {
    unawaited(ref.read(communityChantsProvider.notifier).flush());
    setState(() => _idx = index % _playlist.length);
    unawaited(HapticFeedback.lightImpact());
    if (_running && _fallback == null) {
      unawaited(_player.pause());
      unawaited(_tts.stop().then((_) => _speak()));
    }
  }

  void _next() => _go(_idx + 1);
  void _prev() => _go(_idx - 1 + _playlist.length);

  void _chant() {
    final c = _cur;
    ref.read(japaProvider.notifier).step(c.id, c.target);
    final key = _communityKey[c.id];
    if (key != null) ref.read(communityChantsProvider.notifier).add(key);
    unawaited(HapticFeedback.selectionClick());
    unawaited(_pulse.reverse().then((_) => _pulse.forward()));
  }

  void _toggle() => _active ? _stop() : unawaited(_start());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final community = ref.watch(communityChantsProvider);
    final japa = ref.watch(japaProvider);
    final c = _cur;
    final mine = japa.of(c.id, c.target);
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
              // Only the chant that is playing, with its community total when it has one.
              Builder(
                builder: (_) {
                  final key = _communityKey[c.id];
                  final name = switch (c.id) {
                    'radhe-radhe' => l.chantRadhe,
                    'ram-ram' => l.chantRam,
                    _ => c.roman.split('\n').first,
                  };
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: TnColors.saffron,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        key == null ? name : '$name (${compactCount(community[key] ?? 0)})',
                        key: ValueKey(c.id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 104,
                child: Row(
                  children: [
                    // Art with the place name.
                    Expanded(
                      child: GestureDetector(
                        // Swipe the art to change chant, like skipping a track.
                        onHorizontalDragEnd: (d) {
                          final v = d.primaryVelocity ?? 0;
                          if (v < -150) _next();
                          if (v > 150) _prev();
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                layoutBuilder: (cur, prev) =>
                                    Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                                child: SizedBox.expand(
                                  key: ValueKey(c.id),
                                  child: ChantArt(
                                    chant: c,
                                    radius: 0,
                                    alignment: const Alignment(0, -0.6),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0x99000000),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${_idx + 1}/${_playlist.length}',
                                    style: const TextStyle(color: Colors.white, fontSize: 10.5),
                                  ),
                                ),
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
                                right: 8,
                                bottom: 6,
                                child: Text(
                                  _place[c.id] ?? c.roman.split('\n').first,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: _place.containsKey(c.id) ? 20 : 14,
                                    fontWeight: FontWeight.w800,
                                    shadows: [
                                      const Shadow(color: Color(0x80000000), blurRadius: 6),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                            onTap: () => context.push('/chant/c/${c.id}'),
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
                          Row(
                            children: [
                              _Ctl(
                                icon: Icons.skip_previous_rounded,
                                label: l.chantPrev,
                                onTap: _prev,
                              ),
                              const SizedBox(width: 5),
                              _Ctl(
                                icon: !_active || _paused
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded,
                                label: !_active
                                    ? l.chantStartBtn
                                    : _paused
                                    ? l.chantResume
                                    : l.chantPause,
                                primary: true,
                                onTap: _active ? _pauseOrPlay : _toggle,
                              ),
                              const SizedBox(width: 5),
                              _Ctl(icon: Icons.skip_next_rounded, label: l.chantNext, onTap: _next),
                              if (_active) ...[
                                const SizedBox(width: 5),
                                _Ctl(icon: Icons.stop_rounded, label: l.chantStopBtn, onTap: _stop),
                              ],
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
