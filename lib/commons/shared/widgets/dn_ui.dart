import 'package:darzi_nearby/commons/commons.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens: ivory + deep emerald by day, forest-night by dark.
/// Colours are getters so the whole app can flip theme at runtime.
class DN {
  /// True while the dark theme is showing. Change it through [ThemeCtl].
  static bool dark = false;

  /// Light value or dark value, for the few one-off tints in screens.
  static Color pick(Color light, Color darkColor) => dark ? darkColor : light;

  static Color get bg => pick(const Color(0xFFFBF8F2), const Color(0xFF0B1310));
  static Color get sand => pick(const Color(0xFFF3EEE4), const Color(0xFF1A2520));
  static Color get sandSoft => pick(const Color(0xFFF7F3EB), const Color(0xFF16201C));
  static Color get surface => pick(Colors.white, const Color(0xFF131D19));
  static Color get ink => pick(const Color(0xFF0F2A22), const Color(0xFFEAF2ED));
  static Color get muted => pick(const Color(0xFF55665F), const Color(0xFFA2B3AA));
  static Color get faint => pick(const Color(0xFF7E8C85), const Color(0xFF7A8B83));
  static Color get line => pick(const Color(0xFFECE5D8), const Color(0xFF24322C));
  static Color get em => pick(const Color(0xFF047857), const Color(0xFF34D399));
  /// Filled emerald (buttons, selected chips). White text sits on it.
  static Color get emDeep => pick(const Color(0xFF064E3B), const Color(0xFF0A7A5A));
  /// Emerald for selected text and icons on a plain surface.
  static Color get accent => pick(const Color(0xFF064E3B), const Color(0xFF6EE7B7));
  static Color get emSoft => pick(const Color(0xFFE3F4EC), const Color(0xFF103227));
  static Color get emText => pick(const Color(0xFF065F46), const Color(0xFF6EE7B7));
  static Color get saf => pick(const Color(0xFFD97706), const Color(0xFFF59E0B));
  static Color get safBright => pick(const Color(0xFFF59E0B), const Color(0xFFFBBF24));
  static Color get safSoft => pick(const Color(0xFFFEF3DC), const Color(0xFF33250E));
  static Color get safText => pick(const Color(0xFF92400E), const Color(0xFFFCD34D));
  static Color get rose => pick(const Color(0xFFE11D48), const Color(0xFFFB7185));
  static Color get roseSoft => pick(const Color(0xFFFFE8EC), const Color(0xFF3A1621));
  static Color get wa => pick(const Color(0xFF16A34A), const Color(0xFF16A34A));
  static Color get blue => pick(const Color(0xFF2563EB), const Color(0xFF60A5FA));
  static Color get blueSoft => pick(const Color(0xFFEAF1FE), const Color(0xFF15243D));

  static RadialGradient get heroGradient => RadialGradient(
        center: const Alignment(0.7, -1),
        radius: 1.4,
        colors: dark
            ? const [Color(0xFF0A5E46), Color(0xFF063A2D), Color(0xFF03211A)]
            : const [Color(0xFF0B7A5C), Color(0xFF064E3B), Color(0xFF04382B)],
        stops: const [0, 0.55, 1],
      );

  static List<BoxShadow> get shadow => dark
      ? const [
          BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -12),
        ]
      : const [
          BoxShadow(color: Color(0x0A0F2A22), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x140F2A22), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -12),
        ];

  static BoxDecoration card({double radius = 20, Color? color}) =>
      BoxDecoration(
        color: color ?? surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: line),
        boxShadow: shadow,
      );

  /// Width at which screens switch from the phone layout to the wide layout.
  static bool wide(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;
}

class DNText {
  static TextStyle serif({double size = 28, Color? color, double? height}) =>
      GoogleFonts.fraunces(
          fontSize: size, fontWeight: FontWeight.w700, color: color ?? DN.ink, height: height ?? 1.15, letterSpacing: -0.2);

  static TextStyle sans({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double? spacing,
  }) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color ?? DN.ink, height: height, letterSpacing: spacing);

  static TextStyle get title => sans(size: 17, weight: FontWeight.w700);
  static TextStyle get body => sans(size: 15, color: DN.muted, height: 1.45);
  static TextStyle get small => sans(size: 13, color: DN.muted);
  static TextStyle get label => sans(size: 13, weight: FontWeight.w600, color: DN.muted);
  static TextStyle get overline =>
      sans(size: 12, weight: FontWeight.w800, color: DN.saf, spacing: 1.4);
}

