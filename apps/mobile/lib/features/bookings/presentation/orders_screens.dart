import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/bookings_repository.dart';
import 'checkout_flow.dart';

String orderStatusLabel(BuildContext context, String status) {
  final l = context.l10n;
  return switch (status) {
    'pending' => l.orderStatus_pending,
    'confirmed' => l.orderStatus_confirmed,
    'in_progress' => l.orderStatus_in_progress,
    'completed' => l.orderStatus_completed,
    'cancelled' => l.orderStatus_cancelled,
    'refunded' => l.orderStatus_refunded,
    _ => status,
  };
}

Color orderStatusColor(String status) => switch (status) {
  'confirmed' || 'completed' => TnColors.success,
  'pending' || 'in_progress' => TnColors.saffron,
  _ => TnColors.muted,
};

IconData orderIcon(String type) => switch (type) {
  'hotel' => Icons.bed_outlined,
  'cab' => Icons.local_taxi_outlined,
  'food' => Icons.restaurant_outlined,
  'experience' => Icons.sailing_outlined,
  _ => Icons.train_outlined,
};

String orderTitle(OrderResponse o) {
  final snap = o.items.isEmpty ? null : o.items.first.snapshot;
  final name = snap?['name'] ?? snap?['title'] ?? snap?['hotelName'] ?? snap?['restaurantName'];
  if (name is String) return name;
  final vc = snap?['vehicleClass'];
  if (o.type == 'cab' && vc is String && vc.isNotEmpty) {
    return '${vc[0].toUpperCase()}${vc.substring(1)} cab';
  }
  return o.code;
}

/// Where the booking starts: cab pickup, else the vendor's name.
String? orderPlace(OrderResponse o) {
  final d = o.details;
  final cab = d['cab'];
  if (cab is Map && cab['pickup'] is Map) {
    final a = (cab['pickup'] as Map)['address'];
    if (a is String && a.isNotEmpty) return a.split(',').first;
  }
  final v = d['vendorName'];
  return v is String ? v : null;
}

String _itemLabel(OrderItemResponse it) {
  final snap = it.snapshot;
  final name = snap['name'] ?? snap['title'] ?? snap['roomTypeName'];
  if (name is String && name.isNotEmpty) return name;
  final t = it.itemType.replaceAll('_', ' ');
  return t.isEmpty ? t : '${t[0].toUpperCase()}${t.substring(1)}';
}

const _softBlue = Color(0xFFEAF1FB);

/// Light sky gradient with a temple fading in on the right.
class _BookingsHeader extends StatelessWidget {
  const _BookingsHeader({required this.child, this.height = 190});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFDDE9F8), Color(0xFFFFFBF6)],
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: 210,
          child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              colors: [Colors.transparent, Colors.black],
              stops: [0, 0.55],
            ).createShader(r),
            blendMode: BlendMode.dstIn,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black, Colors.transparent],
                stops: [0.6, 1],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: Opacity(
                opacity: 0.85,
                child: Image.asset('assets/images/canva/prem-mandir.jpg', fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        SafeArea(bottom: false, child: child),
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(status);
    final done = status == 'completed' || status == 'confirmed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(done ? Icons.check_circle_rounded : Icons.schedule_rounded, size: 16, color: c),
          const SizedBox(width: 4),
          Text(
            orderStatusLabel(context, status),
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: _softBlue, borderRadius: BorderRadius.circular(14)),
    child: Icon(icon, color: TnColors.navy, size: 26),
  );
}

