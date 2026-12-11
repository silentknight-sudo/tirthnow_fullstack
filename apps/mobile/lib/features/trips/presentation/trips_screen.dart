import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../bookings/presentation/checkout_flow.dart';
import '../../safety/presentation/sos_screen.dart' show emergencyContactsProvider;
import '../data/trips_repository.dart';

/// Opens WhatsApp with [text]; falls back to the system share sheet.
Future<void> shareOnWhatsApp(String text) async {
  final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

String _when(BuildContext context, String iso) =>
    DateFormat('d MMM, HH:mm', context.lang).format(toIst(DateTime.parse(iso)));

/// My Trips: start or end a pilgrimage, share it, family tracking, history.
class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final active = ref.watch(activeTripProvider);
    final history = ref.watch(tripHistoryProvider);
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(
        backgroundColor: TnColors.paper,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.myTrips,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(activeTripProvider)
            ..invalidate(tripHistoryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            active.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) =>
                  Text(errorText(context, e), style: const TextStyle(color: TnColors.sos)),
              data: (t) => t == null ? const _StartTrip() : _ActiveTrip(trip: t),
            ),
            const SizedBox(height: 22),
            _SectionTitle(l.tripsMore),
            const SizedBox(height: 10),
            Row(
              children: [
                _LinkTile(
                  icon: Icons.family_restroom_rounded,
                  color: const Color(0xFF7048E8),
                  title: l.familyTracking,
                  onTap: () => context.push('/trips/family'),
                ),
                const SizedBox(width: 10),
                _LinkTile(
                  icon: Icons.confirmation_number_rounded,
                  color: TnColors.navy,
                  title: l.myBookings,
                  onTap: () => context.go('/book/orders'),
                ),
                const SizedBox(width: 10),
                _LinkTile(
                  icon: Icons.auto_awesome,
                  color: TnColors.saffron,
                  title: l.planGroupYatra,
                  onTap: () => context.push('/guide/planner'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            history.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) =>
                  Text(errorText(context, e), style: const TextStyle(color: TnColors.sos)),
              data: (list) {
                final past = list.where((t) => t.status == 'ended').toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _SectionTitle(l.tripHistory)),
                        if (past.isNotEmpty)
                          Text(
                            l.tripsDone(past.length),
                            style: const TextStyle(
                              color: TnColors.success,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (past.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _cardShadow,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: TnColors.saffron.withValues(alpha: 0.12),
                              ),
                              child: const Icon(
                                Icons.hiking_rounded,
                                color: TnColors.saffron,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l.noPastTrips,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: TnColors.muted),
                            ),
                          ],
                        ),
                      )
                    else
                      for (var i = 0; i < past.length; i++)
                        _HistoryItem(trip: past[i], last: i == past.length - 1),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

const _cardShadow = [BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6))];

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Cormorant',
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: TnColors.navy,
    ),
  );
}

/// One finished trip on a vertical timeline.
class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.trip, required this.last});

  final TripResponse trip;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = trip;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TnColors.saffron,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x55E07A2E), blurRadius: 6)],
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: TnColors.accentSoft.withValues(alpha: 0.4)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: _cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: TnColors.ink,
                          ),
                        ),
                      ),
                      const Icon(Icons.verified_rounded, color: TnColors.success, size: 18),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 14, color: TnColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            _when(context, t.startedAt),
                            if (t.endedAt != null) _when(context, t.endedAt!),
                          ].join('  →  '),
                          style: const TextStyle(
                            color: TnColors.muted,
                            fontSize: 12.5,
                            fontFeatures: liningFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (t.fromPlace != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.place_rounded, size: 14, color: TnColors.saffron),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l.fromPlace(t.fromPlace!),
                            style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartTrip extends ConsumerStatefulWidget {
  const _StartTrip();

  @override
  ConsumerState<_StartTrip> createState() => _StartTripState();
}

class _StartTripState extends ConsumerState<_StartTrip> {
  final _title = TextEditingController();
  final _from = TextEditingController();
  bool _share = false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _from.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!requireSignedIn(context, ref)) return;
    final l = context.l10n;
    if (_share) {
      // Prominent disclosure before any location is collected for sharing.
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.locationDisclosureTitle),
          content: Text(l.locationDisclosureBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.locationNotNow)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.locationAllow)),
          ],
        ),
      );
      if (ok == null || !mounted) return;
      if (!ok) setState(() => _share = false);
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(activeTripProvider.notifier)
          .start(
            title: _title.text.trim().isEmpty ? null : _title.text.trim(),
            from: _from.text.trim().isEmpty ? null : _from.text.trim(),
            share: _share,
          );
      if (mounted) showSnack(context, l.tripStartedMsg);
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [TnColors.night, TnColors.navy, Color(0xFF2B4F86)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x401C3C6B), blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TnColors.saffron.withValues(alpha: 0.2),
                ),
                child: const Icon(Icons.route_rounded, color: TnColors.accentSoft),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l.startPilgrimage,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l.startPilgrimageSub, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            maxLength: 80,
            decoration: _field(l.tripTitleHint, Icons.edit_road_rounded),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _from,
            maxLength: 80,
            decoration: _field(l.travellingFrom, Icons.my_location_rounded),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _share,
            activeThumbColor: TnColors.saffron,
            onChanged: (v) => setState(() => _share = v),
            title: Text(l.shareLiveLocation, style: const TextStyle(color: Colors.white)),
            subtitle: Text(
              l.shareConsent,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: TnColors.saffron,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _busy ? null : _start,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l.startTrip),
          ),
        ],
      ),
    );
  }
}

