import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/data/location_service.dart';
import '../data/bookings_repository.dart';
import 'checkout_flow.dart';
import 'ride/place_search_screen.dart';
import 'ride/ride_map.dart';

/// Ride booking like Uber / Rapido: map with your GPS pickup, "Where to?",
/// then vehicle options with pickup ETA, drop time and fare.
class CabScreen extends ConsumerStatefulWidget {
  const CabScreen({super.key, this.initialDrop});

  /// Opens with the drop already chosen (e.g. "ride here" from a temple).
  final RidePoint? initialDrop;

  @override
  ConsumerState<CabScreen> createState() => _CabScreenState();
}

class _CabScreenState extends ConsumerState<CabScreen> {
  RidePoint? _pickup;
  late RidePoint? _drop = widget.initialDrop;
  List<CabQuoteResponse>? _quotes;
  CabQuoteResponse? _selected;
  bool _loading = false;
  bool _booking = false;
  DateTime? _scheduled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  Future<void> _locate() async {
    final l = context.l10n;
    final fix = await ref.read(locationServiceProvider).current();
    if (!mounted) return;
    setState(
      () => _pickup = RidePoint(l.currentLocation, '', fix.lat.toDouble(), fix.lng.toDouble()),
    );
    if (_drop != null && _quotes == null) unawaited(_estimate());
    final address = await ref.read(bookingsRepositoryProvider).reverseGeocode(fix.lat, fix.lng);
    if (!mounted || address.isEmpty) return;
    final p = _pickup;
    if (p != null && p.lat == fix.lat.toDouble() && p.lng == fix.lng.toDouble()) {
      setState(() => _pickup = RidePoint(address.split(',').first, address, p.lat, p.lng));
    }
  }

  Future<void> _search({bool pickup = false}) async {
    final r = await Navigator.push<(RidePoint, RidePoint)>(
      context,
      MaterialPageRoute(
        builder: (_) => PlaceSearchScreen(pickup: _pickup, drop: _drop, editPickup: pickup),
      ),
    );
    if (r == null) return;
    setState(() {
      _pickup = r.$1;
      _drop = r.$2;
    });
    await _estimate();
  }

  Future<void> _estimate() async {
    final p = _pickup;
    final d = _drop;
    if (p == null || d == null) return;
    setState(() {
      _loading = true;
      _quotes = null;
      _selected = null;
    });
    try {
      final q = await ref
          .read(bookingsRepositoryProvider)
          .cabQuotes(PointDto(lat: p.lat, lng: p.lng), PointDto(lat: d.lat, lng: d.lng));
      q.sort((a, b) => a.displayFarePaise.compareTo(b.displayFarePaise));
      if (!mounted) return;
      setState(() {
        _quotes = q;
        _selected = q.isEmpty ? null : q.first;
      });
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: _scheduled ?? now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 30))),
    );
    if (time == null) return;
    final at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() => _scheduled = at.isAfter(now.add(const Duration(minutes: 5))) ? at : null);
  }

  Future<void> _book() async {
    final q = _selected;
    final p = _pickup;
    final d = _drop;
    if (q == null || p == null || d == null) return;
    setState(() => _booking = true);
    try {
      await placeOrder(
        context,
        ref,
        CreateOrderDto(
          type: 'cab',
          cab: CabOrderDto(
            vendorId: q.vendorId,
            vehicleClass: q.class_,
            pickup: PlaceDto(
              lat: p.lat,
              lng: p.lng,
              address: p.address.isEmpty ? p.name : p.address,
            ),
            drop: PlaceDto(lat: d.lat, lng: d.lng, address: d.address.isEmpty ? d.name : d.address),
            pickupAt: (_scheduled ?? DateTime.now()).toUtc().toIso8601String(),
          ),
        ),
        description: '${p.name} → ${d.name}',
      );
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final quotes = _quotes;
    final route = _selected?.polyline ?? quotes?.firstOrNull?.polyline;
    final panelOpen = _drop != null;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RideMap(
              pickup: _pickup?.latLng,
              drop: _drop?.latLng,
              route: route == null ? null : decodePolyline(route),
              bottomPadding: panelOpen ? 380 : 220,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: TnColors.paper,
                    child: BackButton(onPressed: () => Navigator.maybePop(context)),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    backgroundColor: TnColors.paper,
                    child: IconButton(
                      icon: const Icon(Icons.my_location_rounded, color: TnColors.navy),
                      onPressed: () async {
                        setState(() {
                          _quotes = null;
                          _selected = null;
                        });
                        await _locate();
                        await _estimate();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _Panel(
              child: !panelOpen
                  ? _WhereTo(
                      pickup: _pickup,
                      onPickup: () => _search(pickup: true),
                      onDrop: _search,
                    )
                  : _Options(
                      pickup: _pickup,
                      drop: _drop!,
                      quotes: quotes,
                      loading: _loading,
                      selected: _selected,
                      scheduled: _scheduled,
                      booking: _booking,
                      onEdit: _search,
                      onSelect: (q) => setState(() => _selected = q),
                      onSchedule: _pickTime,
                      onNow: () => setState(() => _scheduled = null),
                      onBook: _book,
                    ),
            ),
          ),
          if (!kGoogleMaps)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 64,
              left: 16,
              right: 16,
              child: Text(
                l.rideMapNeedsKey,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: TnColors.muted),
              ),
            ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.62),
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    decoration: const BoxDecoration(
      color: TnColors.paper,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      boxShadow: [BoxShadow(color: Color(0x2E1C3C6B), blurRadius: 24, offset: Offset(0, -4))],
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: TnColors.line, borderRadius: BorderRadius.circular(2)),
          ),
          Flexible(child: child),
        ],
      ),
    ),
  );
}

