import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/place_images.dart';
import '../../reviews/presentation/reviews_section.dart';
import '../data/bookings_repository.dart';
import 'checkout_flow.dart';

/// Search dates shared by the list and detail screens.
class StayQuery {
  const StayQuery({required this.checkIn, required this.checkOut, this.guests = 2, this.rooms = 1});

  factory StayQuery.tonight() {
    final today = DateTime.parse(istDateString());
    return StayQuery(checkIn: today, checkOut: today.add(const Duration(days: 1)));
  }

  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;

  String get checkInStr => DateFormat('yyyy-MM-dd').format(checkIn);
  String get checkOutStr => DateFormat('yyyy-MM-dd').format(checkOut);
  int get nights => checkOut.difference(checkIn).inDays;

  StayQuery copyWith({DateTime? checkIn, DateTime? checkOut, int? guests, int? rooms}) => StayQuery(
    checkIn: checkIn ?? this.checkIn,
    checkOut: checkOut ?? this.checkOut,
    guests: guests ?? this.guests,
    rooms: rooms ?? this.rooms,
  );

  @override
  bool operator ==(Object other) =>
      other is StayQuery &&
      other.checkInStr == checkInStr &&
      other.checkOutStr == checkOutStr &&
      other.guests == guests &&
      other.rooms == rooms;

  @override
  int get hashCode => Object.hash(checkInStr, checkOutStr, guests, rooms);
}

class StayQueryController extends Notifier<StayQuery> {
  @override
  StayQuery build() => StayQuery.tonight();

  void set(StayQuery q) => state = q;
}

final stayQueryProvider = NotifierProvider<StayQueryController, StayQuery>(StayQueryController.new);

/// Stay tab: 'hotel' or 'dharamshala' (both listed under Stay).
final stayKindProvider = NotifierProvider<StayKind, String>(StayKind.new);

class StayKind extends Notifier<String> {
  @override
  String build() => 'hotel';

  void set(String v) => state = v;
}

final hotelsProvider = FutureProvider<List<HotelResponse>>((ref) {
  final q = ref.watch(stayQueryProvider);
  return ref
      .watch(bookingsRepositoryProvider)
      .hotels(
        checkIn: q.checkInStr,
        checkOut: q.checkOutStr,
        guests: q.guests,
        rooms: q.rooms,
        kind: ref.watch(stayKindProvider),
      );
});

final hotelProvider = FutureProvider.family<HotelResponse, String>((ref, id) {
  final q = ref.watch(stayQueryProvider);
  return ref
      .watch(bookingsRepositoryProvider)
      .hotel(id, checkIn: q.checkInStr, checkOut: q.checkOutStr, guests: q.guests, rooms: q.rooms);
});

const _cardShadow = [BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6))];

IconData _amenityIcon(String a) {
  final s = a.toLowerCase();
  if (s.contains('wifi') || s.contains('wi-fi')) return Icons.wifi_rounded;
  if (RegExp(r'\bac\b').hasMatch(s) || s.contains('air')) return Icons.ac_unit_rounded;
  if (s.contains('park')) return Icons.local_parking_rounded;
  if (s.contains('food') ||
      s.contains('restaurant') ||
      s.contains('bhojan') ||
      s.contains('meal')) {
    return Icons.restaurant_rounded;
  }
  if (s.contains('hot water') || s.contains('geyser')) return Icons.hot_tub_rounded;
  if (s.contains('lift') || s.contains('elevator')) return Icons.elevator_rounded;
  if (s.contains('tv')) return Icons.tv_rounded;
  if (s.contains('temple') || s.contains('mandir')) return Icons.temple_hindu_rounded;
  if (s.contains('power')) return Icons.bolt_rounded;
  return Icons.check_circle_outline_rounded;
}

/// Check-in / check-out / guests card used on the list and detail pages.
class _StayBar extends ConsumerWidget {
  const _StayBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final q = ref.watch(stayQueryProvider);
    final day = DateFormat('d MMM');
    final week = DateFormat('EEE');
    Future<void> pick() async {
      final now = DateTime.parse(istDateString());
      final r = await showDateRangePicker(
        context: context,
        firstDate: now,
        lastDate: now.add(const Duration(days: 365)),
        initialDateRange: DateTimeRange(start: q.checkIn, end: q.checkOut),
      );
      if (r != null && r.duration.inDays >= 1) {
        ref.read(stayQueryProvider.notifier).set(q.copyWith(checkIn: r.start, checkOut: r.end));
      }
    }

