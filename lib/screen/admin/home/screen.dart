import 'package:darzi_nearby/darzi_nearby.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AdminHomeController>();
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.slash): () =>
            c.searchFocus.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 1100;
          return Scaffold(
            backgroundColor: GlassColors.bg,
            drawer: wide
                ? null
                : Drawer(
                    backgroundColor: const Color(0xFF0B1220),
                    child: _Sidebar(c: c, inDrawer: true),
                  ),
            body: GlassBackground(
              child: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (wide)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
                        child: SizedBox(width: 232, child: _Sidebar(c: c)),
                      ),
                    Expanded(child: _Main(c: c, wide: wide)),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────

String _timeAgo(DateTime? d) {
  if (d == null) return '—';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) {
    return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
  }
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 30) return '${diff.inDays} days ago';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

String _waitingFor(DateTime? d) {
  if (d == null) return 'No one is waiting';
  final diff = DateTime.now().difference(d);
  if (diff.inHours < 1) return 'Oldest waiting under an hour';
  if (diff.inHours < 24) {
    return 'Oldest waiting ${diff.inHours} hour${diff.inHours == 1 ? '' : 's'}';
  }
  return 'Oldest waiting ${diff.inDays} day${diff.inDays == 1 ? '' : 's'}';
}

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

String _plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

