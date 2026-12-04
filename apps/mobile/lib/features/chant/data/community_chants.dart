import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../auth/data/session_controller.dart';

/// Community jaap totals (`radhe`, `ram`) shown on the Home banner. Taps are added to the
/// shown total at once and sent to the API in small batches (every 10 chants or 15 s).
class CommunityChants extends Notifier<Map<String, int>> {
  final _pending = <String, int>{};
  Timer? _timer;
  int goal = 1000000;

  @override
  Map<String, int> build() {
    ref.onDispose(() {
      _timer?.cancel();
      unawaited(flush());
    });
    unawaited(refresh());
    return const {'radhe': 0, 'ram': 0};
  }

  ApiClient get _api => ref.read(apiClientProvider);

  Future<void> refresh() async {
    try {
      final rows = (await _api.getList('/chants/community')).map(CommunityChantResponse.fromJson);
      final next = <String, int>{};
      for (final r in rows) {
        goal = r.goal.toInt();
        next[r.key] = r.total.toInt() + (_pending[r.key] ?? 0);
      }
      state = next;
    } on Object {
      // Offline: keep the last totals.
    }
  }

  void add(String key) {
    state = {...state, key: (state[key] ?? 0) + 1};
    _pending[key] = (_pending[key] ?? 0) + 1;
    if (_pending[key]! >= 10) {
      unawaited(flush());
    } else {
      _timer ??= Timer(const Duration(seconds: 15), () => unawaited(flush()));
    }
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (!ref.read(sessionProvider).signedIn) return;
    for (final key in _pending.keys.toList()) {
      final n = _pending.remove(key) ?? 0;
      if (n <= 0) continue;
      try {
        await _api.post(
          '/chants/community/$key',
          body: AddChantsDto(count: n.clamp(1, 500)).toJson(),
        );
      } on Object {
        _pending[key] = (_pending[key] ?? 0) + n; // retry on the next flush
      }
    }
  }
}

final communityChantsProvider = NotifierProvider<CommunityChants, Map<String, int>>(
  CommunityChants.new,
);

/// 265100 → 265.1k, 1200000 → 1.2M.
String compactCount(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(n % 1000000 == 0 ? 0 : 1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}k';
  return '$n';
}
