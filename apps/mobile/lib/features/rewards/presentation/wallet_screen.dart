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
  int _filter = 0;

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
          final earned = w.transactions
              .where((t) => t.coins > 0)
              .fold<num>(0, (s, t) => s + t.coins);
          final txs = w.transactions
              .where((t) => _filter == 0 || (_filter == 1 ? t.coins >= 0 : t.coins < 0))
              .toList();
          return RefreshIndicator(
            onRefresh: () => ref.refresh(rewardsProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                _Hero(
                  balance: w.balance,
                  streak: w.streak.toInt(),
                  friends: w.invitedCount.toInt(),
                  earned: earned,
                ),
                const SizedBox(height: 16),
                Text(
                  l.walletWays,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: TnColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Way(
                      icon: Icons.wb_sunny_rounded,
                      color: const Color(0xFFE07A2E),
                      bg: const Color(0xFFFFF1E2),
                      label: l.walletWayCheckIn,
                      coins: '+${r.dailyCoins}',
                      done: w.checkedInToday,
                    ),
                    const SizedBox(width: 10),
                    _Way(
                      icon: Icons.group_add_rounded,
                      color: const Color(0xFF2F7D5B),
                      bg: const Color(0xFFE6F4EC),
                      label: l.walletWayInvite,
                      coins: '+${r.referrerCoins}',
                    ),
                    const SizedBox(width: 10),
                    _Way(
                      icon: Icons.card_giftcard_rounded,
                      color: const Color(0xFF9C36B5),
                      bg: const Color(0xFFF6E8FB),
                      label: l.walletWayWelcome,
                      coins: '+${r.signupCoins}',
                      done: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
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
                                Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: i <= streakInWeek
                                        ? const LinearGradient(
                                            colors: [Color(0xFFFFC46B), TnColors.saffron],
                                          )
                                        : null,
                                    color: i <= streakInWeek ? null : TnColors.paper2,
                                    border: i == 7 && i > streakInWeek
                                        ? Border.all(color: TnColors.saffron, width: 1.5)
                                        : null,
                                  ),
                                  child: i <= streakInWeek
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        )
                                      : i == 7
                                      ? const Icon(
                                          Icons.redeem_rounded,
                                          color: TnColors.saffron,
                                          size: 18,
                                        )
                                      : Text(
                                          '+${r.dailyCoins}',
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: streakInWeek / 7,
                          minHeight: 7,
                          backgroundColor: TnColors.paper2,
                          color: TnColors.saffron,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l.walletBonusIn(7 - streakInWeek, r.streakBonusCoins.toInt()),
                          style: const TextStyle(fontSize: 12, color: TnColors.muted),
                        ),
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
                const SizedBox(height: 16),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(l.walletHistory, style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (i, label) in [
                      l.walletFilterAll,
                      l.walletFilterIn,
                      l.walletFilterOut,
                    ].indexed)
                      ChoiceChip(
                        label: Text(label),
                        selected: _filter == i,
                        onSelected: (_) => setState(() => _filter = i),
                        selectedColor: const Color(0xFFFFE2C4),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (txs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.walletNoHistory, style: const TextStyle(color: TnColors.muted)),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: TnColors.line),
                    ),
                    child: Column(
                      children: [
                        for (final (i, t) in txs.indexed) ...[
                          if (i > 0) const Divider(height: 1, indent: 64),
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _tint(t.kind).withValues(alpha: 0.12),
                              child: Icon(_icon(t.kind), color: _tint(t.kind), size: 20),
                            ),
                            title: Text(
                              t.note ?? t.kind,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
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
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _tint(String kind) => switch (kind) {
    'signup_bonus' => const Color(0xFF9C36B5),
    'daily_checkin' => const Color(0xFFE07A2E),
    'referral_inviter' || 'referral_invitee' => const Color(0xFF2F7D5B),
    'redeem' => const Color(0xFF2B59C3),
    _ => TnColors.muted,
  };

  IconData _icon(String kind) => switch (kind) {
    'signup_bonus' => Icons.card_giftcard_rounded,
    'daily_checkin' => Icons.wb_sunny_rounded,
    'referral_inviter' || 'referral_invitee' => Icons.group_add_rounded,
    'redeem' => Icons.shopping_bag_rounded,
    _ => Icons.tune_rounded,
  };
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.balance,
    required this.streak,
    required this.friends,
    required this.earned,
  });
  final num balance;
  final int streak;
  final int friends;
  final num earned;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TnColors.navy, TnColors.night],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x33101C3D), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _Coin(size: 26),
                  const SizedBox(width: 8),
                  Text(l.walletCoins, style: const TextStyle(color: TnColors.accentSoft)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '$balance',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x26FFC46B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l.walletWorth(formatRupees(balance)),
                  style: const TextStyle(
                    color: Color(0xFFFFD98A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0x14FFFFFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _Stat(
                      icon: Icons.local_fire_department_rounded,
                      value: '$streak',
                      label: l.walletStreakLabel,
                    ),
                    _Stat(
                      icon: Icons.group_rounded,
                      value: '$friends',
                      label: l.walletFriendsLabel,
                    ),
                    _Stat(
                      icon: Icons.trending_up_rounded,
                      value: '$earned',
                      label: l.walletEarnedLabel,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l.walletSpendSoon,
                style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFFC46B), size: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Text(label, style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11)),
      ],
    ),
  );
}

class _Way extends StatelessWidget {
  const _Way({
    required this.icon,
    required this.color,
    required this.bg,
    required this.label,
    required this.coins,
    this.done = false,
  });
  final IconData icon;
  final Color color;
  final Color bg;
  final String label;
  final String coins;
  final bool done;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TnColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, color: color, size: 19),
              ),
              const Spacer(),
              if (done) const Icon(Icons.check_circle_rounded, color: TnColors.success, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: TnColors.navy,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            coins,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    ),
  );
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
