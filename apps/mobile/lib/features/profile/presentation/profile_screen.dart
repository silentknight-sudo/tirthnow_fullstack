import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/session_controller.dart';
import '../../rewards/data/rewards_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final locale = ref.watch(localeProvider).languageCode;
    final wallet = ref.watch(rewardsProvider).value;
    final name = session.isGuest ? l.guestUser : (user?.displayName ?? user?.phoneE164 ?? '');
    final initial = (user?.displayName?.isNotEmpty ?? false) ? user!.displayName![0] : '🙏';
    Future<void> setLang(String v) async {
      ref.read(localeProvider.notifier).set(v);
      if (!session.isGuest) {
        try {
          await ref
              .read(apiClientProvider)
              .patch('/me/profile', body: UpdateProfileDto(preferredLang: v).toJson());
        } on Object {
          // Language is still switched locally.
        }
      }
    }

    return Scaffold(
      backgroundColor: TnColors.paper,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Hero
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            child: SizedBox(
              height: session.isGuest ? 330 : 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/trips/trips_header.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xB30C1A30), Color(0xFA0C1A30)],
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                l.profile,
                                style: const TextStyle(
                                  fontFamily: 'Cormorant',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: TnColors.accentSoft,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: l.notificationPrefs,
                                icon: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () => context.push('/notifications/settings'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [
                                  TnColors.accentSoft,
                                  TnColors.saffron,
                                  Color(0xFFE85D75),
                                  TnColors.accentSoft,
                                ],
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: TnColors.night,
                              ),
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: const Color(0xFF1C2D4A),
                                child: Text(
                                  initial.toUpperCase(),
                                  style: const TextStyle(
                                    fontFamily: 'Cormorant',
                                    fontSize: 40,
                                    color: TnColors.accentSoft,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cormorant',
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.05,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (session.isGuest) ...[
                            Text(
                              l.guestNote,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: TnColors.saffron,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () => ref.read(sessionProvider.notifier).signOut(),
                              child: Text(l.signIn),
                            ),
                          ] else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if ((user?.phoneE164 ?? '').isNotEmpty)
                                  _HeroChip(Icons.phone_rounded, user!.phoneE164!),
                                const SizedBox(width: 8),
                                _HeroChip(
                                  Icons.edit_rounded,
                                  l.editProfile,
                                  onTap: () => context.push('/account/edit'),
                                  highlight: true,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Quick actions card overlapping the hero edge
          Transform.translate(
            offset: const Offset(0, -26),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                decoration: BoxDecoration(
                  color: TnColors.card,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x140C1A30), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Column(
                  children: [
                    if (wallet != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => context.push('/wallet'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFF4E0), Color(0xFFFFE7C2)],
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.toll_rounded, color: TnColors.saffron),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l.walletCoins,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TnColors.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${wallet.balance}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: TnColors.saffron,
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: TnColors.muted),
                              ],
                            ),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        _Tile(
                          Icons.receipt_long_rounded,
                          l.myBookings,
                          const Color(0xFF3B6FD8),
                          () => context.push('/book/orders'),
                        ),
                        _Tile(
                          Icons.luggage_rounded,
                          l.myTrips,
                          const Color(0xFF16A085),
                          () => context.push('/trips'),
                        ),
                        _Tile(
                          Icons.account_balance_wallet_rounded,
                          l.walletTitle,
                          TnColors.saffron,
                          () => context.push('/wallet'),
                        ),
                        _Tile(
                          Icons.bookmark_rounded,
                          l.saved,
                          const Color(0xFFD64F7A),
                          () => context.push('/reels/saved'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Language
                _Group(
                  children: [
                    _Row(
                      icon: Icons.translate_rounded,
                      label: l.language,
                      trailing: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: TnColors.paper2,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (v, t) in [('en', 'EN'), ('hi', 'हि')])
                              GestureDetector(
                                onTap: () => setLang(v),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: locale == v ? TnColors.navy : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    t,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: locale == v ? Colors.white : TnColors.muted,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                _Heading(l.profileSectionApp),
                _Group(
                  children: [
                    _Row.nav(
                      context,
                      Icons.notifications_rounded,
                      l.notificationPrefs,
                      '/notifications/settings',
                    ),
                    _Row.nav(context, Icons.wb_sunny_rounded, l.weatherAndTrains, '/weather'),
                    _Row.nav(context, Icons.tour_rounded, l.tourMenu, '/welcome'),
                  ],
                ),
                _Heading(l.profileSectionSafety),
                // SOS card
                Material(
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/sos'),
                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFFB3261E), Color(0xFFD84A2B)]),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.sos_rounded, color: TnColors.sos),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.sosTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  l.profileSosSub,
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _Group(
                  children: [
                    _Row.nav(
                      context,
                      Icons.contact_phone_rounded,
                      l.emergencyContacts,
                      '/profile/contacts',
                    ),
                    _Row.nav(context, Icons.gavel_rounded, l.legalTitle, '/legal'),
                  ],
                ),
                _Heading(l.profileSectionAccount),
                _Group(
                  children: [
                    _Row(
                      icon: Icons.logout_rounded,
                      label: l.signOut,
                      onTap: () => ref.read(sessionProvider.notifier).signOut(),
                    ),
                    if (!session.isGuest)
                      _Row(
                        icon: Icons.delete_forever_rounded,
                        label: l.deleteAccount,
                        danger: true,
                        onTap: () => _delete(context, ref),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Opacity(
                    opacity: 0.55,
                    child: Image.asset('assets/images/logo_full.png', height: 34),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteAccount),
        content: Text(l.deleteAccountConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TnColors.sos),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(sessionProvider.notifier).deleteAccount();
    } on Object catch (e) {
      if (context.mounted) showSnack(context, errorText(context, e));
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Cormorant',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: TnColors.navy,
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.color, this.onTap);
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: TnColors.ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HeroChip extends StatelessWidget {
  const _HeroChip(this.icon, this.label, {this.onTap, this.highlight = false});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Material(
    color: highlight ? TnColors.accentSoft : Colors.white.withValues(alpha: 0.14),
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: highlight ? TnColors.night : Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: highlight ? TnColors.night : Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// White rounded card holding a group of rows, separated by hairlines.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: TnColors.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: TnColors.line),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, indent: 64, color: TnColors.line),
          children[i],
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  _Row.nav(BuildContext context, IconData icon, String label, String path)
    : this(
        icon: icon,
        label: label,
        trailing: const Icon(Icons.chevron_right_rounded, color: TnColors.muted),
        onTap: () => context.push(path),
      );

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? TnColors.sos : TnColors.navy;
    Color tint(IconData i) => switch (i) {
      Icons.translate_rounded => const Color(0xFF7B5CD6),
      Icons.notifications_rounded => TnColors.saffron,
      Icons.wb_sunny_rounded => const Color(0xFFE0A21B),
      Icons.tour_rounded => const Color(0xFF16A085),
      Icons.contact_phone_rounded => const Color(0xFFD64F7A),
      Icons.gavel_rounded => const Color(0xFF5A6B85),
      _ => TnColors.navy,
    };
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: danger ? const Color(0xFFFDECEA) : tint(icon).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: danger ? fg : tint(icon), size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w600, color: danger ? TnColors.sos : TnColors.ink),
      ),
      trailing: trailing,
    );
  }
}
