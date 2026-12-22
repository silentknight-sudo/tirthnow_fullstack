import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_models.dart';
import '../../../core/config/app_config.dart';
import '../../../core/format/phone.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/identity_provider.dart';
import '../data/session_controller.dart';

/// Phone OTP sign-in and registration, guest mode and language choice.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  PhoneChallenge? _challenge;
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on IdentityException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.code) {
          'invalid-otp' => context.l10n.otpInvalid,
          'too-many-requests' => context.l10n.otpTooMany,
          _ => '${context.l10n.errorGeneric} ($e)',
        },
      );
    } on Object catch (e) {
      if (!mounted) return;
      final text = errorText(context, e);
      // Keep the cause visible (e.g. a Firebase setup error), not just "Something went wrong".
      {
        setState(() => _error = text == context.l10n.errorGeneric ? '$text ($e)' : text);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendOtp() async {
    if (_register && _name.text.trim().length < 2) {
      setState(() => _error = context.l10n.nameRequired);
      return;
    }
    final e164 = toIndianE164(_phone.text);
    if (e164 == null) {
      setState(() => _error = context.l10n.phoneInvalid);
      return;
    }
    await _run(() async {
      final c = await ref.read(sessionProvider.notifier).startPhone(e164);
      setState(() => _challenge = c);
    });
  }

  Future<void> _verify() async {
    final c = _challenge;
    if (c == null) return;
    if (!RegExp(r'^\d{6}$').hasMatch(_otp.text)) {
      setState(() => _error = context.l10n.otpInvalid);
      return;
    }
    final name = _register ? _name.text.trim() : null;
    await _run(() async {
      await ref.read(sessionProvider.notifier).confirmOtp(c, _otp.text);
      if (name != null) {
        // A new account takes the name typed on the Register tab.
        await ref
            .read(apiClientProvider)
            .patch('/me/profile', body: UpdateProfileDto(displayName: name).toJson());
        await ref.read(sessionProvider.notifier).refreshUser();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isMock = ref.watch(appConfigProvider).authProvider == AuthProviderKind.mock;
    final locale = ref.watch(localeProvider).languageCode;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF6EE),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(topInset: top),
          _Entrance(
            delayMs: 150,
            dy: -48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 36),
                    padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0x33E07A2E)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x261C3C6B), blurRadius: 32, offset: Offset(0, 14)),
                        BoxShadow(color: Color(0x14E07A2E), blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Ornamented(
                          _register ? l.registerTitle : l.welcomeBack,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: TnColors.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _register ? l.registerSub : l.welcomeBackSub,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: TnColors.muted, fontSize: 14),
                        ),
                        const SizedBox(height: 18),
                        _ModeTabs(
                          register: _register,
                          onChanged: _busy
                              ? null
                              : (v) => setState(() {
                                  _register = v;
                                  _challenge = null;
                                  _error = null;
                                }),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          child: _register
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Column(
                                    children: [
                                      _Steps(verify: _challenge != null),
                                      if (_challenge == null) ...[
                                        const SizedBox(height: 14),
                                        const _Perks(),
                                      ],
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        const SizedBox(height: 18),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 380),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(
                                begin: const Offset(0.08, 0),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          ),
                          layoutBuilder: (cur, prev) =>
                              Stack(alignment: Alignment.topCenter, children: [...prev, ?cur]),
                          child: _challenge == null
                              ? Column(
                                  key: ValueKey('phone-$_register'),
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    if (_register) ...[
                                      _IconField(
                                        icon: Icons.person_outline_rounded,
                                        label: l.fullName,
                                        child: TextField(
                                          key: const Key('name'),
                                          controller: _name,
                                          textCapitalization: TextCapitalization.words,
                                          decoration: _bare(l.fullNameHint),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    _IconField(
                                      icon: Icons.smartphone_rounded,
                                      label: l.phoneLabel,
                                      child: Row(
                                        children: [
                                          const Text(
                                            '+91 ',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Expanded(
                                            child: TextField(
                                              key: const Key('phone'),
                                              controller: _phone,
                                              keyboardType: TextInputType.phone,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(
                                                  RegExp(r'[0-9+ ]'),
                                                ),
                                                LengthLimitingTextInputFormatter(14),
                                              ],
                                              decoration: _bare(l.phoneHint),
                                              onSubmitted: (_) => _sendOtp(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    _GradientButton(
                                      label: l.sendOtp,
                                      busy: _busy,
                                      onPressed: _sendOtp,
                                    ),
                                  ],
                                )
                              : Column(
                                  key: const ValueKey('otp'),
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l.otpSentTo(_challenge!.phoneE164),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 12),
                                    _IconField(
                                      icon: Icons.lock_outline_rounded,
                                      label: l.otpLabel,
                                      child: TextField(
                                        key: const Key('otp'),
                                        controller: _otp,
                                        keyboardType: TextInputType.number,
                                        autofillHints: const [AutofillHints.oneTimeCode],
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(6),
                                        ],
                                        style: const TextStyle(letterSpacing: 6, fontSize: 18),
                                        decoration: _bare('••••••'),
                                        onSubmitted: (_) => _verify(),
                                      ),
                                    ),
                                    if (isMock)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6, left: 4),
                                        child: Text(
                                          l.mockOtpHint,
                                          style: const TextStyle(
                                            color: TnColors.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 18),
                                    _GradientButton(
                                      label: l.verify,
                                      busy: _busy,
                                      onPressed: _verify,
                                    ),
                                    TextButton(
                                      onPressed: _busy
                                          ? null
                                          : () => setState(() => _challenge = null),
                                      child: Text(l.changeNumber),
                                    ),
                                  ],
                                ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          child: _error == null
                              ? const SizedBox(width: double.infinity)
                              : Container(
                                  margin: const EdgeInsets.only(top: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDECEC),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: TnColors.sos,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _error!,
                                          style: const TextStyle(color: TnColors.sos, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),
                        _OrDivider(l.orLabel),
                        const SizedBox(height: 16),
                        _GuestCard(
                          enabled: !_busy,
                          onTap: () => _run(ref.read(sessionProvider.notifier).continueAsGuest),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Icon(Icons.language_rounded, size: 18, color: TnColors.muted),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${l.chooseLanguage} / भाषा चुनें',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: TnColors.muted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _LanguageTile(
                                glyph: 'अ',
                                title: 'हिंदी',
                                subtitle: 'Hindi',
                                selected: locale == 'hi',
                                onTap: () => ref.read(localeProvider.notifier).set('hi'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _LanguageTile(
                                glyph: 'A',
                                title: 'English',
                                subtitle: 'English',
                                selected: locale == 'en',
                                onTap: () => ref.read(localeProvider.notifier).set('en'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Logo medallion sitting on the card's top edge.
                  _Medallion(
                    child: Image.asset('assets/images/logo.png', semanticLabel: l.appName),
                  ),
                ],
              ),
            ),
          ),
          _Entrance(
            delayMs: 450,
            dy: -28,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Icon(Icons.spa_outlined, color: TnColors.accent),
                  const SizedBox(height: 4),
                  Text(
                    l.loginFooter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: TnColors.navy, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _bare(String hint) => InputDecoration(
    hintText: hint,
    filled: false,
    isDense: true,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    contentPadding: const EdgeInsets.only(top: 4, bottom: 2),
  );
}

/// Canva banner of the ghats at dusk: slow zoom, rising diya sparks and the wordmark
/// fading in line by line.
class _Hero extends StatefulWidget {
  const _Hero({required this.topInset});

  final double topInset;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  // One long, finite run (no endless loop) so tests can settle.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final top = widget.topInset;
    return SizedBox(
      height: 310 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, child) => Transform.scale(
                scale: 1.12 - 0.12 * Curves.easeOut.transform(_c.value),
                child: child,
              ),
              child: Image.asset('assets/images/canva/login.jpg', fit: BoxFit.cover),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xE60C1A30),
                  Color(0x660C1A30),
                  Color(0x22E07A2E),
                  Color(0x00FBF6EE),
                ],
                stops: [0, 0.45, 0.8, 1],
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => CustomPaint(painter: _SparksPainter(_c.value * 14)),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 22, 20, 0),
            child: Column(
              children: [
                const _Entrance(
                  delayMs: 0,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Tirth',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Now',
                          style: TextStyle(color: Color(0xFFFFB866)),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: 0.5,
                      shadows: [Shadow(color: Color(0x66000000), blurRadius: 12)],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _Entrance(
                  delayMs: 180,
                  child: _Ornamented(
                    l.brandTagline,
                    color: const Color(0xFFFFD9A8),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _Entrance(
                  delayMs: 320,
                  child: Text(
                    l.welcomeTitle,
                    style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small glowing sparks rising like diya embers; [t] is seconds since start.
class _SparksPainter extends CustomPainter {
  _SparksPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 18; i++) {
      final speed = 18 + (i * 7) % 23;
      final x = size.width * ((i * 0.137 + 0.05) % 1) + 10 * math.sin(t * 0.8 + i);
      final y = size.height - ((t * speed + i * 41) % (size.height * 0.9));
      final life = 1 - (size.height - y) / (size.height * 0.9);
      final r = 1.4 + (i % 3) * 0.8;
      final paint = Paint()
        ..color = Color.fromRGBO(255, 190, 110, 0.75 * life.clamp(0, 1))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_SparksPainter old) => old.t != t;
}

/// Fades and slides its child up once, after [delayMs].
class _Entrance extends StatelessWidget {
  const _Entrance({required this.delayMs, required this.child, this.dy = 0});

  final int delayMs;
  final double dy;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = 650 + delayMs;
    final start = delayMs / total;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (_, v, c) {
        final p = Curves.easeOutCubic.transform(((v - start) / (1 - start)).clamp(0, 1));
        return Opacity(
          opacity: p,
          child: Transform.translate(offset: Offset(0, dy + 24 * (1 - p)), child: c),
        );
      },
      child: child,
    );
  }
}

/// Logo medallion on the card's top edge with a saffron gradient ring that turns in once.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 1400),
    curve: Curves.easeOutBack,
    builder: (_, v, c) => Transform.scale(
      scale: 0.6 + 0.4 * v,
      child: Container(
        width: 90,
        height: 90,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            transform: GradientRotation(v * math.pi * 2),
            colors: const [Color(0xFFFFC46B), TnColors.saffron, TnColors.navy, Color(0xFFFFC46B)],
          ),
          boxShadow: [
            BoxShadow(
              color: TnColors.saffron.withValues(alpha: 0.35 * v),
              blurRadius: 22,
              spreadRadius: 2,
            ),
          ],
        ),
        child: c,
      ),
    ),
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(color: Color(0xFFFFFBF2), shape: BoxShape.circle),
      child: child,
    ),
  );
}

/// Text with small diamond ornaments on both sides, as in the reference.
class _Ornamented extends StatelessWidget {
  const _Ornamented(this.text, {required this.style, this.color = TnColors.accent});

  final String text;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget orn(bool flip) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!flip) Container(width: 22, height: 1.4, color: color),
        Icon(Icons.diamond_outlined, size: 12, color: color),
        if (flip) Container(width: 22, height: 1.4, color: color),
      ],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        orn(false),
        const SizedBox(width: 8),
        Flexible(
          child: Text(text, textAlign: TextAlign.center, style: style),
        ),
        const SizedBox(width: 8),
        orn(true),
      ],
    );
  }
}

/// Register progress: 1 details → 2 verify.
class _Steps extends StatelessWidget {
  const _Steps({required this.verify});

  final bool verify;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget dot(int n, String label, bool on, bool done) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? TnColors.saffron : const Color(0xFFF3ECE2),
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : Text(
                  '$n',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: on ? Colors.white : TnColors.muted,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: on ? TnColors.navy : TnColors.muted,
          ),
        ),
      ],
    );
    return Row(
      children: [
        dot(1, l.regStepDetails, true, verify),
        Expanded(
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3ECE2),
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              widthFactor: verify ? 1 : 0.15,
              child: Container(
                decoration: BoxDecoration(
                  color: TnColors.saffron,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        dot(2, l.regStepVerify, verify, false),
      ],
    );
  }
}

/// Three reasons to sign up, popping in one after another.
class _Perks extends StatelessWidget {
  const _Perks();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (Icons.toll_rounded, l.regPerkCoins, const Color(0xFFE07A2E), const Color(0xFFFFF1E2)),
      (Icons.temple_hindu_rounded, l.regPerkSeva, const Color(0xFF2B59C3), const Color(0xFFE8EEFB)),
      (
        Icons.family_restroom_rounded,
        l.regPerkFamily,
        const Color(0xFF2F7D5B),
        const Color(0xFFE6F4EC),
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label, fg, bg)) in items.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 450 + 140 * i),
                curve: Curves.easeOutBack,
                builder: (_, v, c) => Transform.scale(
                  scale: 0.7 + 0.3 * v,
                  child: Opacity(opacity: v.clamp(0, 1), child: c),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: fg, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: fg,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.register, required this.onChanged});

  final bool register;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tab(String label, bool value) {
      final selected = register == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChanged == null ? null : () => onChanged!(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: selected ? Colors.white : TnColors.ink,
                ),
                textAlign: TextAlign.center,
                child: Text(label),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3ECE2),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutBack,
              alignment: register ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [TnColors.navy, Color(0xFF2F5FA0)]),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(color: Color(0x401C3C6B), blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(children: [tab(l.tabLogin, false), tab(l.tabRegister, true)]),
        ],
      ),
    );
  }
}

