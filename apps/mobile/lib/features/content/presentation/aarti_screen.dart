import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

const _cream = Color(0xFFFBF5EA);
const _gold = Color(0xFFD9A441);

/// Saved aartis (ids), kept on the device.
class AartiFavorites extends Notifier<Set<String>> {
  static const _key = 'aarti_favorites_v1';
  final _store = const FlutterSecureStorage();

  @override
  Set<String> build() {
    unawaited(_load());
    return {};
  }

  Future<void> _load() async {
    try {
      final raw = await _store.read(key: _key);
      if (raw != null && raw.isNotEmpty) state = raw.split(',').toSet();
    } on Object {
      // Storage unavailable: favourites stay in memory only.
    }
  }

  Future<void> toggle(String id) async {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
    try {
      await _store.write(key: _key, value: next.join(','));
    } on Object {
      // Ignore: kept in memory.
    }
  }
}

final aartiFavoritesProvider = NotifierProvider<AartiFavorites, Set<String>>(AartiFavorites.new);

enum _Tab { all, favorites }

/// Aarti library: devotional header, tabs, search, aarti cards and a mini player.
class AartiListScreen extends ConsumerStatefulWidget {
  const AartiListScreen({super.key});

  @override
  ConsumerState<AartiListScreen> createState() => _AartiListScreenState();
}