class _WhereTo extends StatelessWidget {
  const _WhereTo({required this.pickup, required this.onPickup, required this.onDrop});

  final RidePoint? pickup;
  final VoidCallback onPickup;
  final VoidCallback onDrop;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.rideGreeting,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: onPickup,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 12, color: TnColors.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    pickup?.name ?? l.loading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.edit_rounded, size: 16, color: TnColors.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onDrop,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: TnColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TnColors.line),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: TnColors.accent),
                const SizedBox(width: 10),
                Text(
                  l.whereTo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: TnColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final c in ['bike', 'auto', 'sedan'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: TnColors.saffron.withValues(alpha: 0.12),
                        child: Icon(cabIcon(c), color: TnColors.accent),
                      ),
                      const SizedBox(height: 4),
                      Text(cabLabel(l, c), style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({
    required this.pickup,
    required this.drop,
    required this.quotes,
    required this.loading,
    required this.selected,
    required this.scheduled,
    required this.booking,
    required this.onEdit,
    required this.onSelect,
    required this.onSchedule,
    required this.onNow,
    required this.onBook,
  });

  final RidePoint? pickup;
  final RidePoint drop;
  final List<CabQuoteResponse>? quotes;
  final bool loading;
  final CabQuoteResponse? selected;
  final DateTime? scheduled;
  final bool booking;
  final VoidCallback onEdit;
  final ValueChanged<CabQuoteResponse> onSelect;
  final VoidCallback onSchedule;
  final VoidCallback onNow;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = quotes;
    final sel = selected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onEdit,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${pickup?.name ?? ''}  ·  ${drop.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.edit_rounded, size: 16, color: TnColors.muted),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChoiceChip(
              label: Text(l.rideNow),
              selected: scheduled == null,
              onSelected: (_) => onNow(),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: const Icon(Icons.schedule_rounded, size: 16),
              label: Text(scheduled == null ? l.rideSchedule : formatIstTime(scheduled!.toUtc())),
              selected: scheduled != null,
              onSelected: (_) => onSchedule(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (loading || q == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (q.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(l.noCabs, textAlign: TextAlign.center),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final x in q)
                  _QuoteTile(quote: x, selected: identical(x, sel), onTap: () => onSelect(x)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 18, color: TnColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l.ridePayOnline,
                style: const TextStyle(color: TnColors.muted, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: sel == null || booking ? null : onBook,
          child: booking
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(sel == null ? l.rideChoose : l.rideBook(cabLabel(l, sel.class_))),
        ),
      ],
    );
  }
}

class _QuoteTile extends StatelessWidget {
  const _QuoteTile({required this.quote, required this.selected, required this.onTap});

  final CabQuoteResponse quote;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dropBy = DateTime.now().toUtc().add(
      Duration(minutes: quote.pickupEtaMin.toInt(), seconds: quote.durationS.toInt()),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? TnColors.saffron.withValues(alpha: 0.08) : TnColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? TnColors.saffron : TnColors.line,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: TnColors.saffron.withValues(alpha: selected ? 0.18 : 0.10),
                child: Icon(cabIcon(quote.class_), size: 24, color: TnColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          cabLabel(l, quote.class_),
                          style: const TextStyle(fontWeight: FontWeight.w700, color: TnColors.ink),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.person_rounded, size: 14, color: TnColors.muted),
                        Text(
                          '${quote.seats}',
                          style: const TextStyle(fontSize: 12, color: TnColors.muted),
                        ),
                      ],
                    ),
                    Text(
                      '${l.rideMinAway(quote.pickupEtaMin.toInt())} · ${l.rideDropBy(formatIstTime(dropBy))}',
                      style: const TextStyle(fontSize: 12, color: TnColors.muted),
                    ),
                    Text(
                      '${quote.vendorName}${quote.nightSurchargeApplied ? ' · ${l.nightFare}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: TnColors.muted),
                    ),
                  ],
                ),
              ),
              Text(
                formatRupees(quote.displayFarePaise, locale: context.lang),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: TnColors.navy,
                  fontFeatures: liningFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bike, auto (incl. e-rickshaw) or car (hatchback, sedan, SUV, tempo traveller).
String cabGroup(String cls) => switch (cls) {
  'bike' => 'bike',
  'auto' || 'e_rickshaw' => 'auto',
  _ => 'car',
};

IconData cabIcon(String cls) => switch (cabGroup(cls)) {
  'bike' => Icons.two_wheeler_rounded,
  'auto' => Icons.electric_rickshaw_rounded,
  _ => Icons.local_taxi_rounded,
};

String cabLabel(AppLocalizations l, String cls) => switch (cls) {
  'bike' => l.cabBike,
  'auto' => l.cabAuto,
  'e_rickshaw' => l.cabERickshaw,
  'hatchback' => l.cabHatchback,
  'sedan' => l.cabSedan,
  'suv' => l.cabSuv,
  _ => l.cabTempo,
};

LatLng? latLngOf(Object? p) {
  if (p is! Map) return null;
  final lat = p['lat'];
  final lng = p['lng'];
  return lat is num && lng is num ? LatLng(lat.toDouble(), lng.toDouble()) : null;
}