BoxDecoration _cardDeco() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  boxShadow: const [BoxShadow(color: Color(0x141C3C6B), blurRadius: 16, offset: Offset(0, 6))],
);

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF6),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ordersProvider),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _BookingsHeader(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (context.canPop())
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: TnColors.navy),
                          onPressed: () => context.pop(),
                        )
                      else
                        const SizedBox(height: 40),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.myBookings,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: TnColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(l.bookingsSub, style: const TextStyle(color: TnColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ...switch (ref.watch(ordersProvider)) {
              AsyncData(:final value) => [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  sliver: SliverList.separated(
                    itemCount: value.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => _OrderCard(value[i]),
                  ),
                ),
                SliverToBoxAdapter(child: _NoMore(first: value.isEmpty)),
              ],
              AsyncError(:final error) => [
                SliverToBoxAdapter(
                  child: ErrorPanel(error: error, onRetry: () => ref.invalidate(ordersProvider)),
                ),
              ],
              _ => [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.o);

  final OrderResponse o;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final when = DateTime.parse(o.serviceStartsAt ?? o.createdAt);
    final place = orderPlace(o);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/book/orders/${o.id}'),
        child: Ink(
          decoration: _cardDeco(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  _IconBox(orderIcon(o.type)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orderTitle(o),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16.5,
                            color: TnColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${o.code} · ${formatRupees(o.totalPaise, locale: context.lang)}',
                          style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(o.status),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              Row(
                children: [
                  Expanded(
                    child: _Meta(
                      Icons.calendar_month_outlined,
                      l.tripDate,
                      formatIstDate(when, locale: context.lang),
                    ),
                  ),
                  Container(width: 1, height: 34, color: const Color(0xFFE8E4DC)),
                  const SizedBox(width: 12),
                  Expanded(child: _Meta(Icons.place_outlined, l.bookingFrom, place ?? '—')),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(color: _softBlue, shape: BoxShape.circle),
                    child: const Icon(Icons.chevron_right_rounded, color: TnColors.navy),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: TnColors.navy),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
          ],
        ),
      ),
    ],
  );
}

class _NoMore extends StatelessWidget {
  const _NoMore({required this.first});

