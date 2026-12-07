import 'dart:ui' as ui;

import 'package:darzi_nearby/commons/commons.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the admin and darzi (shop owner) screens:
/// dark glassmorphism, brand blue, and a warm gold accent from the logo.
class GlassColors {
  static const bg = Color(0xFF070B16);
  static const glass = Color(0x94111827);
  static const glassStrong = Color(0xB30F172A);
  static const field = Color(0xB30F172A);
  static const stroke = Color(0x24A3B1C6);
  static const strokeStrong = Color(0x3DA3B1C6);
  static const text = Color(0xFFF8FAFC);
  static const muted = Color(0xFFA3B1C6);
  static const faint = Color(0xFF7B8AA3);
  static const blue = Color(0xFF3B82F6);
  static const blueText = Color(0xFF93C5FD);
  static const gold = Color(0xFFFBBF24);
  static const green = Color(0xFF34D399);
  static const rose = Color(0xFFFB7185);

  static Color soft(Color c) => c.withValues(alpha: 0.15);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF0EA5E9)],
  );
  static const goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
  );
}

class GlassText {
  static TextStyle style({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color color = GlassColors.text,
    double? height,
    double? spacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: spacing,
      );

  static TextStyle get display =>
      style(size: 44, weight: FontWeight.w800, height: 1.08, spacing: -0.8);
  static TextStyle get h1 =>
      style(size: 28, weight: FontWeight.w800, spacing: -0.3);
  static TextStyle get h2 => style(size: 18, weight: FontWeight.w800);
  static TextStyle get body => style(size: 15, color: GlassColors.muted);
  static TextStyle get small => style(size: 13, color: GlassColors.muted);
  static TextStyle get label =>
      style(size: 13, weight: FontWeight.w600, color: GlassColors.muted);
  static TextStyle get overline => style(
      size: 11.5,
      weight: FontWeight.w700,
      color: GlassColors.faint,
      spacing: 1.2);
}

/// Full-screen dark background with soft blue, indigo and gold glows.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  Widget _glow(Alignment a, Color c, double size) => Align(
        alignment: a,
        child: IgnorePointer(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GlassColors.bg,
      child: Stack(
        children: [
          _glow(const Alignment(-1.1, -1.3), const Color(0x552563EB), 900),
          _glow(const Alignment(1.2, -1.1), const Color(0x386366F1), 700),
          _glow(const Alignment(1.1, 1.4), const Color(0x33D97706), 800),
          _glow(const Alignment(-0.5, 1.5), const Color(0x290EA5E9), 650),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Frosted glass panel.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.radius = 20,
    this.borderColor,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? GlassColors.glass,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor ?? GlassColors.stroke),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Labelled text field with a leading icon, styled for glass screens.
class GlassField extends StatelessWidget {
  const GlassField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.hint,
    this.obscure = false,
    this.suffix,
    this.validator,
    this.keyboardType,
    this.helper,
    this.onSubmitted,
    this.autofillHints,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final String? hint;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final String? helper;
  final void Function(String)? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: w),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: GlassText.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          keyboardType: keyboardType,
          onFieldSubmitted: onSubmitted,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          style: GlassText.style(size: 15),
          cursorColor: GlassColors.blue,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GlassText.style(size: 15, color: GlassColors.faint),
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 20, color: GlassColors.muted),
            suffixIcon: suffix,
            filled: true,
            fillColor: GlassColors.field,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            helperText: helper,
            helperStyle: GlassText.style(size: 12.5, color: GlassColors.faint),
            errorStyle: GlassText.style(size: 12.5, color: GlassColors.rose),
            border: border(GlassColors.strokeStrong),
            enabledBorder: border(GlassColors.strokeStrong),
            focusedBorder: border(GlassColors.blue, 1.5),
            errorBorder: border(GlassColors.rose),
            focusedErrorBorder: border(GlassColors.rose, 1.5),
          ),
        ),
      ],
    );
  }
}