// ── Sidebar ──────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.c, this.inDrawer = false});
  final AdminHomeController c;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    void go(String s) {
      c.openSection(s);
      if (inDrawer) Navigator.of(context).pop();
    }

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const LogoBadge(size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Darzi Nearby',
                      style: GlassText.style(size: 16.5, weight: FontWeight.w800)),
                  Text('Admin panel',
                      style: GlassText.style(
                          size: 12.5, weight: FontWeight.w600, color: GlassColors.gold)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 10),
            child: Text('MANAGE', style: GlassText.overline),
          ),
          Obx(() {
            final s = c.section.value;
            return Column(children: [
              _NavItem(
                icon: Icons.grid_view_rounded,
                label: 'Overview',
                selected: s == 'overview',
                onTap: () => go('overview'),
              ),
              _NavItem(
                icon: Icons.warning_amber_rounded,
                label: 'Pending',
                badge: c.count(DarziStatus.pending),
                badgeColor: GlassColors.gold,
                selected: s == DarziStatus.pending,
                onTap: () => go(DarziStatus.pending),
              ),
              _NavItem(
                icon: Icons.people_outline,
                label: 'Live darzi',
                badge: c.count(DarziStatus.approved),
                selected: s == DarziStatus.approved,
                onTap: () => go(DarziStatus.approved),
              ),
              _NavItem(
                icon: Icons.delete_outline,
                label: 'Rejected',
                badge: c.count(DarziStatus.rejected),
                selected: s == DarziStatus.rejected,
                onTap: () => go(DarziStatus.rejected),
              ),
            ]);
          }),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 10),
            child: Text('APP', style: GlassText.overline),
          ),
          _NavItem(
            icon: Icons.open_in_new,
            label: 'Open customer app',
            onTap: () => MyApp.routes.home.offAllNamed(),
          ),
          const Spacer(),
          _AccountCard(c: c),
        ],
      ),
    );

    if (inDrawer) return body;
    return GlassCard(padding: EdgeInsets.zero, radius: 22, child: body);
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x660F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GlassColors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: GlassColors.goldGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(c.adminName[0],
                  style: GlassText.style(
                      size: 16, weight: FontWeight.w800, color: const Color(0xFF1F1300))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.adminName,
                      style: GlassText.style(size: 14.5, weight: FontWeight.w700)),
                  Text(c.adminEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GlassText.style(size: 12.5, color: GlassColors.muted)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 12),
          SoftButton(
            label: 'Sign out',
            icon: Icons.logout,
            tone: GlassColors.rose,
            background: GlassColors.soft(GlassColors.rose),
            height: 44,
            onPressed: c.signOut,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.badgeColor,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? badge;
  final Color? badgeColor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? GlassColors.text : GlassColors.muted;
    final hot = badgeColor != null && (badge ?? 0) > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? const Color(0x402563EB) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: selected ? const Color(0x803B82F6) : Colors.transparent),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: selected ? GlassColors.blueText : color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                      style: GlassText.style(
                          size: 14.5,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: color)),
                ),
                if (badge != null)
                  Container(
                    constraints: const BoxConstraints(minWidth: 26),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: hot ? GlassColors.soft(badgeColor!) : const Color(0x26A3B1C6),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text('$badge',
                        style: GlassText.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: hot ? badgeColor! : GlassColors.muted)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Main area ────────────────────────────────────────────────────────

class _Main extends StatelessWidget {
  const _Main({required this.c, required this.wide});
  final AdminHomeController c;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final pad = box.maxWidth < 600 ? 16.0 : 24.0;
      return Obx(() {
        final header = _Header(c: c, wide: wide);
        switch (c.state.value) {
          case AdminScreenState.loading:
            return Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 0),
              child: Column(children: [
                header,
                const Expanded(
                  child: Center(child: CircularProgressIndicator(color: GlassColors.blue)),
                ),
              ]),
            );
          case AdminScreenState.error:
            return Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 0),
              child: Column(children: [
                header,
                Expanded(child: Center(child: _ErrorBox(c: c))),
              ]),
            );
          case AdminScreenState.completed:
            // Desktop: everything fits on one screen, the list scrolls inside
            // its panel. Smaller screens: the whole page scrolls.
            final fixed = box.maxWidth >= 1180 && box.maxHeight >= 720;
            if (fixed) {
              return Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    _Stats(c: c),
                    const SizedBox(height: 22),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _ListPanel(c: c, fill: true)),
                          const SizedBox(width: 18),
                          SizedBox(width: 340, child: _Insights(c: c, fill: true)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  _Stats(c: c),
                  const SizedBox(height: 20),
                  _ListPanel(c: c, fill: false),
                  const SizedBox(height: 20),
                  _Insights(c: c, fill: false),
                ],
              ),
            );
        }
      });
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.c, required this.wide});
  final AdminHomeController c;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final pending = c.count(DarziStatus.pending);
    final sub = c.state.value != AdminScreenState.completed
        ? 'Loading shops…'
        : pending == 0
            ? 'No shops are waiting for review.'
            : '${_plural(pending, 'new shop')} ${pending == 1 ? 'is' : 'are'} waiting for your review.';

    final title = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_greeting()}, ${c.adminName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: narrow ? GlassText.h2 : GlassText.h1),
          const SizedBox(height: 4),
          Text(sub, style: GlassText.style(size: 14.5, color: GlassColors.muted)),
        ],
      ),
    );

    final menu = Builder(
      builder: (ctx) => SoftButton(
        icon: Icons.menu,
        tooltip: 'Open menu',
        height: 46,
        onPressed: () => Scaffold.of(ctx).openDrawer(),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 22),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  if (!wide) ...[menu, const SizedBox(width: 12)],
                  title,
                ]),
                const SizedBox(height: 14),
                _SearchBox(c: c),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!wide) ...[menu, const SizedBox(width: 14)],
                title,
                const SizedBox(width: 20),
                SizedBox(width: 320, child: _SearchBox(c: c)),
              ],
            ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color col, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: col, width: w),
        );
    return SizedBox(
      height: 46,
      child: TextField(
        controller: c.searchText,
        focusNode: c.searchFocus,
        onChanged: (v) => c.query.value = v,
        style: GlassText.style(size: 14.5),
        cursorColor: GlassColors.blue,
        decoration: InputDecoration(
          hintText: 'Search darzi by name',
          hintStyle: GlassText.style(size: 14.5, color: GlassColors.faint),
          prefixIcon: const Icon(Icons.search, size: 20, color: GlassColors.muted),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              width: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: GlassColors.strokeStrong),
              ),
              child: Text('/', style: GlassText.style(size: 11.5, color: GlassColors.muted)),
            ),
          ),
          filled: true,
          fillColor: const Color(0x99111827),
          contentPadding: EdgeInsets.zero,
          enabledBorder: border(GlassColors.strokeStrong),
          focusedBorder: border(GlassColors.blue, 1.5),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconBox(Icons.cloud_off_outlined, color: GlassColors.rose, size: 52),
            const SizedBox(height: 16),
            Text('Could not load shops', style: GlassText.h2),
            const SizedBox(height: 6),
            Text(c.error.value, textAlign: TextAlign.center, style: GlassText.body),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GradientButton(label: 'Try again', icon: Icons.refresh, onPressed: c.load),
                const SizedBox(width: 10),
                SoftButton(label: 'Sign out', icon: Icons.logout, height: 50, onPressed: c.signOut),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat cards ───────────────────────────────────────────────────────

