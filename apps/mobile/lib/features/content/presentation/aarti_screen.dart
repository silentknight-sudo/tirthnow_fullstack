import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';

/// One aarti with its lyrics and a recitation track, bundled with the app.
class Aarti {
  const Aarti({
    required this.id,
    required this.title,
    required this.deity,
    this.temple,
    this.templeSlug,
    required this.image,
    required this.audio,
    required this.verses,
  });

  factory Aarti.fromJson(Map<String, dynamic> j) {
    Map<String, String> tr(Object? v) =>
        (v! as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String));
    return Aarti(
      id: j['id'] as String,
      title: tr(j['title']),
      deity: tr(j['deity']),
      temple: j['temple'] == null ? null : tr(j['temple']),
      templeSlug: j['templeSlug'] as String?,
      image: j['image'] as String,
      audio: j['audio'] as String,
      verses: (j['verses'] as List<dynamic>).cast<String>(),
    );
  }

  final String id;
  final Map<String, String> title;
  final Map<String, String> deity;
  final Map<String, String>? temple;
  final String? templeSlug;

  /// Index of the verse being sung at [fraction] (0–1) of the track, assuming
  /// time is spread over the verses by their length (a close-enough sync for
  /// a sung aarti without per-line cue times).
  int verseAt(double fraction) {
    final lens = [for (final v in verses) v.length + 20];
    final total = lens.fold<int>(0, (a, b) => a + b);
    var acc = 0;
    for (var i = 0; i < lens.length; i++) {
      acc += lens[i];
      if (fraction * total < acc) return i;
    }
    return verses.length - 1;
  }

  final String image;
  final String audio;
  final List<String> verses;
}

final aartisProvider = FutureProvider<List<Aarti>>((ref) async {
  final raw = await rootBundle.loadString('assets/aarti/aartis.json');
  return (jsonDecode(raw) as List<dynamic>)
      .map((e) => Aarti.fromJson(e as Map<String, dynamic>))
      .toList();
});

const _cardShadow = [BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6))];

String _tr(BuildContext context, Map<String, String> m) => m[context.lang] ?? m['en']!;

/// Aarti library: featured aarti, deity filter and a grid of aarti cards.
class AartiListScreen extends ConsumerStatefulWidget {
  const AartiListScreen({super.key});

  @override
  ConsumerState<AartiListScreen> createState() => _AartiListScreenState();
}

