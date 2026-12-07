import 'package:darzi_nearby/darzi_nearby.dart';

/// Reusable hover + tap effect widget.
/// Wrap any widget with this to get:
/// - Mouse hover scale/color effect (web/desktop)
/// - Tap ripple effect (mobile)
class HoverTap extends StatefulWidget {
  const HoverTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = 12,
    this.hoverScale = 1.03,
    this.tapScale = 0.97,
    this.hoverColor,
    this.duration = const Duration(milliseconds: 150),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;
  final double hoverScale;
  final double tapScale;
  final Color? hoverColor;
  final Duration duration;

  @override
  State<HoverTap> createState() => _HoverTapState();
}

class _HoverTapState extends State<HoverTap> {
  bool _isHovered = false;
  bool _isTapped = false;

  double get _scale {
    if (_isTapped) return widget.tapScale;
    if (_isHovered) return widget.hoverScale;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _isTapped = false;
      }),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: (_) => setState(() => _isTapped = true),
        onTapUp: (_) => setState(() => _isTapped = false),
        onTapCancel: () => setState(() => _isTapped = false),
        child: AnimatedScale(
          scale: _scale,
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: widget.duration,
            decoration: BoxDecoration(
              color: _isHovered
                  ? (widget.hoverColor ??
                      ColorConfig.primary.withValues(alpha: 0.07))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
