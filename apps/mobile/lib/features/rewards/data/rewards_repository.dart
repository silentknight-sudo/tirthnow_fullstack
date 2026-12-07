import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../auth/data/session_controller.dart';

/// TirthNow coins: balance, check-in, referral and history (`/v1/rewards`).
class RewardsRepository {
  RewardsRepository(this._api);
  final ApiClient _api;

  Future<RewardSummaryResponse> me() async =>
      RewardSummaryResponse.fromJson(asJson(await _api.getJson('/rewards/me')));

  Future<RewardSummaryResponse> checkIn() async =>
      RewardSummaryResponse.fromJson(asJson(await _api.post('/rewards/check-in')));

  Future<RewardSummaryResponse> applyReferral(String code) async => RewardSummaryResponse.fromJson(
    asJson(await _api.post('/rewards/referral', body: ApplyReferralDto(code: code).toJson())),
  );
}

final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => RewardsRepository(ref.watch(apiClientProvider)),
);

/// Wallet of the signed-in (non-guest) user; null for guests and signed-out users.
final rewardsProvider = FutureProvider<RewardSummaryResponse?>((ref) async {
  final s = ref.watch(sessionProvider);
  if (!s.signedIn || s.isGuest) return null;
  return ref.watch(rewardsRepositoryProvider).me();
});
