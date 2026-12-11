import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_models.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../data/bookings_repository.dart';
import '../cab_screen.dart';
import 'ride_map.dart';

/// Live ride: finding driver → driver assigned (OTP) → on trip → done.
/// Polls the order and the driver's location every 5 s.
class RideScreen extends ConsumerStatefulWidget {
  const RideScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends ConsumerState<RideScreen> {
  OrderResponse? _order;
  LatLng? _driver;
  Timer? _timer;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_poll());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => unawaited(_poll()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    final repo = ref.read(bookingsRepositoryProvider);
    try {
      final o = await repo.order(widget.orderId);
      LatLng? driver;
      if (o.status == 'confirmed' || o.status == 'in_progress') {
        try {
          final t = await repo.tracking(widget.orderId);
          final lat = t.lat;
          final lng = t.lng;
          if (lat != null && lng != null) driver = LatLng(lat.toDouble(), lng.toDouble());
        } on Object {
          // No fix yet.
        }
      }
      if (!mounted) return;
      setState(() {
        _order = o;
        _driver = driver ?? _driver;
        _error = null;
      });
      if (const {'completed', 'cancelled', 'refunded', 'failed', 'expired'}.contains(o.status)) {
        _timer?.cancel();
        ref.invalidate(ordersProvider);
      }
    } on Object catch (e) {
      if (mounted && _order == null) setState(() => _error = e);
    }
  }

  Future<void> _cancel() async {
    final l = context.l10n;
    final repo = ref.read(bookingsRepositoryProvider);
    try {
      final preview = await repo.cancellationPreview(widget.orderId);
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.rideCancel),
          content: Text(
            preview.allowed
                ? l.refundAmount(formatRupees(preview.refundPaise, locale: context.lang))
                : preview.reason,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            if (preview.allowed)
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.rideCancel)),
          ],
        ),
      );
      if (ok != true) return;
      await repo.cancel(widget.orderId, idempotencyKey: ApiClient.newIdempotencyKey());
      await _poll();
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final o = _order;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Text(errorText(context, _error!)),
        ),
      );
    }
    final cab = (o.details['cab'] as Map?) ?? const {};
    final pickup = latLngOf(cab['pickup']);
    final drop = latLngOf(cab['drop']);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RideMap(pickup: pickup, drop: drop, driver: _driver, bottomPadding: 340),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: TnColors.paper,
                    child: BackButton(
                      onPressed: () =>
                          context.canPop() ? context.pop() : context.go('/book/orders'),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: TnColors.sos),
                    icon: const Icon(Icons.shield_rounded, size: 18),
                    label: Text(l.sosTitle),
                    onPressed: () => context.push('/sos'),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _Sheet(order: o, cab: cab, onCancel: _cancel),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.order, required this.cab, required this.onCancel});

  final OrderResponse order;
  final Map<dynamic, dynamic> cab;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final o = order;
    final vehicle = (cab['vehicle'] as Map?) ?? const {};
    final otp = cab['rideOtp'] as String?;
    final cls = (cab['vehicleClass'] as String?) ?? 'sedan';
    final from = ((cab['pickup'] as Map?)?['address'] as String?) ?? '';
    final to = ((cab['drop'] as Map?)?['address'] as String?) ?? '';
    final assigned = o.subStatus == 'driver_assigned' || vehicle.isNotEmpty;
    final (String title, String sub) = switch (o.status) {
      'pending' => (l.ridePaying, ''),
      'confirmed' when !assigned => (l.rideFinding, l.rideFindingSub),
      'confirmed' => (l.rideDriverComing, l.rideShareOtp),
      'in_progress' => (l.rideOnTrip, to),
      'completed' => (l.rideDone, formatRupees(o.totalPaise, locale: context.lang)),
      _ => (l.rideCancelled, ''),
    };
    final phone = vehicle['driverPhoneE164'] as String?;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: const BoxDecoration(
        color: TnColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [BoxShadow(color: Color(0x2E1C3C6B), blurRadius: 24, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: TnColors.navy,
                height: 1.1,
              ),
            ),
            if (sub.isNotEmpty)
              Text(
                sub,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: TnColors.muted),
              ),
            if (o.status == 'confirmed' && !assigned) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(minHeight: 3),
            ],
            if (assigned && (o.status == 'confirmed' || o.status == 'in_progress')) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: TnColors.saffron.withValues(alpha: 0.12),
                    child: Icon(cabIcon(cls), color: TnColors.accent, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (vehicle['driverName'] as String?) ?? l.rideDriver,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        Text(
                          [
                            vehicle['registrationNo'],
                            vehicle['model'] ?? cabLabel(l, cls),
                          ].whereType<String>().join(' · '),
                          style: const TextStyle(color: TnColors.muted),
                        ),
                      ],
                    ),
                  ),
                  if (phone != null)
                    IconButton.filledTonal(
                      icon: const Icon(Icons.call_rounded),
                      onPressed: () => launchUrl(Uri.parse('tel:$phone')),
                    ),
                ],
              ),
              if (otp != null && o.status == 'confirmed') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: TnColors.navy,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l.rideOtp,
                        style: const TextStyle(
                          color: TnColors.accentSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        otp.split('').join(' '),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 6,
                          color: TnColors.paper,
                          fontFeatures: liningFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            _Stop(color: TnColors.success, text: from),
            _Stop(color: TnColors.saffron, text: to),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('#${o.code}', style: const TextStyle(fontSize: 12, color: TnColors.muted)),
                const Spacer(),
                Text(
                  formatRupees(o.totalPaise, locale: context.lang),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (o.status == 'pending' || o.status == 'confirmed') ...[
              const SizedBox(height: 6),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: TnColors.sos),
                onPressed: onCancel,
                child: Text(l.rideCancel),
              ),
            ],
            if (o.status == 'completed') ...[
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => context.push('/book/orders/${o.id}'),
                child: Text(l.rideRate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}