class _Stats extends StatelessWidget {
  const _Stats({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCard(
        icon: Icons.warning_amber_rounded,
        color: GlassColors.gold,
        value: c.count(DarziStatus.pending),
        label: 'Pending review',
        caption: _waitingFor(c.oldestPending),
        onTap: () => c.openSection(DarziStatus.pending),
      ),
      _StatCard(
        icon: Icons.check,
        color: GlassColors.green,
        value: c.count(DarziStatus.approved),
        label: 'Live darzi',
        caption: 'Visible to customers',
        onTap: () => c.openSection(DarziStatus.approved),
      ),
      _StatCard(
        icon: Icons.content_cut,
        color: GlassColors.blue,
        value: c.serviceCount,
        label: 'Services offered',
        caption: 'Across live darzi',
      ),
      _StatCard(
        icon: Icons.delete_outline,
        color: GlassColors.rose,
        value: c.count(DarziStatus.rejected),
        label: 'Rejected',
        caption: 'Hidden from customers',
        onTap: () => c.openSection(DarziStatus.rejected),
      ),
    ];
    return LayoutBuilder(builder: (context, box) {
      final perRow = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 440 ? 2 : 1);
      const gap = 18.0;
      final w = (box.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final card in cards) SizedBox(width: w, child: card)],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.caption,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String label;
  final String caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      height: 106,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xCC0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Stack(
        children: [
          // Coloured glow on the right half of the card.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.75, -0.2),
                  radius: 1.25,
                  colors: [
                    color.withValues(alpha: 0.42),
                    color.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$value',
                          style: GlassText.style(size: 28, weight: FontWeight.w800, height: 1.05)),
                      const SizedBox(height: 4),
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GlassText.style(size: 14.5, weight: FontWeight.w700)),
                      Text(caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GlassText.style(size: 12.5, color: GlassColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: card),
    );
  }
}

// ── Shop list (table) ────────────────────────────────────────────────

class _ListPanel extends StatelessWidget {
  const _ListPanel({required this.c, required this.fill});
  final AdminHomeController c;