/// Primary call-to-action with the brand gradient and a loading state.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.height = 50,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 10),
          ],
          Text(label,
              style: GlassText.style(
                  size: 15, weight: FontWeight.w700, color: Colors.white)),
          if (trailingIcon != null) ...[
            const SizedBox(width: 10),
            Icon(trailingIcon, size: 20, color: Colors.white),
          ],
        ],
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled || loading ? 1 : 0.5,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: GlassColors.brandGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x592563EB),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary / tonal button used for row actions.
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.tone = GlassColors.text,
    this.background,
    this.tooltip,
    this.height = 42,
    this.loading = false,
  });

  final VoidCallback? onPressed;
  final String? label;
  final IconData? icon;
  final Color tone;
  final Color? background;
  final String? tooltip;
  final double height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final bg = background ?? const Color(0xB31E293B);
    final child = Container(
      height: height,
      constraints: BoxConstraints(minWidth: height),
      padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tone.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: loading ? null : onPressed,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: tone),
                )
              else if (icon != null)
                Icon(icon, size: 18, color: tone),
              if (label != null) ...[
                if (icon != null || loading) const SizedBox(width: 8),
                Text(label!,
                    style: GlassText.style(
                        size: 13.5, weight: FontWeight.w600, color: tone)),
              ],
            ],
          ),
        ),
      ),
    );
    final semantic = Semantics(
      button: true,
      label: label ?? tooltip,
      child: child,
    );
    return tooltip == null ? semantic : Tooltip(message: tooltip!, child: semantic);
  }
}

/// Small rounded label showing a darzi's review status.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (text, color, icon) = switch (status) {
      'approved' => ('Live', GlassColors.green, Icons.check_circle_outline),
      'rejected' => ('Rejected', GlassColors.rose, Icons.block),
      _ => ('Pending review', GlassColors.gold, Icons.schedule),
    };
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: GlassColors.soft(color),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(text,
              style: GlassText.style(
                  size: 12.5, weight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

/// Square, rounded darzi picture. Works with built-in avatars and URLs.
class DarziAvatar extends StatelessWidget {
  const DarziAvatar(this.url, {super.key, this.size = 44});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.storefront_outlined, color: GlassColors.muted);
    Widget img;
    if (url.isEmpty) {
      img = fallback;
    } else if (url.startsWith('assets/')) {
      img = Image.asset(url, fit: BoxFit.cover);
    } else {
      img = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => fallback,
      );
    }
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E7FF),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: img,
    );
  }
}

/// Coloured square holding an icon, used on stat cards and steps.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, required this.color, this.size = 44});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: GlassColors.soft(color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// The app logo on a warm badge.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF7EF),
        borderRadius: BorderRadius.circular(size * 0.29),
        border: Border.all(color: const Color(0x66FBBF24)),
        boxShadow: const [
          BoxShadow(color: Color(0x55D97706), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Image.asset('assets/logo/logo.png', fit: BoxFit.contain),
    );
  }
}

/// Gold pill used above hero headings.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: GlassColors.soft(GlassColors.gold),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0x4DFBBF24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: GlassColors.gold),
          const SizedBox(width: 8),
          Text(text,
              style: GlassText.style(
                  size: 13,
                  weight: FontWeight.w700,
                  color: GlassColors.gold,
                  spacing: 0.6)),
        ],
      ),
    );
  }
}

/// Blue-to-gold gradient text for hero highlights.
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (b) => const LinearGradient(
        colors: [Color(0xFF93C5FD), Color(0xFF60A5FA), Color(0xFFFBBF24)],
        stops: [0, 0.45, 1],
      ).createShader(b),
      child: Text(text, style: style),
    );
  }
}

/// Shows a short message at the bottom of the screen.
void showGlassMessage(String message, {bool isError = true}) {
  Get.closeAllSnackbars();
  Get.showSnackbar(GetSnackBar(
    messageText: Text(message, style: GlassText.style(size: 14)),
    icon: Icon(
      isError ? Icons.error_outline : Icons.check_circle_outline,
      color: isError ? GlassColors.rose : GlassColors.green,
    ),
    backgroundColor: const Color(0xF20F172A),
    borderColor: GlassColors.strokeStrong,
    borderRadius: 12,
    margin: const EdgeInsets.all(16),
    maxWidth: 520,
    duration: const Duration(seconds: 3),
  ));
}
