import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

import '../../../../core/api/api_models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common.dart';
import '../../../catalog/data/catalog_repository.dart';
import '../../data/bookings_repository.dart';
import 'ride_map.dart';

/// A chosen pickup or drop point.
class RidePoint {
  const RidePoint(this.name, this.address, this.lat, this.lng);

  final String name;
  final String address;
  final double lat;
  final double lng;

  LatLng get latLng => LatLng(lat, lng);
}

/// Stations, bus stands and ghats pilgrims ride to most (shown before typing).
const _popular = <(String, String, double, double, IconData)>[
  ('Mathura Junction', 'Railway station, Mathura', 27.4806, 77.6736, Icons.train_rounded),
  ('Vrindavan railway station', 'Vrindavan', 27.5714, 77.6735, Icons.train_rounded),
  ('Mathura new bus stand', 'Mathura', 27.4833, 77.6800, Icons.directions_bus_rounded),
  ('Vrindavan bus stand', 'Vrindavan', 27.5795, 77.6884, Icons.directions_bus_rounded),
  ('Vishram Ghat', 'Mathura', 27.5110, 77.6853, Icons.water_rounded),
  ('Keshi Ghat', 'Vrindavan', 27.5843, 77.7012, Icons.water_rounded),
  ('Agra airport (Kheria)', 'Agra', 27.1558, 77.9609, Icons.flight_rounded),
];

/// Uber-style search: pickup and drop fields, live Google Places results,
/// "set on map", temples and popular places. Pops with (pickup, drop).
class PlaceSearchScreen extends ConsumerStatefulWidget {
  const PlaceSearchScreen({super.key, this.pickup, this.drop, this.editPickup = false});

  final RidePoint? pickup;
  final RidePoint? drop;
  final bool editPickup;

  @override
  ConsumerState<PlaceSearchScreen> createState() => _PlaceSearchScreenState();
}

class _PlaceSearchScreenState extends ConsumerState<PlaceSearchScreen> {
  late final _pickupCtrl = TextEditingController(text: widget.pickup?.name ?? '');
  late final _dropCtrl = TextEditingController(text: widget.drop?.name ?? '');
  final _pickupFocus = FocusNode();
  final _dropFocus = FocusNode();
  late RidePoint? _pickup = widget.pickup;
  late RidePoint? _drop = widget.drop;
  late bool _editingPickup = widget.editPickup;
  List<PlaceSuggestionResponse> _results = const [];
  Timer? _debounce;
  bool _searching = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _pickupFocus.addListener(() {
      if (_pickupFocus.hasFocus) setState(() => _editingPickup = true);
    });
    _dropFocus.addListener(() {
      if (_dropFocus.hasFocus) setState(() => _editingPickup = false);
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => (_editingPickup ? _pickupFocus : _dropFocus).requestFocus(),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pickupCtrl.dispose();
    _dropCtrl.dispose();
    _pickupFocus.dispose();
    _dropFocus.dispose();
    super.dispose();
  }

  void _onType(String q) {
    _debounce?.cancel();
    if (q.trim().length < 2) {
      setState(() => _results = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 280), () async {
      final seq = ++_seq;
      setState(() => _searching = true);
      try {
        final near = _pickup ?? widget.pickup;
        final r = await ref
            .read(bookingsRepositoryProvider)
            .searchPlaces(q.trim(), lat: near?.lat, lng: near?.lng);
        if (mounted && seq == _seq) setState(() => _results = r);
      } on Object {
        if (mounted && seq == _seq) setState(() => _results = const []);
      } finally {
        if (mounted && seq == _seq) setState(() => _searching = false);
      }
    });
  }

  void _set(RidePoint p) {
    setState(() {
      _results = const [];
      if (_editingPickup) {
        _pickup = p;
        _pickupCtrl.text = p.name;
        _dropFocus.requestFocus();
      } else {
        _drop = p;
        _dropCtrl.text = p.name;
      }
    });
    final a = _pickup;
    final b = _drop;
    if (a != null && b != null) Navigator.pop(context, (a, b));
  }

  Future<void> _pickSuggestion(PlaceSuggestionResponse s) async {
    try {
      final d = await ref.read(bookingsRepositoryProvider).place(s.placeId);
      _set(RidePoint(s.title, d.address, d.lat.toDouble(), d.lng.toDouble()));
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    }
  }

  Future<void> _onMap() async {
    final start = (_editingPickup ? _pickup : _drop) ?? _pickup;
    final p = await Navigator.push<RidePoint>(
      context,
      MaterialPageRoute(builder: (_) => SetOnMapScreen(start: start?.latLng)),
    );
    if (p != null) _set(p);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final temples = ref.watch(templesProvider).value ?? const [];
    final typing = (_editingPickup ? _pickupCtrl : _dropCtrl).text.trim().length >= 2;
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(_editingPickup ? l.ridePickupHint : l.whereTo)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                const Column(
                  children: [
                    Icon(Icons.circle, size: 12, color: TnColors.success),
                    SizedBox(height: 4),
                    SizedBox(height: 30, child: VerticalDivider(width: 2, thickness: 2)),
                    SizedBox(height: 4),
                    Icon(Icons.square_rounded, size: 12, color: TnColors.saffron),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _Field(
                        controller: _pickupCtrl,
                        focus: _pickupFocus,
                        hint: l.ridePickupHint,
                        onChanged: _onType,
                      ),
                      const SizedBox(height: 8),
                      _Field(
                        controller: _dropCtrl,
                        focus: _dropFocus,
                        hint: l.rideDropHint,
                        onChanged: _onType,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_searching) const LinearProgressIndicator(minHeight: 2),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                if (typing)
                  for (final s in _results)
                    ListTile(
                      leading: const _Bubble(Icons.place_rounded),
                      title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(s.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => _pickSuggestion(s),
                    ),
                if (typing && _results.isEmpty && !_searching)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.rideNoResults, textAlign: TextAlign.center),
                  ),
                ListTile(
                  leading: const _Bubble(Icons.pin_drop_rounded),
                  title: Text(l.rideSetOnMap),
                  onTap: _onMap,
                ),
                if (!typing) ...[
                  _Header(l.ridePopular.toUpperCase()),
                  for (final p in _popular)
                    ListTile(
                      leading: _Bubble(p.$5),
                      title: Text(p.$1),
                      subtitle: Text(p.$2),
                      onTap: () => _set(RidePoint(p.$1, p.$2, p.$3, p.$4)),
                    ),
                  if (temples.isNotEmpty) _Header(l.temples.toUpperCase()),
                  for (final t in temples.take(25))
                    ListTile(
                      leading: const _Bubble(Icons.temple_hindu_rounded),
                      title: Text(t.name),
                      onTap: () =>
                          _set(RidePoint(t.name, t.name, t.lat.toDouble(), t.lng.toDouble())),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.focus,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focus,
    onChanged: onChanged,
    onTap: () =>
        controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length),
    decoration: InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: TnColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: TnColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: TnColors.line),
      ),
      suffixIcon: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => controller.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 18,
    backgroundColor: TnColors.saffron.withValues(alpha: 0.10),
    child: Icon(icon, size: 20, color: TnColors.accent),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: TnColors.accent,
        fontSize: 12,
        letterSpacing: 0.8,
      ),
    ),
  );
}

