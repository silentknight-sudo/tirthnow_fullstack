import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_theme.dart';

/// True when the APK was built with a Google Maps key (CI secret MAPS_API_KEY).
/// Without one the map draws a simple route sketch instead of blank tiles.
const kGoogleMaps = bool.fromEnvironment('GOOGLE_MAPS');

/// Decodes a Google encoded polyline.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  while (index < encoded.length) {
    for (var k = 0; k < 2; k++) {
      var shift = 0;
      var result = 0;
      int b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && index < encoded.length);
      final delta = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      if (k == 0) {
        lat += delta;
      } else {
        lng += delta;
      }
    }
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

/// Map for the ride screens: pickup (green), drop (saffron), the route and an
/// optional live driver marker. [onCameraIdle] gives the centre for "set on map".
class RideMap extends StatefulWidget {
  const RideMap({
    super.key,
    this.pickup,
    this.drop,
    this.driver,
    this.route,
    this.bottomPadding = 0,
    this.onCameraIdle,
    this.centerPin = false,
  });

  final LatLng? pickup;
  final LatLng? drop;
  final LatLng? driver;
  final List<LatLng>? route;
  final double bottomPadding;
  final ValueChanged<LatLng>? onCameraIdle;

  /// Shows a fixed pin in the middle (choose a point by moving the map).
  final bool centerPin;

  @override
  State<RideMap> createState() => _RideMapState();
}

class _RideMapState extends State<RideMap> {
  final _ctrl = Completer<GoogleMapController>();
  LatLng? _center;

  static const _vrindavan = LatLng(27.5806, 77.7006);

  List<LatLng> get _points => [?widget.pickup, ?widget.drop, ?widget.driver];

  @override
  void didUpdateWidget(RideMap old) {
    super.didUpdateWidget(old);
    if (old.pickup != widget.pickup || old.drop != widget.drop || old.driver != widget.driver) {
      unawaited(_fit());
    }
  }

  Future<void> _fit() async {
    if (!kGoogleMaps || !_ctrl.isCompleted || widget.centerPin) return;
    final c = await _ctrl.future;
    final pts = _points;
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      await c.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 15));
      return;
    }
    final lats = pts.map((p) => p.latitude);
    final lngs = pts.map((p) => p.longitude);
    final bounds = LatLngBounds(
      southwest: LatLng(lats.reduce(math.min), lngs.reduce(math.min)),
      northeast: LatLng(lats.reduce(math.max), lngs.reduce(math.max)),
    );
    await c.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  @override
  Widget build(BuildContext context) {
    if (!kGoogleMaps) return _Sketch(widget: widget);
    final route = widget.route ?? [?widget.pickup, ?widget.drop];
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: widget.pickup ?? _vrindavan, zoom: 14),
          padding: EdgeInsets.only(bottom: widget.bottomPadding, top: 60),
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
          onMapCreated: (c) {
            if (!_ctrl.isCompleted) _ctrl.complete(c);
            unawaited(_fit());
          },
          onCameraMove: (p) => _center = p.target,
          onCameraIdle: () {
            final c = _center;
            if (c != null) widget.onCameraIdle?.call(c);
          },
          markers: {
            if (widget.pickup != null && !widget.centerPin)
              Marker(
                markerId: const MarkerId('pickup'),
                position: widget.pickup!,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
              ),
            if (widget.drop != null)
              Marker(
                markerId: const MarkerId('drop'),
                position: widget.drop!,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
              ),
            if (widget.driver != null)
              Marker(
                markerId: const MarkerId('driver'),
                position: widget.driver!,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
              ),
          },
          polylines: {
            if (route.length >= 2 && !widget.centerPin)
              Polyline(
                polylineId: const PolylineId('route'),
                points: route,
                width: 5,
                color: TnColors.navy,
              ),
          },
        ),
        if (widget.centerPin)
          Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36 + widget.bottomPadding),
              child: const Icon(Icons.location_on_rounded, size: 46, color: Color(0xFF16A34A)),
            ),
          ),
      ],
    );
  }
}

/// Route sketch used when the build has no Google Maps key.
class _Sketch extends StatelessWidget {
  const _Sketch({required this.widget});

  final RideMap widget;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEFF3F8), Color(0xFFE3EBF5)],
      ),
    ),
    child: CustomPaint(
      painter: _SketchPainter(widget.pickup, widget.drop, widget.driver, widget.bottomPadding),
      size: Size.infinite,
    ),
  );
}

class _SketchPainter extends CustomPainter {
  _SketchPainter(this.pickup, this.drop, this.driver, this.bottomPadding);

  final LatLng? pickup;
  final LatLng? drop;
  final LatLng? driver;
  final double bottomPadding;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFD5DEEA)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final pts = [?pickup, ?drop, ?driver];
    if (pts.isEmpty) return;
    final area = Rect.fromLTWH(48, 90, size.width - 96, size.height - bottomPadding - 150);
    final lats = pts.map((p) => p.latitude);
    final lngs = pts.map((p) => p.longitude);
    final minLat = lats.reduce(math.min);
    final maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min);
    final maxLng = lngs.reduce(math.max);
    Offset at(LatLng p) {
      final fx = maxLng == minLng ? 0.5 : (p.longitude - minLng) / (maxLng - minLng);
      final fy = maxLat == minLat ? 0.5 : (maxLat - p.latitude) / (maxLat - minLat);
      return Offset(area.left + fx * area.width, area.top + fy * area.height);
    }

    if (pickup != null && drop != null) {
      final a = at(pickup!);
      final b = at(drop!);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2 + 40, (a.dy + b.dy) / 2 - 40, b.dx, b.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = TnColors.navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
    void dot(LatLng? p, Color c) {
      if (p == null) return;
      final o = at(p);
      canvas
        ..drawCircle(o, 13, Paint()..color = Colors.white)
        ..drawCircle(o, 9, Paint()..color = c);
    }

    dot(pickup, const Color(0xFF16A34A));
    dot(drop, TnColors.accent);
    dot(driver, const Color(0xFF2563EB));
  }

  @override
  bool shouldRepaint(_SketchPainter old) =>
      old.pickup != pickup || old.drop != drop || old.driver != driver;
}