    Widget date(String label, DateTime d, CrossAxisAlignment a) => Expanded(
      child: Column(
        crossAxisAlignment: a,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: TnColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            day.format(d),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: TnColors.ink),
          ),
          Text(week.format(d), style: const TextStyle(fontSize: 12, color: TnColors.muted)),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      decoration: BoxDecoration(
        color: TnColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cardShadow,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: pick,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                children: [
                  date(l.checkIn, q.checkIn, CrossAxisAlignment.start),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: TnColors.saffron.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l.nightsCount(q.nights),
                      style: const TextStyle(
                        color: TnColors.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  date(l.checkOut, q.checkOut, CrossAxisAlignment.end),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: TnColors.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
            child: Row(
              children: [
                const Icon(Icons.people_alt_rounded, size: 20, color: TnColors.saffron),
                const SizedBox(width: 8),
                Text(l.guests, style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                _Stepper(
                  label: l.guests,
                  value: q.guests,
                  min: 1,
                  max: 12,
                  onChanged: (v) => ref.read(stayQueryProvider.notifier).set(q.copyWith(guests: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: '$label −',
        icon: const Icon(Icons.remove_circle_outline_rounded, color: TnColors.navy),
        onPressed: value > min ? () => onChanged(value - 1) : null,
      ),
      Text(
        '$value',
        semanticsLabel: '$value $label',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      IconButton(
        tooltip: '$label +',
        icon: const Icon(Icons.add_circle_rounded, color: TnColors.navy),
        onPressed: value < max ? () => onChanged(value + 1) : null,
      ),
    ],
  );
}

class HotelsScreen extends ConsumerWidget {
  const HotelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hotels = ref.watch(hotelsProvider);
    final kind = ref.watch(stayKindProvider);
    Widget tab(String value, IconData icon, String label) {
      final on = kind == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => ref.read(stayKindProvider.notifier).set(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: on ? TnColors.navy : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: on ? TnColors.paper : TnColors.navy),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: on ? TnColors.paper : TnColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: TnColors.paper,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: TnColors.paper,
            surfaceTintColor: Colors.transparent,
            title: Text(
              l.stays,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: TnColors.navy,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: TnColors.paper2,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  tab('hotel', Icons.hotel_rounded, l.stayHotels),
                  tab('dharamshala', Icons.temple_hindu_rounded, l.stayDharamshala),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: _StayBar()),
          ...hotels.when(
            loading: () => [
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            ],
            error: (e, _) => [
              SliverFillRemaining(
                child: Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(hotelsProvider),
                    child: Text(errorText(context, e)),
                  ),
                ),
              ),
            ],
            data: (list) => list.isEmpty
                ? [const SliverFillRemaining(child: EmptyState(icon: Icons.bed_outlined))]
                : [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                      sliver: SliverList.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (_, i) => _HotelCard(hotel: list[i]),
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({required this.hotel});

  final HotelResponse hotel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final price = hotel.displayFromPricePaise ?? hotel.fromPricePaise;
    return InkWell(
      onTap: () => context.push('/book/hotels/${hotel.id}'),
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          color: TnColors.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: _cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              child: SizedBox(
                height: 186,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CoverImage(hotel.coverUrl, height: 186, radius: 0, fallbackAsset: stayImage),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x00000000), Color(0xB30C1A30)],
                        ),
                      ),
                    ),
                    if (hotel.ratingCount > 0)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: TnColors.success,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '★ ${hotel.ratingAvg.toStringAsFixed(1)}  (${hotel.ratingCount})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    if (price != null)
                      Positioned(
                        right: 14,
                        bottom: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatRupees(price, locale: context.lang),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              '${l.perNight} · ${l.stInclTax}',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: TnColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 14, color: TnColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hotel.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: TnColors.muted, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  if (hotel.amenities.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final a in hotel.amenities.take(3)) _AmenityChip(a),
                        if (hotel.amenities.length > 3)
                          Text(
                            '+${hotel.amenities.length - 3}',
                            style: const TextStyle(
                              color: TnColors.accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  const _AmenityChip(this.a);

  final String a;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: TnColors.paper,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: TnColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_amenityIcon(a), size: 13, color: TnColors.navy),
        const SizedBox(width: 4),
        Text(a, style: const TextStyle(fontSize: 12, color: TnColors.ink)),
      ],
    ),
  );
}

class HotelDetailScreen extends ConsumerWidget {
  const HotelDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hotel = ref.watch(hotelProvider(id));
    return AsyncView(
      value: hotel,
      onRetry: () => ref.invalidate(hotelProvider(id)),
      builder: (h) {
        final policy = h.cancellationPolicy;
        Widget card(Widget child) => Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TnColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TnColors.line),
          ),
          child: child,
        );
        Widget heading(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Text(
            t,
            style: const TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: TnColors.navy,
            ),
          ),
        );
        return Scaffold(
          backgroundColor: TnColors.paper,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 250,
                backgroundColor: TnColors.navy,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    h.name,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cormorant',
                      fontWeight: FontWeight.w700,
                      fontSize: 21,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CoverImage(h.coverUrl, height: 250, radius: 0, fallbackAsset: stayImage),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x66000000), Color(0x00000000), Color(0xCC0C1A30)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 16, color: TnColors.muted),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                h.address,
                                style: const TextStyle(color: TnColors.muted, fontSize: 13),
                              ),
                            ),
                            if (h.ratingCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: TnColors.success,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '★ ${h.ratingAvg.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _TimeBox(
                              icon: Icons.login_rounded,
                              label: l.checkIn,
                              value: h.checkinTime,
                            ),
                            const SizedBox(width: 10),
                            _TimeBox(
                              icon: Icons.logout_rounded,
                              label: l.checkOut,
                              value: h.checkoutTime,
                            ),
                          ],
                        ),
                        if (h.description != null) ...[
                          const SizedBox(height: 12),
                          Text(h.description!, style: const TextStyle(height: 1.4)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _StayBar()),
              if (h.amenities.isNotEmpty)
                SliverToBoxAdapter(
                  child: card(
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final a in h.amenities) _AmenityChip(a)],
                    ),
                  ),
                ),
              SliverToBoxAdapter(child: heading(l.selectRoom)),
              SliverList.list(
                children: [
                  for (final r in h.roomTypes ?? const <RoomTypeResponse>[])
                    _RoomTile(hotel: h, room: r),
                ],
              ),
              SliverToBoxAdapter(child: heading(l.cancellationPolicy)),
              SliverToBoxAdapter(
                child: card(
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: TnColors.success),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.freeCancellation(
                            '${policy.freeUntilHoursBefore}',
                            '${policy.penaltyPctAfter}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ReviewsSection(targetType: 'hotel', targetId: h.id),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        );
      },
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: TnColors.paper, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: TnColors.saffron),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: TnColors.muted)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    ),
  );
}