/// Input with a tinted icon box on the left and a small label above the text;
/// glows saffron while focused.
class _IconField extends StatefulWidget {
  const _IconField({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  State<_IconField> createState() => _IconFieldState();
}

class _IconFieldState extends State<_IconField> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) => Focus(
    onFocusChange: (f) => setState(() => _focus = f),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _focus ? TnColors.saffron : const Color(0xFFE6DFD4),
          width: _focus ? 1.6 : 1,
        ),
        color: _focus ? const Color(0xFFFFFBF5) : Colors.white,
        boxShadow: _focus
            ? [BoxShadow(color: TnColors.saffron.withValues(alpha: 0.18), blurRadius: 14)]
            : const [],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 56,
              decoration: BoxDecoration(
                color: _focus ? const Color(0xFFFFEBD6) : const Color(0xFFF6F1EA),
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(17)),
              ),
              child: Icon(widget.icon, color: _focus ? TnColors.saffron : TnColors.navy),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: _focus ? TnColors.saffron : TnColors.muted,
                        fontWeight: _focus ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    widget.child,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _GradientButton extends StatefulWidget {
  const _GradientButton({required this.label, required this.busy, required this.onPressed});

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _down ? 0.97 : 1,
    duration: const Duration(milliseconds: 120),
    child: AnimatedOpacity(
      opacity: widget.busy ? 0.7 : 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(color: Color(0x55E07A2E), blurRadius: 18, offset: Offset(0, 8)),
          ],
        ),
        child: Material(
          borderRadius: BorderRadius.circular(30),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            height: 56,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF29A45), TnColors.saffron, Color(0xFFC85A1E)],
              ),
            ),
            child: InkWell(
              onTap: widget.busy ? null : widget.onPressed,
              onHighlightChanged: (v) => setState(() => _down = v),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // One shine sweep when the button appears.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: -1, end: 2),
                        duration: const Duration(milliseconds: 1800),
                        curve: Curves.easeInOut,
                        builder: (_, v, _) => DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(v - 0.6, -1),
                              end: Alignment(v, 1),
                              colors: const [
                                Color(0x00FFFFFF),
                                Color(0x44FFFFFF),
                                Color(0x00FFFFFF),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.busy)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  else
                    Text(
                      widget.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  const Positioned(
                    right: 8,
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: Color(0x33FFFFFF),
                      child: Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _OrDivider extends StatelessWidget {
  const _OrDivider(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider()),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(text, style: const TextStyle(color: TnColors.muted)),
      ),
      const Expanded(child: Divider()),
    ],
  );
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const Key('guest'),
        borderRadius: BorderRadius.circular(16),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDE2EC)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: Color(0xFFEFF2F9), shape: BoxShape.circle),
                child: const Icon(Icons.person_search_outlined, color: TnColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.continueAsGuest,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: TnColors.navy,
                        fontSize: 16,
                      ),
                    ),
                    Text(l.guestSub, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: TnColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String glyph;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: title,
    child: GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFF4E8) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? TnColors.saffron : const Color(0xFFE6DFD4),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Color(0xFFF2F4F8), shape: BoxShape.circle),
                  child: Text(
                    glyph,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TnColors.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
              ],
            ),
          ),
          if (selected)
            const Positioned(
              right: -6,
              top: -6,
              child: CircleAvatar(
                radius: 11,
                backgroundColor: TnColors.saffron,
                child: Icon(Icons.check_rounded, color: Colors.white, size: 15),
              ),
            ),
        ],
      ),
    ),
  );
}
