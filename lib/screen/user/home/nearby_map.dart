import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';

/// Real street map (OpenStreetMap, no API key) with darzi pictures as pins,
/// 1 km / 2 km rings around the centre, and a blue dot for the user.
class NearbyMap extends StatefulWidget {
  const NearbyMap({
    super.key,
    required this.center,
    required this.darzis,
    required this.onTapDarzi,
    this.radiusMeters = 2500,
    this.pinSize = 40,
    this.showRings = true,
    this.interactive = true,
    this.showControls = false,
  });

  /// Centre of the map. Null shows the whole of Lahore.
  final Cordinates? center;
  final List<DarziInfoWithDistance> darzis;
  final ValueChanged<DarziInfo> onTapDarzi;

  /// How much ground around the centre fits on screen.
  final double radiusMeters;
  final double pinSize;
  final bool showRings;

  /// Drag and zoom. Off for small preview maps inside scrolling pages.
  final bool interactive;

  /// Zoom and re-centre buttons.
  final bool showControls;

  static const lahore = LatLng(31.5204, 74.3587);

  @override
  State<NearbyMap> createState() => _NearbyMapState();
}

class _NearbyMapState extends State<NearbyMap> {
  final _map = MapController();
  bool _ready = false;

  bool get _hasCenter => widget.center != null && widget.center!.lat != 0;
  LatLng get _centerLatLng => _hasCenter ? LatLng(widget.center!.lat, widget.center!.lon) : NearbyMap.lahore;
  double get _radius => _hasCenter ? widget.radiusMeters : 9000;

  CameraFit get _fit {
    final c = _centerLatLng;
    final dLat = _radius / 110540;
    final dLon = _radius / (111320 * cos(c.latitude * pi / 180));
    return CameraFit.bounds(
      bounds: LatLngBounds(LatLng(c.latitude - dLat, c.longitude - dLon), LatLng(c.latitude + dLat, c.longitude + dLon)),
      padding: const EdgeInsets.all(12),
    );
  }

  @override
  void didUpdateWidget(covariant NearbyMap old) {
    super.didUpdateWidget(old);
    final moved = old.center?.lat != widget.center?.lat || old.center?.lon != widget.center?.lon;
    if (moved && _ready) _map.fitCamera(_fit);
  }

  void _zoom(double by) {
    final cam = _map.camera;
    _map.move(cam.center, (cam.zoom + by).clamp(4, 18));
  }

  @override
  Widget build(BuildContext context) {
    final me = Location.position;
    final pins = <Marker>[
      for (final d in widget.darzis)
        if (d.darziInfo.cordinates.lat != 0)
          Marker(
            point: LatLng(d.darziInfo.cordinates.lat, d.darziInfo.cordinates.lon),
            width: widget.pinSize,
            height: widget.pinSize + 8,
            alignment: Alignment.topCenter,
            child: _Pin(d: d, size: widget.pinSize, onTap: () => widget.onTapDarzi(d.darziInfo)),
          ),
    ];

    final ringColor = DN.em;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCameraFit: _fit,
            minZoom: 4,
            maxZoom: 18,
            backgroundColor: DN.pick(const Color(0xFFECF2E8), const Color(0xFF13201A)),
            onMapReady: () => _ready = true,
            interactionOptions: InteractionOptions(
              flags: widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.darzi_nearby',
              tileBuilder: DN.dark ? darkModeTileBuilder : null,
            ),
            if (widget.showRings && _hasCenter)
              CircleLayer(circles: [
                for (final r in const [2000.0, 1000.0])
                  CircleMarker(
                    point: _centerLatLng,
                    radius: r,
                    useRadiusInMeter: true,
                    color: ringColor.withValues(alpha: r == 1000 ? 0.07 : 0.04),
                    borderColor: ringColor.withValues(alpha: 0.55),
                    borderStrokeWidth: 1.6,
                  ),
              ]),
            if (me != null)
              MarkerLayer(markers: [
                Marker(
                  point: LatLng(me.latitude, me.longitude),
                  width: 22,
                  height: 22,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Color(0x402563EB), spreadRadius: 9)],
                    ),
                  ),
                ),
              ]),
            MarkerLayer(markers: pins),
            // OpenStreetMap asks for this credit on every map.
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: GestureDetector(
                  onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: DN.surface.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(7)),
                    child: Text('© OpenStreetMap', style: DNText.sans(size: 10.5, weight: FontWeight.w600, color: DN.muted)),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (widget.showControls)
          Positioned(
            right: 12,
            top: 12,
            child: Column(children: [
              _MapButton(icon: Icons.add, tooltip: 'Zoom in', onTap: () => _zoom(1)),
              const SizedBox(height: 8),
              _MapButton(icon: Icons.remove, tooltip: 'Zoom out', onTap: () => _zoom(-1)),
              const SizedBox(height: 8),
              _MapButton(icon: Icons.center_focus_strong_outlined, tooltip: 'Back to centre', onTap: () => _map.fitCamera(_fit)),
            ]),
          ),
      ]),
    );
  }
}

/// Darzi picture with a small pointer underneath.
class _Pin extends StatelessWidget {
  const _Pin({required this.d, required this.size, required this.onTap});
  final DarziInfoWithDistance d;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: d.darziInfo.fullname.value,
      child: Semantics(
        button: true,
        label: d.darziInfo.fullname.value,
        child: GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.32),
                  boxShadow: const [
                    BoxShadow(color: Color(0x80064E3B), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -4),
                  ],
                ),
                child: DarziAvatar(d.darziInfo.userImgUrl.value, size: size, border: Colors.white),
              ),
              CustomPaint(size: const Size(14, 8), painter: _PointerPainter()),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width / 2, s.height)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: DN.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: DN.line)),
        elevation: 2,
        shadowColor: Colors.black26,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 21, color: DN.ink)),
        ),
      ),
    );
  }
}
