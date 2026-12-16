import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/session_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final locale = ref.watch(localeProvider).languageCode;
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
          SizedBox(
            height: 250,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/images/trips/trips_header.jpg', fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x990C1A30), Color(0xF20C1A30)],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: TnColors.paper,
                              ),
                              child: Image.asset('assets/images/logo.png'),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l.profile,
                                style: const TextStyle(
                                  fontFamily: 'Cormorant',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: TnColors.accentSoft,
                                ),
                              ),
                            ),
                            if (!session.isGuest)
                              IconButton(
                                tooltip: l.displayName,
                                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                                onPressed: () => _editName(context, ref),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [TnColors.accentSoft, TnColors.saffron],
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 32,
                                backgroundColor: TnColors.night,
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    fontFamily: 'Cormorant',
                                    fontSize: 32,
                                    color: TnColors.accentSoft,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                  const SizedBox(height: 2),
                                  Text(
                                    session.isGuest ? l.guestNote : (user?.phoneE164 ?? ''),
                                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (session.isGuest) ...[
                          const SizedBox(height: 10),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: TnColors.saffron,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
                            child: Text(l.signIn),
                          ),
                        ],
                        const SizedBox(height: 22),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Quick tiles overlapping the hero edge
          Transform.translate(
            offset: const Offset(0, -14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _Tile(
                    Icons.receipt_long_rounded,
                    l.myBookings,
                    () => context.push('/book/orders'),
                  ),
                  const SizedBox(width: 10),
                  _Tile(Icons.luggage_rounded, l.myTrips, () => context.push('/trips')),
                  const SizedBox(width: 10),
                  _Tile(
                    Icons.account_balance_wallet_rounded,
                    l.walletTitle,
                    () => context.push('/wallet'),
                  ),
                  const SizedBox(width: 10),
                  _Tile(Icons.bookmark_rounded, l.saved, () => context.push('/reels/saved')),
                ],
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

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final c = TextEditingController(text: ref.read(sessionProvider).user?.displayName ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.displayName),
        content: TextField(controller: c, autofocus: true, maxLength: 60),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.save)),
        ],
      ),
    );
    c.dispose();
    if (name == null || name.isEmpty) return;
    try {
      await ref
          .read(apiClientProvider)
          .patch('/me/profile', body: UpdateProfileDto(displayName: name).toJson());
      await ref.read(sessionProvider.notifier).refreshUser();
    } on Object catch (e) {
      if (context.mounted) showSnack(context, errorText(context, e));
    }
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
  const _Tile(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: TnColors.card,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TnColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [TnColors.accentSoft, TnColors.saffron]),
                ),
                child: Icon(icon, color: Colors.white, size: 19),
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
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: danger ? const Color(0xFFFDECEA) : const Color(0xFFEFF3FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: fg, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.w600, color: danger ? TnColors.sos : TnColors.ink),
      ),
      trailing: trailing,
    );
  }
}