class _RoomTile extends ConsumerWidget {
  const _RoomTile({required this.hotel, required this.room});

  final HotelResponse hotel;
  final RoomTypeResponse room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final q = ref.watch(stayQueryProvider);
    final available = room.available ?? true;
    final base = room.stayTotalPaise ?? room.basePricePaise * q.nights * q.rooms;
    // Show what the guest pays: the API's GST + platform-fee ratio for this room.
    final total = room.basePricePaise > 0
        ? (base * room.displayPricePaise / room.basePricePaise).round()
        : base;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TnColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _cardShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: TnColors.saffron.withValues(alpha: 0.12),
            child: const Icon(Icons.king_bed_rounded, color: TnColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: TnColors.ink,
                  ),
                ),
                Text(
                  '${l.guests}: ${room.maxGuests} · ${l.nightsCount(q.nights)}',
                  style: const TextStyle(color: TnColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupees(total, locale: context.lang),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: TnColors.navy,
                  ),
                ),
                if (room.roomsLeft != null && room.roomsLeft! <= 3)
                  Text(
                    l.roomsLeft(room.roomsLeft!.toInt()),
                    style: const TextStyle(
                      color: TnColors.sos,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          FilledButton(
            onPressed: available
                ? () => placeOrder(
                    context,
                    ref,
                    CreateOrderDto(
                      type: 'hotel',
                      hotel: HotelOrderDto(
                        roomTypeId: room.id,
                        checkIn: q.checkInStr,
                        checkOut: q.checkOutStr,
                        guests: q.guests,
                        rooms: q.rooms,
                      ),
                    ),
                    description: '${hotel.name} · ${room.name}',
                  )
                : null,
            child: Text(l.bookNow),
          ),
        ],
      ),
    );
  }
}