class _AartiListScreenState extends ConsumerState<AartiListScreen> {
  _Tab _tab = _Tab.all;
  String _q = '';
  String? _deity;
  final _player = AudioPlayer();
  final _subs = <StreamSubscription<Object?>>[];
  Aarti? _current;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _subs.add(
      _player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _playing = s == PlayerState.playing);
      }),
    );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _play(Aarti a) async {
    if (!kDemoContent) return showSnack(context, context.l10n.aartiAudioUnavailable);
    if (_current?.id == a.id) {
      _playing ? await _player.pause() : await _player.resume();
      return;
    }
    setState(() => _current = a);
    await _player.stop();
    await _player.play(AssetSource(a.audio));
  }

  Future<void> _next(List<Aarti> list) async {
    if (list.isEmpty) return;
    final i = _current == null ? -1 : list.indexWhere((x) => x.id == _current!.id);
    await _play(list[(i + 1) % list.length]);
  }

  Future<void> _open(Aarti a) async {
    await _player.pause();
    if (mounted) await context.push('/aarti/${a.id}');
  }

  Future<void> _pickDeity(List<Aarti> list) async {
    final l = context.l10n;
    final deities = <String, Aarti>{for (final a in list) a.deity['en']!: a};
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: _cream,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.aartiFilterDeity,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: TnColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l.aartiAll),
                    selected: _deity == null,
                    onSelected: (_) => Navigator.pop(ctx, ''),
                  ),
                  for (final e in deities.entries)
                    ChoiceChip(
                      avatar: CircleAvatar(backgroundImage: AssetImage(e.value.image)),
                      label: Text(_tr(ctx, e.value.deity)),
                      selected: _deity == e.key,
                      onSelected: (_) => Navigator.pop(ctx, e.key),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _deity = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final favs = ref.watch(aartiFavoritesProvider);
    return Scaffold(
      backgroundColor: _cream,
      body: AsyncView(
        value: ref.watch(aartisProvider),
        builder: (list) {
          final q = _q.toLowerCase();
          final shown = list.where((a) {
            if (_tab == _Tab.favorites && !favs.contains(a.id)) return false;
            if (_deity != null && a.deity['en'] != _deity) return false;
            if (q.isEmpty) return true;
            return [
              ...a.title.values,
              ...a.deity.values,
              ...?a.temple?.values,
            ].any((t) => t.toLowerCase().contains(q));
          }).toList();
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: _AartiHero()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Row(
                        children: [
                          for (final t in _Tab.values) ...[
                            Expanded(
                              child: _TabPill(
                                label: switch (t) {
                                  _Tab.all => l.aartiTabAll,
                                  _Tab.favorites => l.aartiTabFav,
                                },
                                icon: switch (t) {
                                  _Tab.all => Icons.local_florist_rounded,
                                  _Tab.favorites => Icons.favorite_rounded,
                                },
                                selected: _tab == t,
                                onTap: () => setState(() => _tab = t),
                              ),
                            ),
                            if (t != _Tab.favorites) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: const Color(0x22D9A441)),
                          boxShadow: _cardShadow,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: (v) => setState(() => _q = v.trim()),
                                decoration: InputDecoration(
                                  hintText: l.aartiSearch,
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: TnColors.navy,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            Container(width: 1, height: 26, color: TnColors.line),
                            IconButton(
                              tooltip: l.aartiFilterDeity,
                              onPressed: () => _pickDeity(list),
                              icon: Icon(
                                Icons.tune_rounded,
                                color: _deity == null ? TnColors.navy : TnColors.saffron,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (shown.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(
                              _tab == _Tab.favorites
                                  ? Icons.favorite_border_rounded
                                  : Icons.search_off_rounded,
                              color: _gold,
                              size: 40,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _tab == _Tab.favorites && favs.isEmpty
                                  ? l.aartiNoFav
                                  : l.aartiNoResults,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: TnColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, _current == null ? 32 : 110),
                    sliver: SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, i) {
                        final a = shown[i];
                        return _AartiCard(
                          aarti: a,
                          favorite: favs.contains(a.id),
                          playing: _playing && _current?.id == a.id,
                          onOpen: () => _open(a),
                          onPlay: () => _play(a),
                          onFavorite: () => ref.read(aartiFavoritesProvider.notifier).toggle(a.id),
                        );
                      },
                    ),
                  ),
                ],
              ),
              if (_current != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: SafeArea(
                    top: false,
                    child: _MiniPlayer(
                      aarti: _current!,
                      playing: _playing,
                      onOpen: () => _open(_current!),
                      onToggle: () => _play(_current!),
                      onNext: () => _next(shown.isEmpty ? list : shown),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Devotional header: Krishna art fading into cream, logo, title and a lotus divider.
class _AartiHero extends StatelessWidget {
  const _AartiHero();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 270 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/aarti/aarti_hero.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cream, Color(0xCCFBF5EA), Color(0x00FBF5EA)],
                stops: [0, 0.42, 0.7],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00FBF5EA), _cream],
                stops: [0.72, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: top + 8,
            right: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.arrow_back_rounded, color: TnColors.navy),
                          ),
                        ),
                      ),
                    Image.asset('assets/images/logo.png', height: 30),
                    const SizedBox(width: 6),
                    const Text(
                      'TirthNow',
                      style: TextStyle(
                        fontFamily: 'Cormorant',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: TnColors.navy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  l.aartiTitle,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 58,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: TnColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.aartiHeroSub,
                  style: const TextStyle(color: Color(0xFF4A4A5A), fontSize: 13.5, height: 1.35),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    SizedBox(width: 50, child: Divider(color: _gold, thickness: 1)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.spa_rounded, color: _gold, size: 18),
                    ),
                    SizedBox(width: 50, child: Divider(color: _gold, thickness: 1)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 46,
      decoration: BoxDecoration(
        color: selected ? TnColors.navy : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: selected ? TnColors.navy : const Color(0x22D9A441)),
        boxShadow: _cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: selected ? _gold : TnColors.navy),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : TnColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Curved left edge for the card photo.
class _CurveClipper extends CustomClipper<Path> {
  const _CurveClipper();

  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width * 0.18, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..quadraticBezierTo(s.width * 0.2, s.height * 0.5, s.width * 0.18, 0)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

class _GoldEdgePainter extends CustomPainter {
  const _GoldEdgePainter();

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * 0.18, 0)
      ..quadraticBezierTo(s.width * 0.2, s.height * 0.5, 0, s.height);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF3D48A), _gold, Color(0xFFB07A1E)],
        ).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// A small peacock feather drawn in the card corner.
class _FeatherPainter extends CustomPainter {
  const _FeatherPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas
      ..save()
      ..translate(s.width * 0.15, s.height)
      ..rotate(-0.75);
    final len = s.height * 1.15;
    final vane = Paint()..color = const Color(0xFF6E9F45).withValues(alpha: 0.85);
    for (var i = 0; i < 18; i++) {
      final y = -len * (0.25 + i * 0.035);
      final w = s.width * 0.28 * (1 - (i - 9).abs() / 12);
      canvas
        ..drawLine(Offset(0, y), Offset(-w, y - 8), vane..strokeWidth = 1.2)
        ..drawLine(Offset(0, y), Offset(w, y - 8), vane);
    }
    canvas.drawLine(
      Offset.zero,
      Offset(0, -len),
      Paint()
        ..color = const Color(0xFF8B7B4A)
        ..strokeWidth = 1.4,
    );
    final eye = Offset(0, -len * 0.86);
    canvas
      ..drawOval(
        Rect.fromCenter(center: eye, width: 26, height: 32),
        Paint()..color = const Color(0xFF3E8E5A),
      )
      ..drawOval(
        Rect.fromCenter(center: eye, width: 19, height: 24),
        Paint()..color = const Color(0xFFC9A227),
      )
      ..drawOval(
        Rect.fromCenter(center: eye.translate(0, 2), width: 13, height: 16),
        Paint()..color = const Color(0xFF1E6FA8),
      )
      ..drawOval(
        Rect.fromCenter(center: eye.translate(0, 3), width: 7, height: 9),
        Paint()..color = const Color(0xFF14233D),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _AartiCard extends StatelessWidget {
  const _AartiCard({
    required this.aarti,
    required this.favorite,
    required this.playing,
    required this.onOpen,
    required this.onPlay,
    required this.onFavorite,
  });

  final Aarti aarti;
  final bool favorite;
  final bool playing;
  final VoidCallback onOpen;
  final VoidCallback onPlay;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = aarti;
    final sub = a.temple == null
        ? _tr(context, a.deity)
        : '${_tr(context, a.deity)} • ${_tr(context, a.temple!)}';
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        height: 150,
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [Colors.white, Color(0xFFFFF6E6)]),
          border: Border.all(color: const Color(0x33D9A441)),
          boxShadow: _cardShadow,
        ),
        child: Stack(
          children: [
            const Positioned(
              left: -4,
              bottom: -6,
              width: 70,
              height: 84,
              child: CustomPaint(painter: _FeatherPainter()),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: const _CurveClipper(),
                    child: Image.asset(
                      a.image,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.4),
                    ),
                  ),
                  const CustomPaint(painter: _GoldEdgePainter()),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 30),
                      child: GestureDetector(
                        onTap: onPlay,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: TnColors.navy,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              top: 14,
              right: 150,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr(context, a.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: TnColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(Icons.temple_hindu_rounded, size: 15, color: TnColors.navy),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF3D4660),
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const SizedBox(width: 2),
                      _MiniPill(icon: Icons.description_outlined, label: l.aartiLyrics),
                      const SizedBox(width: 6),
                      _MiniPill(icon: Icons.headphones_rounded, label: l.aartiAudio),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: onFavorite,
                        child: Icon(
                          favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: favorite ? const Color(0xFFD6336C) : TnColors.muted,
                          size: 22,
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

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3DD),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x33D9A441)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: TnColors.navy),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: TnColors.navy, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer({
    required this.aarti,
    required this.playing,
    required this.onOpen,
    required this.onToggle,
    required this.onNext,
  });

  final Aarti aarti;
  final bool playing;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onOpen,
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: const Color(0x55D9A441)),
        boxShadow: const [
          BoxShadow(color: Color(0x331C3C6B), blurRadius: 20, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 26, backgroundImage: AssetImage(aarti.image)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _tr(context, aarti.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: TnColors.navy,
                  ),
                ),
                Text(
                  _tr(context, aarti.deity),
                  style: const TextStyle(color: TnColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 30, color: TnColors.line),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: TnColors.navy),
              child: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.skip_next_rounded, color: TnColors.navy, size: 30),
          ),
        ],
      ),
    ),
  );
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