ThemeData dnTheme() {
  final base = ThemeData(useMaterial3: true, brightness: DN.dark ? Brightness.dark : Brightness.light);
  final scheme = DN.dark
      ? ColorScheme.dark(
          primary: DN.emDeep, secondary: DN.saf, surface: DN.surface, error: DN.rose, onPrimary: Colors.white, onSurface: DN.ink)
      : ColorScheme.light(
          primary: DN.emDeep, secondary: DN.saf, surface: DN.surface, error: DN.rose, onPrimary: Colors.white, onSurface: DN.ink);
  return base.copyWith(
    scaffoldBackgroundColor: DN.bg,
    canvasColor: DN.bg,
    colorScheme: scheme,
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: DN.ink, displayColor: DN.ink),
    dividerTheme: DividerThemeData(color: DN.line, thickness: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: DN.em),
    textSelectionTheme: TextSelectionThemeData(cursorColor: DN.em),
    dialogTheme: DialogThemeData(backgroundColor: DN.surface),
    popupMenuTheme: PopupMenuThemeData(color: DN.surface),
  );
}

/// A white rounded card.
class DNCard extends StatelessWidget {
  const DNCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 20, this.onTap, this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: DN.card(radius: radius, color: color),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
    return box;
  }
}

/// Labelled text field.
class DNField extends StatelessWidget {
  const DNField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.hint,
    this.obscure = false,
    this.suffix,
    this.validator,
    this.keyboardType,
    this.onSubmitted,
    this.autofillHints,
    this.textInputAction,
    this.helper,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final String? hint;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final void Function(String)? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: c, width: w),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: DNText.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          keyboardType: keyboardType,
          onFieldSubmitted: onSubmitted,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          style: DNText.sans(size: 15.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: DNText.sans(size: 15.5, color: DN.faint),
            prefixIcon: icon == null ? null : Icon(icon, size: 20, color: DN.faint),
            suffixIcon: suffix,
            filled: true,
            fillColor: DN.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
            helperText: helper,
            helperStyle: DNText.sans(size: 12.5, color: DN.faint),
            errorStyle: DNText.sans(size: 12.5, color: DN.rose),
            border: border(DN.line),
            enabledBorder: border(DN.line),
            focusedBorder: border(DN.em, 2),
            errorBorder: border(DN.rose),
            focusedErrorBorder: border(DN.rose, 2),
          ),
        ),
      ],
    );
  }
}

enum DNButtonKind { primary, whatsapp, ghost, soft, danger }

class DNButton extends StatelessWidget {
  const DNButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.kind = DNButtonKind.primary,
    this.height = 52,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final DNButtonKind kind;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (kind) {
      DNButtonKind.primary => (DN.emDeep, Colors.white, Colors.transparent),
      DNButtonKind.whatsapp => (DN.wa, Colors.white, Colors.transparent),
      DNButtonKind.ghost => (DN.surface, DN.ink, DN.line),
      DNButtonKind.soft => (DN.emSoft, DN.emText, Colors.transparent),
      DNButtonKind.danger => (DN.roseSoft, DN.rose, Colors.transparent),
    };
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled || loading ? 1 : 0.5,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(height * 0.31),
            border: Border.all(color: border, width: 1.5),
            boxShadow: kind == DNButtonKind.primary
                ? const [BoxShadow(color: Color(0x55064E3B), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -10)]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(height * 0.31),
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
                    else ...[
                      if (icon != null) ...[
                        Icon(icon, size: 20, color: fg),
                        if (label.isNotEmpty) const SizedBox(width: 9),
                      ],
                      if (label.isNotEmpty)
                        Flexible(
                          child: Text(label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DNText.sans(size: height < 48 ? 14 : 15.5, weight: FontWeight.w700, color: fg)),
                        ),
                      if (trailingIcon != null) ...[
                        const SizedBox(width: 9),
                        Icon(trailingIcon, size: 20, color: fg),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Square icon button, 44px.
class DNIconButton extends StatelessWidget {
  const DNIconButton({super.key, required this.icon, required this.onPressed, required this.tooltip, this.onDark = false, this.size = 44, this.badge});
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool onDark;
  final double size;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final btn = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.14) : DN.surface,
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: onDark ? Colors.white.withValues(alpha: 0.22) : DN.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(size * 0.32),
          onTap: onPressed,
          child: Icon(icon, size: 21, color: onDark ? Colors.white : DN.ink),
        ),
      ),
    );
    return Tooltip(message: tooltip, child: Semantics(button: true, label: tooltip, child: btn));
  }
}