  /// True when the panel has a fixed height and the rows scroll inside it.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 20,
      child: Obx(() {
        final items = c.visible;
        final tab = c.tab.value;
        final title = switch (tab) {
          DarziStatus.approved => 'Live darzi',
          DarziStatus.rejected => 'Rejected shops',
          _ => 'Shop requests',
        };
        final footer = switch (tab) {
          DarziStatus.approved => '${c.count(tab)} live',
          DarziStatus.rejected => '${c.count(tab)} rejected',
          _ => '${c.count(tab)} waiting',
        };

        return LayoutBuilder(builder: (context, box) {
          final table = box.maxWidth >= 760;
          final rows = items.isEmpty
              ? _Empty(tab: tab, searching: c.query.value.trim().isNotEmpty)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final r in items) _ShopRow(c: c, r: r, table: table),
                  ],
                );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    Text(title, style: GlassText.style(size: 17, weight: FontWeight.w800)),
                    _Tabs(c: c),
                  ],
                ),
              ),
              const Divider(height: 1, color: GlassColors.stroke),
              if (table && items.isNotEmpty) const _TableHeader(),
              if (fill)
                Expanded(child: SingleChildScrollView(child: rows))
              else
                rows,
              const Divider(height: 1, color: GlassColors.stroke),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 6, 12, 6),
                child: Row(children: [
                  Expanded(
                    child: Text(footer,
                        style: GlassText.style(size: 13, color: GlassColors.muted)),
                  ),
                  TextButton(
                    onPressed: _showGuidelines,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Review guidelines',
                          style: GlassText.style(
                              size: 13.5, weight: FontWeight.w700, color: GlassColors.blueText)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 18, color: GlassColors.blueText),
                    ]),
                  ),
                ]),
              ),
            ],
          );
        });
      }),
    );
  }

  void _showGuidelines() {
    Widget point(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.check_circle_outline, size: 18, color: GlassColors.green),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: GlassText.body)),
          ]),
        );
    Get.dialog(AlertDialog(
      backgroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: GlassColors.strokeStrong),
      ),
      title: Text('Review guidelines', style: GlassText.h2),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          point('The shop name is a real tailor shop, not a person or a test.'),
          point('The WhatsApp number is a Pakistani mobile number (03xx).'),
          point('The location on the map matches the address in Lahore.'),
          point('Services are real tailoring work, e.g. Shalwar Kameez, Alterations.'),
          point('Reject anything fake, rude or copied from another shop.'),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Got it',
              style: GlassText.style(size: 14, weight: FontWeight.w700, color: GlassColors.blueText)),
        ),
      ],
    ));
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    Widget tab(String status, String label) {
      final on = c.tab.value == status;
      return Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? const Color(0x592563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => c.tab.value = status,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: on ? const Color(0x803B82F6) : Colors.transparent),
              ),
              child: Text('$label · ${c.count(status)}',
                  style: GlassText.style(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: on ? GlassColors.text : GlassColors.muted)),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0x990F172A),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: GlassColors.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tab(DarziStatus.pending, 'Pending'),
          const SizedBox(width: 4),
          tab(DarziStatus.approved, 'Live'),
          const SizedBox(width: 4),
          tab(DarziStatus.rejected, 'Rejected'),
        ],
      ),
    );
  }
}

const _decisionWidth = 228.0;

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    Text h(String t) => Text(t, style: GlassText.overline);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: GlassColors.stroke)),
      ),
      child: Row(children: [
        Expanded(flex: 5, child: h('DARZI')),
        Expanded(flex: 3, child: h('AREA')),
        Expanded(flex: 3, child: h('JOINED')),
        SizedBox(
          width: _decisionWidth,
          child: Align(alignment: Alignment.centerRight, child: h('DECISION')),
        ),
      ]),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.tab, required this.searching});
  final String tab;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final (icon, title, text) = searching
        ? (Icons.search_off, 'No match', 'Try a different name, email or area.')
        : switch (tab) {
            DarziStatus.pending => (
                Icons.task_alt,
                'All caught up',
                'New darzi sign-ups will appear here for review.'
              ),
            DarziStatus.approved => (
                Icons.storefront_outlined,
                'No live shops yet',
                'Approve a pending shop to make it visible to customers.'
              ),
            _ => (Icons.block, 'Nothing rejected', 'Rejected shops will show here.'),
          };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
      child: Column(
        children: [
          IconBox(icon, color: GlassColors.blue, size: 56),
          const SizedBox(height: 14),
          Text(title, style: GlassText.h2),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center, style: GlassText.body),
        ],
      ),
    );
  }
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.c, required this.r, required this.table});
  final AdminHomeController c;
  final DarziRecord r;
  final bool table;

  @override
  Widget build(BuildContext context) {
    final busy = c.busy.contains(r.info.uid);

    final darzi = Row(children: [
      DarziAvatar(r.info.userImgUrl.value, size: 44),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.info.fullname.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GlassText.style(size: 14.5, weight: FontWeight.w700)),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.mail_outline, size: 14, color: GlassColors.muted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(r.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GlassText.style(size: 13, color: GlassColors.muted)),
              ),
            ]),
          ],
        ),
      ),
    ]);

    final area = Row(children: [
      const Icon(Icons.place_outlined, size: 17, color: GlassColors.blueText),
      const SizedBox(width: 6),
      Flexible(
        child: Text(c.areaOf(r),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GlassText.style(size: 14, weight: FontWeight.w600)),
      ),
    ]);

    final joined = Text(_timeAgo(r.createdAt),
        style: GlassText.style(size: 14, color: GlassColors.muted));

    Widget decision(String label, IconData? icon, Color tone, VoidCallback? onTap,
            {bool loading = false}) =>
        SoftButton(
          label: label,
          icon: icon,
          tone: tone,
          background: GlassColors.soft(tone).withValues(alpha: 0.10),
          height: 40,
          loading: loading,
          onPressed: onTap,
        );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SoftButton(
          icon: Icons.visibility_outlined,
          tooltip: 'View profile',
          height: 40,
          onPressed: () => c.view(r),
        ),
        const SizedBox(width: 6),
        if (!r.isApproved) ...[
          decision('Approve', Icons.check, GlassColors.green,
              () => c.setStatus(r, DarziStatus.approved),
              loading: busy),
          const SizedBox(width: 6),
        ],
        if (r.isPending)
          decision('Reject', null, GlassColors.rose,
              busy ? null : () => c.setStatus(r, DarziStatus.rejected)),
        if (r.isApproved) ...[
          decision('Hide', Icons.visibility_off_outlined, GlassColors.gold,
              () => c.setStatus(r, DarziStatus.rejected),
              loading: busy),
          const SizedBox(width: 6),
        ],
        if (!r.isPending)
          SoftButton(
            icon: Icons.delete_outline,
            tooltip: 'Delete shop',
            tone: GlassColors.rose,
            height: 40,
            onPressed: busy ? null : () => c.delete(r),
          ),
      ],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: GlassColors.stroke)),
      ),
      child: table
          ? Row(children: [
              Expanded(flex: 5, child: darzi),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: area),
              Expanded(flex: 3, child: joined),
              SizedBox(
                width: _decisionWidth,
                child: Align(alignment: Alignment.centerRight, child: actions),
              ),
            ])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                darzi,
                const SizedBox(height: 10),
                Row(children: [
                  Flexible(child: area),
                  const SizedBox(width: 14),
                  joined,
                ]),
                const SizedBox(height: 10),
                SingleChildScrollView(scrollDirection: Axis.horizontal, child: actions),
              ],
            ),
    );
  }
}