class _AartiListScreenState extends ConsumerState<AartiListScreen> {
  String? _deity;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(
        backgroundColor: TnColors.paper,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.aartiTitle,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
          ),
        ),
      ),
      body: AsyncView(
        value: ref.watch(aartisProvider),
        builder: (list) {
          if (list.isEmpty) return const SizedBox.shrink();
          final deities = <String>{for (final a in list) a.deity['en']!}.toList();
          final day = DateTime.now().difference(DateTime(2026)).inDays;
          final featured = list[day % list.length];
          final shown = _deity == null ? list : list.where((a) => a.deity['en'] == _deity).toList();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverList.list(
                  children: [
                    Text(l.aartiIntro, style: const TextStyle(color: TnColors.muted, fontSize: 13)),
                    const SizedBox(height: 14),
                    _FeaturedAarti(aarti: featured),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _DeityChip(
                            label: l.aartiAll,
                            selected: _deity == null,
                            onTap: () => setState(() => _deity = null),
                          ),
                          for (final d in deities)
                            _DeityChip(
                              label: _tr(context, list.firstWhere((a) => a.deity['en'] == d).deity),
                              image: list.firstWhere((a) => a.deity['en'] == d).image,
                              selected: _deity == d,
                              onTap: () => setState(() => _deity = d),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (_, i) => _AartiCard(aarti: shown[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FeaturedAarti extends StatelessWidget {
  const _FeaturedAarti({required this.aarti});

  final Aarti aarti;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = aarti;
    return GestureDetector(
      onTap: () => context.push('/aarti/${a.id}'),
      child: Container(
        height: 200,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: _cardShadow),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(a.image, fit: BoxFit.cover, alignment: const Alignment(0, -0.4)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000C1A30), Color(0xF20C1A30)],
                  stops: [0.25, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: TnColors.saffron,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      l.aartiFeatured,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _tr(context, a.title),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cormorant',
                            color: Colors.white,
                            fontSize: 26,
                            height: 1.05,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_tr(context, a.deity)} · ${l.aartiVerseCount(a.verses.length)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, color: TnColors.saffron, size: 22),
                        Text(
                          l.aartiListen,
                          style: const TextStyle(color: TnColors.navy, fontWeight: FontWeight.w800),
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
    );
  }
}

class _DeityChip extends StatelessWidget {
  const _DeityChip({required this.label, required this.selected, required this.onTap, this.image});

  final String label;
  final String? image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.fromLTRB(image == null ? 16 : 4, 4, 14, 4),
        decoration: BoxDecoration(
          color: selected ? TnColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? TnColors.navy : TnColors.line),
        ),
        child: Row(
          children: [
            if (image != null) ...[
              CircleAvatar(radius: 15, backgroundImage: AssetImage(image!)),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : TnColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AartiCard extends StatelessWidget {
  const _AartiCard({required this.aarti});

  final Aarti aarti;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = aarti;
    return GestureDetector(
      onTap: () => context.push('/aarti/${a.id}'),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(a.image, fit: BoxFit.cover, alignment: const Alignment(0, -0.4)),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [TnColors.saffron, Color(0xFFE8590C)]),
                        boxShadow: [
                          BoxShadow(color: Color(0x55E07A2E), blurRadius: 10, offset: Offset(0, 3)),
                        ],
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr(context, a.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: TnColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    a.temple == null ? _tr(context, a.deity) : _tr(context, a.temple!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: TnColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.music_note_rounded, color: TnColors.saffron, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        l.lyricsAudio,
                        style: const TextStyle(
                          color: TnColors.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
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

/// Lyrics with an audio player: play, pause, replay and repeat.
class AartiDetailScreen extends ConsumerStatefulWidget {
  const AartiDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AartiDetailScreen> createState() => _AartiDetailScreenState();
}

class _AartiDetailScreenState extends ConsumerState<AartiDetailScreen> {
  final _player = AudioPlayer();
  final _subs = <StreamSubscription<Object?>>[];
  PlayerState _state = PlayerState.stopped;
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  bool _repeat = false;
  double _fontSize = 19;
  int _lastVerse = -1;
  final _keys = <int, GlobalKey>{};

  GlobalKey _keyFor(int i) => _keys.putIfAbsent(i, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _subs
      ..add(_player.onPlayerStateChanged.listen((s) => setState(() => _state = s)))
      ..add(_player.onPositionChanged.listen((p) => setState(() => _pos = p)))
      ..add(_player.onDurationChanged.listen((d) => setState(() => _dur = d)));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _toggle(Aarti a) async {
    if (!kDemoContent) return showSnack(context, context.l10n.aartiAudioUnavailable);
    if (_state == PlayerState.playing) {
      await _player.pause();
    } else if (_state == PlayerState.paused) {
      await _player.resume();
    } else {
      await _player.play(AssetSource(a.audio));
    }
  }

  Future<void> _replay(Aarti a) async {
    if (!kDemoContent) return showSnack(context, context.l10n.aartiAudioUnavailable);
    await _player.stop();
    await _player.play(AssetSource(a.audio));
  }

  Future<void> _setRepeat() async {
    setState(() => _repeat = !_repeat);
    await _player.setReleaseMode(_repeat ? ReleaseMode.loop : ReleaseMode.release);
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final list = ref.watch(aartisProvider).value;
    final a = list?.where((x) => x.id == widget.id).firstOrNull;
    if (a == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final playing = _state == PlayerState.playing;
    final started = _state == PlayerState.playing || _state == PlayerState.paused;
    final active = started && _dur.inMilliseconds > 0
        ? a.verseAt(_pos.inMilliseconds / _dur.inMilliseconds)
        : -1;
    if (active >= 0 && active != _lastVerse) {
      _lastVerse = active;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _keys[active]?.currentContext;
        if (ctx != null && ctx.mounted) {
          unawaited(
            Scrollable.ensureVisible(
              ctx,
              alignment: 0.3,
              duration: const Duration(milliseconds: 500),
            ),
          );
        }
      });
    }
    return Scaffold(
      backgroundColor: TnColors.paper,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            foregroundColor: Colors.white,
            backgroundColor: TnColors.navy,
            actions: [
              IconButton(
                tooltip: l.textSize,
                icon: const Icon(Icons.text_increase_rounded),
                onPressed: () => setState(() => _fontSize = _fontSize >= 25 ? 17 : _fontSize + 2),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                a.title[context.lang] ?? a.title['en']!,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(a.image, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x330C1A30), Color(0xE60C1A30)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: _cardShadow,
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 20, backgroundImage: AssetImage(a.image)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: a.templeSlug == null
                            ? null
                            : () => context.push('/temples/${a.templeSlug}'),
                        child: Text(
                          a.temple == null
                              ? a.deity[context.lang] ?? a.deity['en']!
                              : '${a.deity[context.lang] ?? a.deity['en']!} · '
                                    '${a.temple![context.lang] ?? a.temple!['en']!}',
                          style: const TextStyle(color: TnColors.navy, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: TnColors.saffron.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l.aartiVerseCount(a.verses.length),
                        style: const TextStyle(
                          color: TnColors.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (a.templeSlug != null)
                      const Icon(Icons.chevron_right_rounded, color: TnColors.muted),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 200),
            sliver: SliverList.separated(
              itemCount: a.verses.length,
              separatorBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Center(
                  child: Text('❀', style: TextStyle(color: TnColors.accentSoft)),
                ),
              ),
              itemBuilder: (_, i) {
                final on = active == i;
                return AnimatedContainer(
                  key: _keyFor(i),
                  duration: const Duration(milliseconds: 350),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: on ? null : Colors.white,
                    gradient: on
                        ? const LinearGradient(
                            colors: [Color(0xFFFFF1E0), Color(0xFFFFE2C2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: on ? TnColors.accentSoft : TnColors.line),
                    boxShadow: on
                        ? const [
                            BoxShadow(
                              color: Color(0x33E07A2E),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    a.verses[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'TiroDevanagari',
                      fontSize: _fontSize,
                      height: 1.7,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w400,
                      color: on ? const Color(0xFFB34700) : TnColors.ink,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [TnColors.night, TnColors.navy],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x441C3C6B), blurRadius: 22, offset: Offset(0, 8)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(a.image, width: 46, height: 46, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          playing ? l.aartiNowSinging : l.lyricsAudio,
                          style: const TextStyle(
                            color: TnColors.accentSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _tr(context, a.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.replay,
                    icon: const Icon(Icons.replay_rounded, color: Colors.white70),
                    onPressed: () => _replay(a),
                  ),
                  GestureDetector(
                    onTap: () => _toggle(a),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [TnColors.saffron, Color(0xFFE8590C)]),
                        boxShadow: [
                          BoxShadow(color: Color(0x66E07A2E), blurRadius: 14, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Icon(
                        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l.repeat,
                    icon: Icon(
                      _repeat ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                      color: _repeat ? TnColors.accentSoft : Colors.white70,
                    ),
                    onPressed: _setRepeat,
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: SliderComponentShape.noOverlay,
                  activeTrackColor: TnColors.accentSoft,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Slider(
                    value: _dur.inMilliseconds == 0
                        ? 0
                        : (_pos.inMilliseconds / _dur.inMilliseconds).clamp(0, 1).toDouble(),
                    onChanged: _dur.inMilliseconds == 0
                        ? null
                        : (v) => _player.seek(
                            Duration(milliseconds: (v * _dur.inMilliseconds).round()),
                          ),
                  ),
                ),
              ),
              Row(
                children: [
                  Text(_fmt(_pos), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  Expanded(
                    child: Text(
                      l.aartiAudioNote,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ),
                  Text(_fmt(_dur), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
