import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/chants.dart';
import '../data/japa_store.dart';
import 'chant_widgets.dart';

/// Mala counter for one chant: tap the mala (or +1) to count, -1, reset, set a target,
/// chant aloud with the phone's voice (each recitation counts), and a session timer.
class ChantCounterScreen extends ConsumerStatefulWidget {
  const ChantCounterScreen({required this.chantId, super.key});
  final String chantId;

  @override
  ConsumerState<ChantCounterScreen> createState() => _ChantCounterScreenState();
}

class _ChantCounterScreenState extends ConsumerState<ChantCounterScreen>
    with SingleTickerProviderStateMixin {
  late Chant _chant = chantById(widget.chantId);
  final _tts = FlutterTts();
  bool _aloud = false;
  bool _vibrate = true;
  int _timerMin = 0;
  Timer? _timer;
  DateTime? _endsAt;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    lowerBound: 0.94,
    upperBound: 1,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _tts
      ..setCompletionHandler(_onRecited)
      ..setCancelHandler(() {})
      ..setErrorHandler((_) => _stopAloud());
  }

  @override
  void didUpdateWidget(ChantCounterScreen old) {
    super.didUpdateWidget(old);
    if (old.chantId != widget.chantId) _chant = chantById(widget.chantId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_tts.stop());
    _pulse.dispose();
    super.dispose();
  }

  JapaStore get _store => ref.read(japaProvider.notifier);

  void _count(int by) {
    final done = _store.step(_chant.id, _chant.target, by: by);
    if (by > 0) {
      unawaited(_pulse.reverse().then((_) => _pulse.forward()));
      if (_vibrate) {
        unawaited(done ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick());
      }
    }
    if (done && mounted) showSnack(context, context.l10n.chantMalaComplete);
  }

  Future<void> _startAloud() async {
    try {
      final ok = await _tts.isLanguageAvailable('hi-IN');
      await _tts.setLanguage(ok == true ? 'hi-IN' : 'en-IN');
      await _tts.setSpeechRate(0.42);
    } on Object {
      // Fall back to the default voice.
    }
    if (_timerMin > 0) {
      _endsAt = DateTime.now().add(Duration(minutes: _timerMin));
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (DateTime.now().isAfter(_endsAt!)) {
          unawaited(_stopAloud());
        } else {
          setState(() {});
        }
      });
    }
    setState(() => _aloud = true);
    await _tts.speak(_chant.text.replaceAll('\n', ' '));
  }

  Future<void> _stopAloud() async {
    _timer?.cancel();
    _endsAt = null;
    if (mounted) setState(() => _aloud = false);
    await _tts.stop();
  }

  void _onRecited() {
    if (!mounted || !_aloud) return;
    _count(1);
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (mounted && _aloud) unawaited(_tts.speak(_chant.text.replaceAll('\n', ' ')));
    });
  }

  void _switch(int dir) {
    final i = chants.indexOf(_chant);
    unawaited(_stopAloud());
    setState(() => _chant = chants[(i + dir) % chants.length]);
  }

  Future<void> _pickTarget(int current) async {
    final l = context.l10n;
    final v = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.chantSetTarget, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in const [11, 21, 27, 54, 108, 1008])
                    ChoiceChip(
                      label: Text('$t'),
                      selected: t == current,
                      onSelected: (_) => Navigator.pop(ctx, t),
                      selectedColor: TnColors.navy,
                      labelStyle: TextStyle(
                        color: t == current ? Colors.white : TnColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                      showCheckmark: false,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (v != null) _store.setTarget(_chant.id, _chant.target, v);
  }

  Future<void> _pickTimer() async {
    final l = context.l10n;
    final v = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in const [0, 5, 10, 15, 30])
              ListTile(
                title: Text(m == 0 ? l.chantTimerOff : l.chantMinutes(m)),
                trailing: m == _timerMin
                    ? const Icon(Icons.check_rounded, color: TnColors.saffron)
                    : null,
                onTap: () => Navigator.pop(ctx, m),
              ),
          ],
        ),
      ),
    );
    if (v != null) setState(() => _timerMin = v);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final japa = ref.watch(japaProvider);
    final p = japa.of(_chant.id, _chant.target);
    final fav = japa.favourites.contains(_chant.id);
    final left = _endsAt?.difference(DateTime.now());
    return Scaffold(
      backgroundColor: TnColors.night,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(l.chantCounter, style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            tooltip: l.chantFavourites,
            onPressed: () => _store.toggleFavourite(_chant.id),
            icon: Icon(
              fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: fav ? TnColors.saffron : Colors.white,
            ),
          ),
          IconButton(
            tooltip: l.chantShare,
            onPressed: () => SharePlus.instance.share(
              ShareParams(text: l.chantShareText(_chant.roman.split('\n').first, p.total)),
            ),
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [TnColors.navy, TnColors.night],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final ring = (box.maxHeight * 0.36).clamp(200.0, 270.0);
              return Column(
                children: [
                  const SizedBox(height: kToolbarHeight - 8),
                  // Deity art fading into the background.
                  SizedBox(
                    height: box.maxHeight * 0.2,
                    width: double.infinity,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF000000), Color(0x00000000)],
                        stops: [0.55, 1],
                      ).createShader(r),
                      child: ChantArt(chant: _chant, radius: 0),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        _Round(icon: Icons.chevron_left_rounded, onTap: () => _switch(-1)),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _chant.text,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: TnColors.accentSoft,
                                  fontSize: _chant.text.length > 40 ? 16 : 24,
                                  fontWeight: FontWeight.w800,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_chant.roman.split('\n').first} · ${_chant.deityName(lang)}',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        _Round(icon: Icons.chevron_right_rounded, onTap: () => _switch(1)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Step(label: '-1', onTap: () => _count(-1)),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => _count(1),
                          child: ScaleTransition(
                            scale: _pulse,
                            child: Semantics(
                              button: true,
                              label: '${l.chantCount} ${p.count}',
                              child: MalaRing(
                                size: ring,
                                progress: p.count / p.target,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l.chantCount,
                                      style: const TextStyle(
                                        color: Color(0xCCFFFFFF),
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${p.count}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 54,
                                        fontWeight: FontWeight.w800,
                                        height: 1.05,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    Text(
                                      '/ ${p.target}',
                                      style: const TextStyle(
                                        color: TnColors.accentSoft,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l.chantMalas(p.malas),
                                      style: const TextStyle(
                                        color: Color(0x99FFFFFF),
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _Step(label: '+1', onTap: () => _count(1)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      children: [
                        _Action(
                          icon: Icons.restart_alt_rounded,
                          label: l.chantReset,
                          onTap: () => _store.reset(_chant.id, _chant.target),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _aloud ? _stopAloud : _startAloud,
                          child: Container(
                            width: 74,
                            height: 74,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [TnColors.accentSoft, TnColors.saffron],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: TnColors.saffron.withValues(alpha: 0.5),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Icon(
                              _aloud ? Icons.stop_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 42,
                            ),
                          ),
                        ),
                        const Spacer(),
                        _Action(
                          icon: Icons.track_changes_rounded,
                          label: l.chantSetTarget,
                          onTap: () => _pickTarget(p.target),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _aloud
                        ? (left == null
                              ? l.chantAloudOn
                              : '${l.chantAloudOn} · ${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}')
                        : l.chantTapHint,
                    style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Row(
                      children: [
                        _Chip(
                          icon: Icons.radio_button_checked_rounded,
                          label: l.chantMine,
                          onTap: () => context.push('/chant/mine'),
                        ),
                        _Chip(
                          icon: Icons.record_voice_over_rounded,
                          label: l.chantAuto,
                          on: _aloud,
                          onTap: _aloud ? _stopAloud : _startAloud,
                        ),
                        _Chip(
                          icon: Icons.vibration_rounded,
                          label: l.chantVibrate,
                          on: _vibrate,
                          onTap: () => setState(() => _vibrate = !_vibrate),
                        ),
                        _Chip(
                          icon: Icons.timer_outlined,
                          label: _timerMin == 0 ? l.chantTimer : l.chantMinutes(_timerMin),
                          on: _timerMin > 0,
                          onTap: _pickTimer,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0x26FFFFFF),
      side: const BorderSide(color: Color(0x66E9A15F)),
    ),
    icon: Icon(icon, color: TnColors.accentSoft),
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    child: Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x1FFFFFFF),
        border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.7)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: TnColors.accentSoft,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.onTap, this.on = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: on ? const Color(0x33E07A2E) : const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? TnColors.saffron : const Color(0x33FFFFFF)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: TnColors.accentSoft, size: 20),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 10.5),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