class DNChip extends StatelessWidget {
  const DNChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? DN.emDeep : DN.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? DN.emDeep : DN.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(label,
                style: DNText.sans(size: 13.5, weight: FontWeight.w600, color: selected ? Colors.white : DN.muted)),
          ),
        ),
      ),
    );
  }
}

class DNTag extends StatelessWidget {
  const DNTag(this.text, {super.key, this.saffron = false});
  final String text;
  final bool saffron;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: saffron ? DN.safSoft : DN.emSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DNText.sans(size: 12, weight: FontWeight.w600, color: saffron ? DN.safText : DN.emText)),
    );
  }
}

/// Review status of a shop as a small rounded label.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (text, fg, bg, icon) = switch (status) {
      'approved' => ('Live', DN.emText, DN.emSoft, Icons.check_circle_outline),
      'rejected' => ('Hidden', DN.rose, DN.roseSoft, Icons.block),
      _ => ('Pending review', DN.safText, DN.safSoft, Icons.schedule),
    };
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 6),
        Text(text, style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}

/// Rounded darzi picture. Works with built-in avatars and image URLs.
class DarziAvatar extends StatelessWidget {
  const DarziAvatar(this.url, {super.key, this.size = 48, this.border});
  final String url;
  final double size;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.storefront_outlined, color: DN.faint);
    Widget img;
    if (url.isEmpty) {
      img = fallback;
    } else if (url.startsWith('assets/')) {
      img = Image.asset(url, fit: BoxFit.cover);
    } else {
      img = CachedNetworkImage(imageUrl: url, fit: BoxFit.cover, errorWidget: (_, __, ___) => fallback);
    }
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: DN.pick(const Color(0xFFE8EEF9), const Color(0xFF1C2833)),
        borderRadius: BorderRadius.circular(size * 0.29),
        border: border == null ? null : Border.all(color: border!, width: 3),
      ),
      child: img,
    );
  }
}

class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, required this.color, required this.background, this.size = 44});
  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.31)),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }
}

class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 50});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF7EF),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 20, offset: Offset(0, 8), spreadRadius: -8)],
      ),
      child: Image.asset('assets/logo/logo.png', fit: BoxFit.contain),
    );
  }
}

/// Deep-emerald header with dashed "stitch" rings and a saffron glow.
class DNHero extends StatelessWidget {
  const DNHero({super.key, required this.child, this.radius = 36, this.glowLeft = false});
  final Widget child;
  final double radius;
  final bool glowLeft;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      child: Container(
        decoration: BoxDecoration(gradient: DN.heroGradient),
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _StitchPainter(glowLeft: glowLeft))),
          child,
        ]),
      ),
    );
  }
}