  final bool first;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
      child: Column(
        children: [
          Icon(Icons.temple_hindu_outlined, size: 96, color: TnColors.navy.withValues(alpha: 0.15)),
          const SizedBox(height: 12),
          Text(
            first ? l.noBookingsYet : l.noMoreBookings,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: TnColors.navy),
          ),
          const SizedBox(height: 4),
          Text(l.bookNextTrip, style: const TextStyle(color: TnColors.muted)),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: TnColors.navy,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.directions_car_rounded),
            label: Text(l.bookATrip),
            onPressed: () => context.go('/book'),
          ),
        ],
      ),
    );
  }
}

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final order = ref.watch(orderProvider(id));
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF6),
      body: AsyncView(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(id)),
        builder: (o) {
          final money = context.lang;
          final when = o.serviceStartsAt == null ? null : DateTime.parse(o.serviceStartsAt!);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(orderProvider(id)),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _BookingsHeader(
                    height: 120,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                      child: Row(
                        children: [
                          Container(
                            margin: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_rounded, color: TnColors.navy),
                              onPressed: () => context.pop(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l.bookingDetails,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: TnColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  sliver: SliverList.list(
                    children: [
                      Container(
                        decoration: _cardDeco(),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            _IconBox(orderIcon(o.type)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    orderTitle(o),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16.5,
                                      color: TnColors.navy,
                                    ),
                                  ),
                                  Text(
                                    o.code,
                                    style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                            _StatusChip(o.status),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: _cardDeco(),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (when != null) ...[
                              _Meta(
                                Icons.calendar_month_outlined,
                                l.tripDateTime,
                                '${formatIstDate(when, locale: money)} · ${formatIstTime(when)} IST',
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(height: 1),
                              ),
                            ],
                            if (orderPlace(o) != null) ...[
                              _Meta(Icons.place_outlined, l.bookingFrom, orderPlace(o)!),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(height: 1),
                              ),
                            ],
                            for (final it in o.items)
                              _Line(
                                orderIcon(o.type),
                                '${_itemLabel(it)}${it.stayDate != null ? ' · ${it.stayDate}' : ''}',
                                '${it.quantity} × ${formatRupees(it.unitPricePaise, locale: money)}',
                              ),
                            if (o.discountPaise > 0)
                              _Line(
                                Icons.local_offer_outlined,
                                l.discount,
                                '− ${formatRupees(o.discountPaise, locale: money)}',
                              ),
                            _Line(
                              Icons.receipt_long_outlined,
                              l.taxes,
                              formatRupees(o.taxPaise, locale: money),
                            ),
                            if (o.feePaise > 0)
                              _Line(
                                Icons.groups_outlined,
                                l.fees,
                                formatRupees(o.feePaise, locale: money),
                              ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: _softBlue,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    l.total,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                      color: TnColors.navy,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatRupees(o.totalPaise, locale: money),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 22,
                                      color: TnColors.navy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if ((o.refundedPaise ?? 0) > 0) ...[
                              const SizedBox(height: 8),
                              Text(
                                l.refundAmount(formatRupees(o.refundedPaise!, locale: money)),
                                style: const TextStyle(color: TnColors.success),
                              ),
                            ],
                            if (o.history != null && o.history!.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  const Icon(Icons.payments_outlined, color: TnColors.navy),
                                  const SizedBox(width: 8),
                                  Text(
                                    l.paymentStatus,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: TnColors.navy,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              for (var i = 0; i < o.history!.length; i++)
                                _Step(
                                  label: orderStatusLabel(context, o.history![i].to),
                                  at: DateTime.parse(o.history![i].at),
                                  last: i == o.history!.length - 1,
                                ),
                            ],
                            if (o.status == 'completed') ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF6EC),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: TnColors.success,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l.tripCompleted,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15.5,
                                            ),
                                          ),
                                          Text(
                                            l.thanksForTravelling,
                                            style: const TextStyle(fontSize: 12.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (o.status == 'pending')
                        FilledButton(
                          onPressed: () async {
                            try {
                              final intent = await ref.read(bookingsRepositoryProvider).pay(o.id);
                              if (context.mounted) {
                                await payForOrder(
                                  context,
                                  ref,
                                  o.id,
                                  intent,
                                  description: orderTitle(o),
                                );
                              }
                            } on Object catch (e) {
                              if (context.mounted) showSnack(context, errorText(context, e));
                            }
                          },
                          child: Text(l.payNow(formatRupees(o.totalPaise, locale: money))),
                        ),
                      if (o.type == 'cab' &&
                          (o.status == 'confirmed' || o.status == 'in_progress'))
                        OutlinedButton.icon(
                          icon: const Icon(Icons.my_location),
                          label: Text(l.trackRide),
                          onPressed: () => _showTracking(context, ref, o.id),
                        ),
                      if (o.status == 'pending' || o.status == 'confirmed') ...[
                        const SizedBox(height: 8),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: TnColors.sos),
                          onPressed: () => _cancel(context, ref, o),
                          child: Text(l.cancelBooking),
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

  Future<void> _cancel(BuildContext context, WidgetRef ref, OrderResponse o) async {
    final l = context.l10n;
    final repo = ref.read(bookingsRepositoryProvider);
    try {
      final preview = await repo.cancellationPreview(o.id);
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.cancelBooking),
          content: Text(
            preview.allowed
                ? l.refundAmount(formatRupees(preview.refundPaise, locale: context.lang))
                : preview.reason,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            if (preview.allowed)
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.cancelBooking)),
          ],
        ),
      );
      if (ok != true) return;
      await repo.cancel(o.id, idempotencyKey: ApiClient.newIdempotencyKey());
      ref
        ..invalidate(orderProvider(o.id))
        ..invalidate(ordersProvider);
    } on Object catch (e) {
      if (context.mounted) showSnack(context, errorText(context, e));
    }
  }

  Future<void> _showTracking(BuildContext context, WidgetRef ref, String orderId) async {
    try {
      final t = await ref.read(bookingsRepositoryProvider).tracking(orderId);
      if (!context.mounted) return;
      final hasFix = t.lat != null && t.lng != null;
      await showModalBottomSheet<void>(
        useRootNavigator: true,
        context: context,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.driverLocation, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (hasFix)
                FilledButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: Text(context.l10n.trackRide),
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.google.com/maps/search/?api=1&query=${t.lat},${t.lng}'),
                    mode: LaunchMode.externalApplication,
                  ),
                )
              else
                Text(context.l10n.loading),
            ],
          ),
        ),
      );
    } on Object catch (e) {
      if (context.mounted) showSnack(context, errorText(context, e));
    }
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFFF0ECE4))),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20, color: TnColors.navy),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

/// One step of the status timeline.
class _Step extends StatelessWidget {
  const _Step({required this.label, required this.at, required this.last});

  final String label;
  final DateTime at;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: last ? TnColors.navy : const Color(0xFFEAF6EC),
                  border: Border.all(color: last ? TnColors.navy : TnColors.success, width: 2.5),
                ),
                child: last ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
              ),
              if (!last)
                Expanded(
                  child: Container(width: 2, color: TnColors.success.withValues(alpha: 0.4)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                Text(
                  '${formatIstDate(at, locale: context.lang)} ${formatIstTime(at)}',
                  style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
