import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

/// Progress on one chant: the current round, its target, completed malas and the lifetime total.
class JapaProgress {
  const JapaProgress({
    this.count = 0,
    this.target = 108,
    this.malas = 0,
    this.total = 0,
    this.lastAt,
    this.day = '',
    this.dayCount = 0,
  });

  final int count;
  final int target;
  final int malas;
  final int total;
  final DateTime? lastAt;

  /// Local day (`yyyy-mm-dd`) [dayCount] belongs to.
  final String day;
  final int dayCount;

  /// Chants of this mantra today.
  int get today => day == JapaState.dayKey(DateTime.now()) ? dayCount : 0;

  JapaProgress copyWith({
    int? count,
    int? target,
    int? malas,
    int? total,
    DateTime? lastAt,
    String? day,
    int? dayCount,
  }) => JapaProgress(
    count: count ?? this.count,
    target: target ?? this.target,
    malas: malas ?? this.malas,
    total: total ?? this.total,
    lastAt: lastAt ?? this.lastAt,
    day: day ?? this.day,
    dayCount: dayCount ?? this.dayCount,
  );

  Map<String, Object?> toJson() => {
    'c': count,
    't': target,
    'm': malas,
    'n': total,
    'at': lastAt?.toIso8601String(),
    'd': day,
    'dc': dayCount,
  };

  static JapaProgress fromJson(Map<String, dynamic> j) => JapaProgress(
    count: (j['c'] as num?)?.toInt() ?? 0,
    target: (j['t'] as num?)?.toInt() ?? 108,
    malas: (j['m'] as num?)?.toInt() ?? 0,
    total: (j['n'] as num?)?.toInt() ?? 0,
    lastAt: DateTime.tryParse(j['at'] as String? ?? ''),
    day: j['d'] as String? ?? '',
    dayCount: (j['dc'] as num?)?.toInt() ?? 0,
  );
}

class JapaState {
  const JapaState({this.progress = const {}, this.daily = const {}, this.favourites = const {}});

  final Map<String, JapaProgress> progress;

  /// Counts per local day (`yyyy-mm-dd`), all chants together.
  final Map<String, int> daily;
  final Set<String> favourites;

  JapaProgress of(String id, int defaultTarget) =>
      progress[id] ?? JapaProgress(target: defaultTarget);

  /// The chant touched most recently, if any.
  String? get lastId {
    String? best;
    DateTime? at;
    progress.forEach((k, v) {
      if (v.lastAt != null && (at == null || v.lastAt!.isAfter(at!))) {
        best = k;
        at = v.lastAt;
      }
    });
    return best;
  }

  int get todayCount => daily[dayKey(DateTime.now())] ?? 0;

  int get totalCount => progress.values.fold(0, (s, p) => s + p.total);

  /// Days in a row (ending today or yesterday) with at least one count.
  int get streak {
    var d = DateTime.now();
    if ((daily[dayKey(d)] ?? 0) == 0) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while ((daily[dayKey(d)] ?? 0) > 0) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Jaap progress kept on the phone (Hive box `tn_japa`).
class JapaStore extends Notifier<JapaState> {
  Box<String>? _box;

  @override
  JapaState build() {
    unawaited(_load());
    return const JapaState();
  }

  Future<void> _load() async {
    try {
      _box = await Hive.openBox<String>('tn_japa');
      final raw = _box!.get('state');
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      state = JapaState(
        progress: {
          for (final e in ((j['p'] as Map<String, dynamic>?) ?? {}).entries)
            e.key: JapaProgress.fromJson(e.value as Map<String, dynamic>),
        },
        daily: {
          for (final e in ((j['d'] as Map<String, dynamic>?) ?? {}).entries)
            e.key: (e.value as num).toInt(),
        },
        favourites: {...((j['f'] as List<dynamic>?) ?? []).cast<String>()},
      );
    } on Object {
      // Storage unavailable (tests): progress stays in memory.
    }
  }

  void _save() {
    final s = state;
    unawaited(
      _box?.put(
        'state',
        jsonEncode({
          'p': {for (final e in s.progress.entries) e.key: e.value.toJson()},
          'd': s.daily,
          'f': s.favourites.toList(),
        }),
      ),
    );
  }

  /// Adds [by] (±1). Returns true when this step completed a mala.
  bool step(String id, int defaultTarget, {int by = 1}) {
    final p = state.of(id, defaultTarget);
    if (by < 0 && p.count == 0) return false;
    var count = p.count + by;
    var malas = p.malas;
    var done = false;
    if (count >= p.target) {
      count = 0;
      malas++;
      done = true;
    }
    final now = DateTime.now();
    final key = JapaState.dayKey(now);
    final daily = {...state.daily, key: ((state.daily[key] ?? 0) + by).clamp(0, 1 << 30)};
    state = JapaState(
      progress: {
        ...state.progress,
        id: p.copyWith(
          count: count,
          malas: malas,
          total: (p.total + by).clamp(0, 1 << 30),
          lastAt: now,
          day: key,
          dayCount: (p.today + by).clamp(0, 1 << 30),
        ),
      },
      daily: daily,
      favourites: state.favourites,
    );
    _save();
    return done;
  }

  void reset(String id, int defaultTarget) {
    final p = state.of(id, defaultTarget);
    state = JapaState(
      progress: {...state.progress, id: p.copyWith(count: 0)},
      daily: state.daily,
      favourites: state.favourites,
    );
    _save();
  }

  void setTarget(String id, int defaultTarget, int target) {
    final p = state.of(id, defaultTarget);
    state = JapaState(
      progress: {
        ...state.progress,
        id: p.copyWith(target: target, count: p.count >= target ? 0 : p.count),
      },
      daily: state.daily,
      favourites: state.favourites,
    );
    _save();
  }

  void toggleFavourite(String id) {
    final f = {...state.favourites};
    if (!f.remove(id)) f.add(id);
    state = JapaState(progress: state.progress, daily: state.daily, favourites: f);
    _save();
  }
}

final japaProvider = NotifierProvider<JapaStore, JapaState>(JapaStore.new);