/// Move the map under a fixed pin; the address under it is looked up.
class SetOnMapScreen extends ConsumerStatefulWidget {
  const SetOnMapScreen({super.key, this.start});

  final LatLng? start;

  @override
  ConsumerState<SetOnMapScreen> createState() => _SetOnMapScreenState();
}

class _SetOnMapScreenState extends ConsumerState<SetOnMapScreen> {
  late LatLng _at = widget.start ?? const LatLng(27.5806, 77.7006);
  String _address = '';
  bool _looking = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_lookup(_at));
  }

  Future<void> _lookup(LatLng p) async {
    final seq = ++_seq;
    setState(() {
      _at = p;
      _looking = true;
    });
    final a = await ref.read(bookingsRepositoryProvider).reverseGeocode(p.latitude, p.longitude);
    if (mounted && seq == _seq) {
      setState(() {
        _address = a;
        _looking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = _address.isEmpty ? l.rideDroppedPin : _address.split(',').first;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: RideMap(
              pickup: widget.start,
              centerPin: true,
              bottomPadding: 170,
              onCameraIdle: (p) => unawaited(_lookup(p)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircleAvatar(
                backgroundColor: TnColors.paper,
                child: BackButton(onPressed: () => Navigator.pop(context)),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _Card(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.rideSetOnMap, style: const TextStyle(color: TnColors.muted)),
                  const SizedBox(height: 6),
                  Text(
                    _looking ? l.loading : name,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    maxLines: 2,
                  ),
                  if (!kGoogleMaps)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l.rideMapNeedsKey, style: const TextStyle(fontSize: 12)),
                    ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _looking
                        ? null
                        : () => Navigator.pop(
                            context,
                            RidePoint(name, _address, _at.latitude, _at.longitude),
                          ),
                    child: Text(l.rideConfirmLocation),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White rounded bottom card used across the ride screens.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
    decoration: const BoxDecoration(
      color: TnColors.paper,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      boxShadow: [BoxShadow(color: Color(0x2E1C3C6B), blurRadius: 24, offset: Offset(0, -4))],
    ),
    child: SafeArea(top: false, child: child),
  );
}
