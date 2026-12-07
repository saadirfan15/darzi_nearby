import 'package:darzi_nearby/darzi_nearby.dart';

/// A simple drawn map: you in the middle, distance rings, and each darzi
/// placed by their real direction and distance from the centre.
class NearbyMap extends StatelessWidget {
  const NearbyMap({
    super.key,
    required this.center,
    required this.darzis,
    required this.onTapDarzi,
    this.radiusMeters = 2500,
    this.pinSize = 40,
    this.showRings = true,
  });

  final Cordinates? center;
  final List<DarziInfoWithDistance> darzis;
  final ValueChanged<DarziInfo> onTapDarzi;
  final double radiusMeters;
  final double pinSize;
  final bool showRings;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final mid = Offset(w / 2, h / 2);
      final scale = (min(w, h) / 2 - pinSize * 0.7) / radiusMeters;

      Offset? place(Cordinates c) {
        final o = center;
        if (o == null || o.lat == 0) return null;
        final dx = (c.lon - o.lon) * cos(o.lat * pi / 180) * 111320;
        final dy = (c.lat - o.lat) * 110540;
        if (sqrt(dx * dx + dy * dy) > radiusMeters) return null;
        return Offset(mid.dx + dx * scale, mid.dy - dy * scale);
      }

      final pins = <Widget>[];
      for (final d in darzis) {
        final p = place(d.darziInfo.cordinates);
        if (p == null) continue;
        pins.add(Positioned(
          left: p.dx - pinSize / 2,
          top: p.dy - pinSize / 2,
          child: Tooltip(
            message: d.darziInfo.fullname.value,
            child: Semantics(
              button: true,
              label: d.darziInfo.fullname.value,
              child: GestureDetector(
                onTap: () => onTapDarzi(d.darziInfo),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(pinSize * 0.32),
                      boxShadow: const [
                        BoxShadow(color: Color(0x80064E3B), blurRadius: 14, offset: Offset(0, 6), spreadRadius: -4),
                      ],
                    ),
                    child: DarziAvatar(d.darziInfo.userImgUrl.value, size: pinSize, border: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ));
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(children: [
          Positioned.fill(
            child: CustomPaint(painter: _MapPainter(rings: showRings ? [1000, 2000] : [], scale: scale)),
          ),
          if (center != null && center!.lat != 0)
            Positioned(
              left: mid.dx - 9,
              top: mid.dy - 9,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: DN.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [BoxShadow(color: Color(0x2E2563EB), spreadRadius: 10)],
                ),
              ),
            ),
          ...pins,
        ]),
      );
    });
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.rings, required this.scale});
  final List<double> rings;
  final double scale;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = DN.pick(const Color(0xFFECF2E8), const Color(0xFF13201A)));
    final park = Paint()..color = DN.pick(const Color(0xFFD5E8D0), const Color(0xFF183024));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.05, s.height * 0.38, s.width * 0.2, s.height * 0.2),
            const Radius.circular(10)),
        park);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.74, s.height * 0.55, s.width * 0.2, s.height * 0.22),
            const Radius.circular(10)),
        park);
    final road = Paint()
      ..color = DN.pick(Colors.white, const Color(0xFF24332C))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(0, s.height * 0.68)
          ..quadraticBezierTo(s.width * 0.45, s.height * 0.55, s.width, s.height * 0.45),
        road..strokeWidth = 14);
    canvas.drawPath(
        Path()
          ..moveTo(s.width * 0.34, 0)
          ..quadraticBezierTo(s.width * 0.38, s.height * 0.5, s.width * 0.3, s.height),
        road..strokeWidth = 10);
    canvas.drawLine(Offset(s.width * 0.7, 0), Offset(s.width * 0.75, s.height), road..strokeWidth = 8);
    canvas.drawLine(Offset(0, s.height * 0.22), Offset(s.width, s.height * 0.32), road..strokeWidth = 6);
    canvas.drawPath(
        Path()
          ..moveTo(0, s.height * 0.9)
          ..quadraticBezierTo(s.width * 0.4, s.height * 0.8, s.width, s.height * 0.92),
        Paint()
          ..color = DN.pick(const Color(0xFFCFE3F2), const Color(0xFF15283A))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12);

    final mid = Offset(s.width / 2, s.height / 2);
    final ring = Paint()
      ..color = DN.pick(const Color(0x55047857), const Color(0x6634D399))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final r in rings) {
      final path = Path()..addOval(Rect.fromCircle(center: mid, radius: r * scale));
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 10) {
          canvas.drawPath(m.extractPath(d, d + 5), ring);
        }
      }
      final tp = TextPainter(
        text: TextSpan(
          text: '${(r / 1000).toStringAsFixed(0)} km',
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: DN.emText),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(mid.dx + 4, mid.dy - r * scale - 14));
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.scale != scale || old.rings != rings;
}