class _ActiveTrip extends ConsumerStatefulWidget {
  const _ActiveTrip({required this.trip});

  final TripResponse trip;

  @override
  ConsumerState<_ActiveTrip> createState() => _ActiveTripState();
}

class _ActiveTripState extends ConsumerState<_ActiveTrip> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _end() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.endTrip),
        content: Text(l.endTripConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.endTrip)),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await ref.read(activeTripProvider.notifier).end();
      if (mounted) showSnack(context, l.tripEndedMsg);
    });
  }

  Future<void> _sendToFamily() async {
    final l = context.l10n;
    final contacts = await ref
        .read(emergencyContactsProvider.future)
        .catchError((Object _) => <EmergencyContactResponse>[]);
    if (!mounted) return;
    if (contacts.isEmpty) {
      showSnack(context, l.addFamilyContactsFirst);
      await context.push('/profile/contacts');
      return;
    }
    final chosen = await showModalBottomSheet<List<String>>(
      context: context,
      showDragHandle: true,
      builder: (_) => _PickContactsSheet(contacts: contacts),
    );
    if (chosen == null || chosen.isEmpty) return;
    await _run(() async {
      final r = await ref.read(tripsRepositoryProvider).sendLink(widget.trip.id, chosen);
      if (mounted) showSnack(context, l.linkSentTo(r.sent.map((s) => s.name).join(', ')));
    });
  }

  Future<void> _whatsapp() => _run(() async {
    final s = await ref.read(tripsRepositoryProvider).share(widget.trip.id);
    await shareOnWhatsApp(s.message);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = widget.trip;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [TnColors.night, TnColors.navy, Color(0xFF2B4F86)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x401C3C6B), blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F9E44),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l.tripInProgress,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if (t.sharingLocation)
                const Icon(Icons.sensors_rounded, color: Color(0xFF69DB7C), size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            t.title,
            style: const TextStyle(
              fontFamily: 'Cormorant',
              color: Colors.white,
              fontSize: 28,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              l.startedAt(_when(context, t.startedAt)),
              if (t.fromPlace != null) l.fromPlace(t.fromPlace!),
            ].join(' · '),
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(18),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              activeThumbColor: TnColors.success,
              secondary: Icon(
                t.sharingLocation ? Icons.location_on_rounded : Icons.location_off_rounded,
                color: t.sharingLocation ? const Color(0xFF2F9E44) : TnColors.muted,
              ),
              title: Text(t.sharingLocation ? l.sharingOn : l.sharingPaused),
              subtitle: _Freshness(trip: t),
              value: t.sharingLocation,
              onChanged: _busy
                  ? null
                  : (v) => _run(() => ref.read(activeTripProvider.notifier).setSharing(v)),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: TnColors.saffron,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _busy ? null : _sendToFamily,
            icon: const Icon(Icons.family_restroom_rounded),
            label: Text(l.sendLinkToFamily),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _busy ? null : _whatsapp,
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(l.shareWhatsApp),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _busy ? null : _end,
                  icon: const Icon(Icons.flag_rounded),
                  label: Text(l.endTrip),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Updated 2 min ago" while live; a clear warning when the last fix is old or missing.
class _Freshness extends StatelessWidget {
  const _Freshness({required this.trip});

  final TripResponse trip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!trip.sharingLocation) {
      return Text(l.shareConsent, style: const TextStyle(fontSize: 12));
    }
    final at = trip.lastLocationAt == null ? null : DateTime.parse(trip.lastLocationAt!);
    if (at == null) {
      return Text(l.waitingForGps, style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)));
    }
    final mins = DateTime.now().toUtc().difference(at.toUtc()).inMinutes;
    final stale = mins >= 5;
    return Text(
      stale ? l.locationStale(mins) : l.lastUpdated(_when(context, trip.lastLocationAt!)),
      style: TextStyle(
        fontSize: 12,
        color: stale ? const Color(0xFFB45309) : null,
        fontWeight: stale ? FontWeight.w700 : null,
      ),
    );
  }
}

class _PickContactsSheet extends StatefulWidget {
  const _PickContactsSheet({required this.contacts});

  final List<EmergencyContactResponse> contacts;

  @override
  State<_PickContactsSheet> createState() => _PickContactsSheetState();
}

class _PickContactsSheetState extends State<_PickContactsSheet> {
  final _picked = <String>{};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.sendLinkToFamily,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(l.sendLinkHint, style: const TextStyle(color: TnColors.muted, fontSize: 13)),
            for (final c in widget.contacts)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _picked.contains(c.id),
                onChanged: (v) =>
                    setState(() => v == true ? _picked.add(c.id) : _picked.remove(c.id)),
                title: Text(c.name),
                subtitle: Text(
                  '${c.phoneE164} · ${c.notifyWhatsapp ? 'WhatsApp' : 'SMS'}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked.toList()),
              child: Text(l.sendLink),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                height: 1.2,
                color: TnColors.ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

InputDecoration _field(String hint, IconData icon) => InputDecoration(
  hintText: hint,
  counterText: '',
  filled: true,
  fillColor: Colors.white,
  prefixIcon: Icon(icon, color: TnColors.navy),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
);