class _StitchPainter extends CustomPainter {
  _StitchPainter({required this.glowLeft});
  final bool glowLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final glowCenter = Offset(glowLeft ? 0 : size.width, size.height + 20);
    canvas.drawCircle(
      glowCenter,
      170,
      Paint()
        ..shader = RadialGradient(colors: [const Color(0x73F59E0B), const Color(0x00F59E0B)])
            .createShader(Rect.fromCircle(center: glowCenter, radius: 170)),
    );
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(size.width + 10, -20);
    for (final r in [150.0, 215.0]) {
      final path = Path()..addOval(Rect.fromCircle(center: c, radius: r));
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 11) {
          canvas.drawPath(m.extractPath(d, d + 6), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchPainter old) => old.glowLeft != glowLeft;
}

/// Two or three option switch, e.g. Sign in / Create account.
class DNSegmented extends StatelessWidget {
  const DNSegmented({super.key, required this.options, required this.index, required this.onChanged});
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: DN.sand, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        for (var i = 0; i < options.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? DN.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: i == index
                          ? const [BoxShadow(color: Color(0x1A0F2A22), blurRadius: 8, offset: Offset(0, 2))]
                          : null,
                    ),
                    child: Text(options[i],
                        style: DNText.sans(size: 14.5, weight: FontWeight.w700, color: i == index ? DN.ink : DN.muted)),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class DNNavItem {
  const DNNavItem(this.icon, this.label, {this.badge = 0});
  final IconData icon;
  final String label;
  final int badge;
}

/// Phone bottom navigation bar.
class DNBottomNav extends StatelessWidget {
  const DNBottomNav({super.key, required this.items, required this.index, required this.onTap});
  final List<DNNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DN.pick(const Color(0xF5FFFFFF), const Color(0xF5131D19)),
        border: Border(top: BorderSide(color: DN.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  label: items[i].label,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(clipBehavior: Clip.none, children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 58,
                            height: 32,
                            decoration: BoxDecoration(
                              color: i == index ? DN.emSoft : Colors.transparent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Icon(items[i].icon, size: 22, color: i == index ? DN.accent : DN.faint),
                          ),
                          if (items[i].badge > 0)
                            Positioned(
                              right: 6,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: DN.saf,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: Text('${items[i].badge}',
                                    style: DNText.sans(size: 10, weight: FontWeight.w800, color: Colors.white)),
                              ),
                            ),
                        ]),
                        const SizedBox(height: 4),
                        Text(items[i].label,
                            style: DNText.sans(
                                size: 11.5, weight: FontWeight.w600, color: i == index ? DN.accent : DN.faint)),
                      ],
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Wide-screen top bar with the logo and text navigation.
class DNTopBar extends StatelessWidget {
  const DNTopBar({super.key, required this.items, required this.index, required this.onTap, this.trailing, this.subtitle});
  final List<DNNavItem> items;
  final int index;
  final ValueChanged<int> onTap;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: DN.pick(const Color(0xF5FFFFFF), const Color(0xF5131D19)),
        border: Border(bottom: BorderSide(color: DN.line)),
      ),
      child: Row(children: [
        const LogoBadge(size: 42),
        const SizedBox(width: 12),
        Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Darzi Nearby', style: DNText.sans(size: 16.5, weight: FontWeight.w800)),
          if (subtitle != null) Text(subtitle!, style: DNText.sans(size: 12, weight: FontWeight.w600, color: DN.saf)),
        ]),
        const SizedBox(width: 36),
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Material(
              color: i == index ? DN.emSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onTap(i),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(children: [
                    Icon(items[i].icon, size: 19, color: i == index ? DN.accent : DN.muted),
                    const SizedBox(width: 8),
                    Text(items[i].label,
                        style: DNText.sans(size: 14, weight: FontWeight.w700, color: i == index ? DN.accent : DN.muted)),
                    if (items[i].badge > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(color: DN.safSoft, borderRadius: BorderRadius.circular(99)),
                        child: Text('${items[i].badge}', style: DNText.sans(size: 12, weight: FontWeight.w800, color: DN.safText)),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        const Spacer(),
        if (trailing != null) ...[trailing!, const SizedBox(width: 12)],
        const ThemeToggle(),
      ]),
    );
  }
}

/// Section title with an optional action on the right.
class DNSection extends StatelessWidget {
  const DNSection(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(children: [
        Expanded(child: Text(title, style: DNText.title)),
        if (action != null)
          onAction == null
              ? Text(action!, style: DNText.sans(size: 13.5, weight: FontWeight.w600, color: DN.em))
              : TextButton(
                  onPressed: onAction,
                  child: Text(action!, style: DNText.sans(size: 13.5, weight: FontWeight.w600, color: DN.em)),
                ),
      ]),
    );
  }
}

/// Keeps content at a readable width on big screens.
class DNPage extends StatelessWidget {
  const DNPage({super.key, required this.child, this.maxWidth = 1160});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// Short message at the bottom of the screen.
void showDNMessage(String message, {bool isError = true}) {
  Get.closeAllSnackbars();
  Get.showSnackbar(GetSnackBar(
    messageText: Text(message, style: DNText.sans(size: 14, color: Colors.white)),
    icon: Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
        color: isError ? const Color(0xFFFDA4AF) : const Color(0xFF6EE7B7)),
    backgroundColor: DN.pick(const Color(0xFF0F2A22), const Color(0xFF24332C)),
    borderRadius: 14,
    margin: const EdgeInsets.all(16),
    maxWidth: 520,
    duration: const Duration(seconds: 3),
  ));
}

/// Asks the user to confirm. Returns true when they agree.
Future<bool> confirmDN({required String title, required String message, required String confirm, bool danger = true}) async {
  final ok = await Get.dialog<bool>(AlertDialog(
    backgroundColor: DN.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    title: Text(title, style: DNText.serif(size: 22)),
    content: Text(message, style: DNText.body),
    actions: [
      TextButton(
        onPressed: () => Get.back(result: false),
        child: Text('Cancel', style: DNText.sans(size: 14, weight: FontWeight.w600, color: DN.muted)),
      ),
      DNButton(
        label: confirm,
        height: 44,
        kind: danger ? DNButtonKind.danger : DNButtonKind.primary,
        onPressed: () => Get.back(result: true),
      ),
    ],
  ));
  return ok == true;
}

/// "2 hours ago", "Yesterday", "3 days ago".
String timeAgo(DateTime? d) {
  if (d == null) return '—';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 30) return '${diff.inDays} days ago';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

/// "0.4 km" or "850 m".
String formatDistance(double meters) {
  if (meters < 0) return '';
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}
