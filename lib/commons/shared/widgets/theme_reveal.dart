import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:darzi_nearby/commons/commons.dart';
import 'package:flutter/rendering.dart';
import 'package:get_storage/get_storage.dart';

/// Light / dark switch. The choice is kept between visits.
class ThemeCtl {
  static const _key = 'dark_mode';
  static final isDark = false.obs;
  static _ThemeRevealState? _host;

  /// Read the saved choice before the first frame.
  static Future<void> load() async {
    await GetStorage.init();
    DN.dark = GetStorage().read(_key) ?? false;
    isDark.value = DN.dark;
  }

  /// Flip the theme with a liquid spread starting at [origin] (screen point).
  static Future<void> toggle(Offset origin) async {
    final host = _host;
    if (host == null || !host.mounted) {
      _apply(!DN.dark);
    } else {
      await host.reveal(origin);
    }
  }

  static void _apply(bool dark) {
    DN.dark = dark;
    isDark.value = dark;
    GetStorage().write(_key, dark);
    Get.changeTheme(dnTheme());
    // Screens read colours at build time; rebuild every widget, keeping state.
    Get.forceAppUpdate();
  }
}

/// Wraps the whole app. On a theme change it keeps a picture of the old
/// screen on top and dissolves it with a growing, wobbling blob, so the new
/// theme looks like liquid spreading out from the button.
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({super.key, required this.child});
  final Widget child;

  @override
  State<ThemeReveal> createState() => _ThemeRevealState();
}

class _ThemeRevealState extends State<ThemeReveal> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
    ..addListener(() => setState(() {}))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _clear();
    });
  ui.Image? _old;
  Offset _origin = Offset.zero;

  @override
  void initState() {
    super.initState();
    ThemeCtl._host = this;
  }

  @override
  void dispose() {
    if (ThemeCtl._host == this) ThemeCtl._host = null;
    _ac.dispose();
    _old?.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _old?.dispose();
      _old = null;
    });
  }

  Future<void> reveal(Offset origin) async {
    if (_ac.isAnimating) return;
    ui.Image? shot;
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        final ro = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
        shot = await ro?.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
      } catch (_) {
        shot = null; // Picture not available: switch without the effect.
      }
    }
    ThemeCtl._apply(!DN.dark);
    if (shot == null || !mounted) return;
    setState(() {
      _old?.dispose();
      _old = shot;
      _origin = origin;
    });
    _ac.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return Stack(children: [
      RepaintBoundary(key: _boundary, child: widget.child),
      if (old != null)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LiquidPainter(
                image: old,
                origin: _origin,
                t: Curves.easeInOutCubic.transform(_ac.value),
                raw: _ac.value,
                rim: DN.em,
              ),
            ),
          ),
        ),
    ]);
  }
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter({required this.image, required this.origin, required this.t, required this.raw, required this.rim});
  final ui.Image image;
  final Offset origin;
  final double t; // eased progress
  final double raw; // linear progress, drives the wobble
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    // Far enough to cover the furthest corner even at the wobble's low point.
    final far = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((c) => (c - origin).distance).reduce(math.max);
    final r = far * 1.2 * t;
    final amp = (10 + r * 0.07) * (1 - raw * 0.9);
    final blob = _blob(r, amp);

    final screen = Path()..addRect(Offset.zero & size);
    final outside = Path.combine(PathOperation.difference, screen, blob);

    canvas.save();
    canvas.clipPath(outside);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();

    // Soft glossy edge so the front reads as liquid, fading as it settles.
    final fade = (1 - raw).clamp(0.0, 1.0);
    if (r > 1 && fade > 0) {
      canvas.drawPath(
        blob,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..color = rim.withValues(alpha: 0.18 * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawPath(
        blob,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = rim.withValues(alpha: 0.45 * fade),
      );
    }
  }

  Path _blob(double r, double amp) {
    const n = 96;
    final pts = <Offset>[];
    final phase = raw * 2 * math.pi;
    for (var i = 0; i < n; i++) {
      final a = i / n * 2 * math.pi;
      final w = math.sin(5 * a + phase * 1.6) * 0.55 +
          math.sin(3 * a - phase * 1.1 + 1.3) * 0.35 +
          math.sin(9 * a + phase * 2.4 + 0.7) * 0.15;
      final rr = math.max(0.0, r + amp * w);
      pts.add(origin + Offset(math.cos(a), math.sin(a)) * rr);
    }
    // Smooth curve through the midpoints for a fluid outline.
    final path = Path();
    Offset mid(int i) => (pts[i % n] + pts[(i + 1) % n]) / 2;
    final start = mid(0);
    path.moveTo(start.dx, start.dy);
    for (var i = 1; i <= n; i++) {
      final p = pts[i % n];
      final m = mid(i);
      path.quadraticBezierTo(p.dx, p.dy, m.dx, m.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter old) => old.t != t || old.image != image;
}

/// Sun / moon button for the top-right corner of every screen.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.onDark = false, this.size = 44});

  /// True when it sits on the emerald header.
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final dark = ThemeCtl.isDark.value;
      final label = dark ? 'Switch to light mode' : 'Switch to dark mode';
      return Tooltip(
        message: label,
        child: Semantics(
          button: true,
          label: label,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: onDark ? Colors.white.withValues(alpha: 0.14) : DN.surface,
              borderRadius: BorderRadius.circular(size * 0.32),
              border: Border.all(color: onDark ? Colors.white.withValues(alpha: 0.22) : DN.line),
            ),
            child: Material(
              color: Colors.transparent,
              child: Builder(builder: (ctx) {
                return InkWell(
                  borderRadius: BorderRadius.circular(size * 0.32),
                  onTap: () {
                    final box = ctx.findRenderObject() as RenderBox?;
                    final at = box == null
                        ? Offset(MediaQuery.sizeOf(context).width - 30, 30)
                        : box.localToGlobal(box.size.center(Offset.zero));
                    ThemeCtl.toggle(at);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    transitionBuilder: (child, a) => RotationTransition(
                      turns: Tween(begin: 0.6, end: 1.0).animate(a),
                      child: ScaleTransition(scale: a, child: child),
                    ),
                    child: Icon(
                      dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      key: ValueKey(dark),
                      size: 21,
                      color: onDark ? Colors.white : (dark ? DN.safBright : DN.ink),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
    });
  }
}