// ── Right column ─────────────────────────────────────────────────────

class _Insights extends StatelessWidget {
  const _Insights({required this.c, required this.fill});
  final AdminHomeController c;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final services = c.topServices;
      final areas = c.byArea;
      final maxS = services.isEmpty ? 1 : services.first.value;

      final top = GlassCard(
        padding: const EdgeInsets.all(22),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Top services', style: GlassText.style(size: 17, weight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text('How many darzi offer each service',
                style: GlassText.style(size: 13, color: GlassColors.muted)),
            const SizedBox(height: 16),
            if (services.isEmpty)
              Text('Services appear once shops are live.', style: GlassText.small)
            else
              for (final e in services)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(e.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GlassText.style(size: 14, weight: FontWeight.w700)),
                        ),
                        Text('${e.value} darzi',
                            style: GlassText.style(size: 13, color: GlassColors.muted)),
                      ]),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: e.value / maxS,
                          minHeight: 6,
                          color: GlassColors.blue,
                          backgroundColor: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      );

      final areaList = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (areas.isEmpty)
            Text('No live shops yet.', style: GlassText.small)
          else
            for (final e in areas)
              Container(
                height: 46,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0x660F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: GlassColors.stroke),
                ),
                child: Row(children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: GlassColors.soft(GlassColors.blue),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.place_outlined, size: 17, color: GlassColors.blueText),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(e.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GlassText.style(size: 14.5, weight: FontWeight.w700)),
                  ),
                  Text('${e.value} darzi',
                      style: GlassText.style(size: 13, color: GlassColors.muted)),
                ]),
              ),
        ],
      );

      final byArea = GlassCard(
        padding: const EdgeInsets.all(22),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Text('Darzi by area', style: GlassText.style(size: 17, weight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text('Nearest Lahore area to each shop',
                style: GlassText.style(size: 13, color: GlassColors.muted)),
            const SizedBox(height: 16),
            if (fill) Expanded(child: SingleChildScrollView(child: areaList)) else areaList,
          ],
        ),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          const SizedBox(height: 18),
          if (fill) Expanded(child: byArea) else byArea,
        ],
      );
    });
  }
}
