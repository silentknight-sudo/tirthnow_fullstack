import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/rewards_repository.dart';

/// Wallet & rewards: coin balance, daily check-in with a 7-day streak, refer & earn,
/// apply a friend's code (new users) and the coin history.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<RewardSummaryResponse> Function() fn, String done) async {
    setState(() => _busy = true);
    try {
      await fn();
      ref.invalidate(rewardsProvider);
      if (mounted) showSnack(context, done);
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final repo = ref.read(rewardsRepositoryProvider);
    final data = ref.watch(rewardsProvider);
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(l.walletTitle)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorPanel(error: e, onRetry: () => ref.invalidate(rewardsProvider)),
        data: (w) {
          if (w == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 56,
                      color: TnColors.saffron,
                    ),
                    const SizedBox(height: 12),
                    Text(l.walletSignIn, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: () => context.push('/login'), child: Text(l.signIn)),
                  ],
                ),
              ),
            );
          }
          final r = w.rules;
          final streakInWeek = w.streak.toInt() % 7 == 0 && w.streak > 0 ? 7 : w.streak.toInt() % 7;
          return RefreshIndicator(
            onRefresh: () => ref.refresh(rewardsProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                // Balance
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(colors: [TnColors.navy, TnColors.night]),
                    border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const _Coin(size: 54),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.walletCoins, style: const TextStyle(color: TnColors.accentSoft)),
                            Text(
                              '${w.balance}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              l.walletSpendSoon,
                              style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Daily check-in
                _Card(
                  title: l.walletDaily,
                  subtitle: l.walletDailySub(r.dailyCoins.toInt(), r.streakBonusCoins.toInt()),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 1; i <= 7; i++)
                            Column(
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: i <= streakInWeek
                                      ? TnColors.saffron
                                      : TnColors.paper2,
                                  child: i <= streakInWeek
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        )
                                      : Text(
                                          i == 7 ? '+${r.streakBonusCoins}' : '+${r.dailyCoins}',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  l.walletDay(i),
                                  style: const TextStyle(fontSize: 10, color: TnColors.muted),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: w.checkedInToday || _busy
                              ? null
                              : () => _run(repo.checkIn, l.walletCheckedIn(r.dailyCoins.toInt())),
                          style: FilledButton.styleFrom(backgroundColor: TnColors.saffron),
                          icon: Icon(
                            w.checkedInToday ? Icons.check_circle_rounded : Icons.wb_sunny_rounded,
                          ),
                          label: Text(
                            w.checkedInToday
                                ? l.walletCheckedInToday(w.streak.toInt())
                                : l.walletCheckIn(r.dailyCoins.toInt()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Refer & earn
                _Card(
                  title: l.walletRefer,
                  subtitle: l.walletReferSub(r.referrerCoins.toInt(), r.refereeCoins.toInt()),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: TnColors.accentSoft),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                w.referralCode,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 3,
                                  color: TnColors.navy,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l.copy,
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: w.referralCode));
                                showSnack(context, l.copied);
                              },
                              icon: const Icon(Icons.copy_rounded, color: TnColors.navy),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.walletInvited(w.invitedCount.toInt()),
                              style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => SharePlus.instance.share(
                              ShareParams(
                                text: l.walletShareText(w.referralCode, r.refereeCoins.toInt()),
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded, size: 18),
                            label: Text(l.walletInvite),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (w.canApplyReferral) ...[
                  const SizedBox(height: 14),
                  _Card(
                    title: l.walletHaveCode,
                    subtitle: l.walletHaveCodeSub(
                      r.refereeCoins.toInt(),
                      r.referralWindowDays.toInt(),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _code,
                            onChanged: (_) => setState(() {}),
                            textCapitalization: TextCapitalization.characters,
                            maxLength: 12,
                            decoration: InputDecoration(
                              hintText: l.walletCodeHint,
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: _busy || _code.text.trim().length < 4
                              ? null
                              : () => _run(
                                  () => repo.applyReferral(_code.text.trim()),
                                  l.walletCodeApplied(r.refereeCoins.toInt()),
                                ),
                          child: Text(l.walletApply),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(l.walletHistory, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                if (w.transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.walletNoHistory, style: const TextStyle(color: TnColors.muted)),
                  ),
                for (final t in w.transactions)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFFFF1E2),
                      child: Icon(_icon(t.kind), color: TnColors.saffron, size: 20),
                    ),
                    title: Text(t.note ?? t.kind),
                    subtitle: Text(formatIstDate(DateTime.parse(t.createdAt))),
                    trailing: Text(
                      t.coins >= 0 ? '+${t.coins}' : '${t.coins}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: t.coins >= 0 ? TnColors.success : TnColors.sos,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _icon(String kind) => switch (kind) {
    'signup_bonus' => Icons.card_giftcard_rounded,
    'daily_checkin' => Icons.wb_sunny_rounded,
    'referral_inviter' || 'referral_invitee' => Icons.group_add_rounded,
    'redeem' => Icons.shopping_bag_rounded,
    _ => Icons.tune_rounded,
  };
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.subtitle, required this.child});
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: TnColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: TnColors.navy),
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(fontSize: 12.5, color: TnColors.muted)),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

/// Gold coin mark used for TirthNow coins.
class _Coin extends StatelessWidget {
  const _Coin({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: [Color(0xFFFFD98A), TnColors.saffron]),
    ),
    alignment: Alignment.center,
    child: Text(
      'ॐ',
      style: TextStyle(color: Colors.white, fontSize: size * 0.45, fontWeight: FontWeight.w800),
    ),
  );
}

/// Small coin balance chip for the Home header; opens the wallet.
class CoinChip extends ConsumerWidget {
  const CoinChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(rewardsProvider).value;
    final pending = w != null && !w.checkedInToday;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/wallet'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(5, 4, 10, 4),
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: pending ? TnColors.saffron : const Color(0x33E07A2E)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Coin(size: 20),
            const SizedBox(width: 5),
            Text(
              w == null ? '0' : '${w.balance}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: TnColors.navy,
                fontSize: 12.5,
              ),
            ),
            if (pending) ...[
              const SizedBox(width: 4),
              const CircleAvatar(radius: 3.5, backgroundColor: TnColors.sos),
            ],
          ],
        ),
      ),
    );
  }
}
