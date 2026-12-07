import 'package:darzi_nearby/darzi_nearby.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AdminHomeController>();
    return LayoutBuilder(builder: (context, box) {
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
              children: [
                if (wide) SizedBox(width: 256, child: _Sidebar(c: c)),
                Expanded(child: _Main(c: c, wide: wide)),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ── Sidebar ──────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.c, this.inDrawer = false});
  final AdminHomeController c;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    void go(String status) {
      c.tab.value = status;
      if (inDrawer) Navigator.of(context).pop();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0x99070B16),
        border: inDrawer
            ? null
            : const Border(right: BorderSide(color: GlassColors.stroke)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const LogoBadge(size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Darzi Nearby',
                      style: GlassText.style(size: 16, weight: FontWeight.w800)),
                  Text('Admin console', style: GlassText.style(size: 12.5, color: GlassColors.faint)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text('REVIEW', style: GlassText.overline),
          ),
          Obx(() => Column(children: [
                _NavItem(
                  icon: Icons.schedule,
                  label: 'Pending',
                  badge: c.count(DarziStatus.pending),
                  badgeColor: GlassColors.gold,
                  selected: c.tab.value == DarziStatus.pending,
                  onTap: () => go(DarziStatus.pending),
                ),
                _NavItem(
                  icon: Icons.storefront_outlined,
                  label: 'Live darzi',
                  badge: c.count(DarziStatus.approved),
                  selected: c.tab.value == DarziStatus.approved,
                  onTap: () => go(DarziStatus.approved),
                ),
                _NavItem(
                  icon: Icons.block,
                  label: 'Rejected',
                  badge: c.count(DarziStatus.rejected),
                  selected: c.tab.value == DarziStatus.rejected,
                  onTap: () => go(DarziStatus.rejected),
                ),
              ])),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text('APP', style: GlassText.overline),
          ),
          _NavItem(
            icon: Icons.open_in_new,
            label: 'Open customer app',
            onTap: () => MyApp.routes.home.offAllNamed(),
          ),
          _NavItem(
            icon: Icons.refresh,
            label: 'Refresh data',
            onTap: () {
              if (inDrawer) Navigator.of(context).pop();
              c.load();
            },
          ),
          const Spacer(),
          GlassCard(
            padding: const EdgeInsets.all(12),
            radius: 14,
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: GlassColors.brandGradient,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    c.adminEmail.isEmpty ? 'A' : c.adminEmail[0].toUpperCase(),
                    style: GlassText.style(size: 15, weight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin',
                          style: GlassText.style(size: 13.5, weight: FontWeight.w700)),
                      Text(c.adminEmail,
                          overflow: TextOverflow.ellipsis,
                          style: GlassText.style(size: 12, color: GlassColors.faint)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: c.signOut,
                  icon: const Icon(Icons.logout, size: 20, color: GlassColors.muted),
                ),
              ],
            ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? const Color(0x333B82F6) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x553B82F6)),
                  )
                : null,
            child: Row(
              children: [
                Icon(icon, size: 20, color: selected ? GlassColors.blueText : color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                      style: GlassText.style(
                          size: 14,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: color)),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor != null && badge! > 0
                          ? GlassColors.soft(badgeColor!)
                          : const Color(0x22A3B1C6),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text('$badge',
                        style: GlassText.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: badgeColor != null && badge! > 0
                                ? badgeColor!
                                : GlassColors.muted)),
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
    return Obx(() {
      switch (c.state.value) {
        case AdminScreenState.loading:
          return Column(children: [
            _header(context),
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: GlassColors.blue),
              ),
            ),
          ]);
        case AdminScreenState.error:
          return Column(children: [
            _header(context),
            Expanded(child: Center(child: _ErrorBox(c: c))),
          ]);
        case AdminScreenState.completed:
          return LayoutBuilder(builder: (context, box) {
            final side = box.maxWidth >= 1180;
            final pad = box.maxWidth < 600 ? 16.0 : 32.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, padded: false),
                  _Stats(c: c),
                  const SizedBox(height: 24),
                  if (side)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _ListPanel(c: c)),
                        const SizedBox(width: 24),
                        SizedBox(width: 320, child: _Insights(c: c)),
                      ],
                    )
                  else ...[
                    _ListPanel(c: c),
                    const SizedBox(height: 24),
                    _Insights(c: c),
                  ],
                ],
              ),
            );
          });
      }
    });
  }

  Widget _header(BuildContext context, {bool padded = true}) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          padded ? (narrow ? 16 : 32) : 0, 24, padded ? (narrow ? 16 : 32) : 0, 24),
      child: Row(
        children: [
          if (!wide) ...[
            Builder(
              builder: (ctx) => SoftButton(
                icon: Icons.menu,
                tooltip: 'Open menu',
                height: 44,
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shop approvals',
                    style: narrow ? GlassText.h2 : GlassText.h1),
                if (!narrow) ...[
                  const SizedBox(height: 4),
                  Text('Review new darzi before customers can see them.',
                      style: GlassText.body),
                ],
              ],
            ),
          ),
          SoftButton(
            icon: Icons.refresh,
            label: narrow ? null : 'Refresh',
            tooltip: 'Refresh',
            height: 44,
            onPressed: c.load,
          ),
        ],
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
            Text(c.error.value,
                textAlign: TextAlign.center, style: GlassText.body),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GradientButton(
                    label: 'Try again', icon: Icons.refresh, onPressed: c.load),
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

class _Stats extends StatelessWidget {
  const _Stats({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCard(
        icon: Icons.schedule,
        color: GlassColors.gold,
        label: 'Waiting for review',
        value: c.count(DarziStatus.pending),
        onTap: () => c.tab.value = DarziStatus.pending,
      ),
      _StatCard(
        icon: Icons.storefront_outlined,
        color: GlassColors.green,
        label: 'Live darzi',
        value: c.count(DarziStatus.approved),
        onTap: () => c.tab.value = DarziStatus.approved,
      ),
      _StatCard(
        icon: Icons.content_cut,
        color: GlassColors.blue,
        label: 'Live services',
        value: c.serviceCount,
      ),
      _StatCard(
        icon: Icons.block,
        color: GlassColors.rose,
        label: 'Rejected',
        value: c.count(DarziStatus.rejected),
        onTap: () => c.tab.value = DarziStatus.rejected,
      ),
    ];
    return LayoutBuilder(builder: (context, box) {
      final perRow = box.maxWidth >= 860 ? 4 : 2;
      const gap = 16.0;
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
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = GlassCard(
      padding: const EdgeInsets.all(18),
      radius: 18,
      child: Row(
        children: [
          IconBox(icon, color: color, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value',
                    style: GlassText.style(size: 26, weight: FontWeight.w800, height: 1.1)),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GlassText.small),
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

// ── Shop list ────────────────────────────────────────────────────────

class _ListPanel extends StatelessWidget {
  const _ListPanel({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final items = c.visible;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                _Tabs(c: c),
                SizedBox(
                  width: 280,
                  height: 44,
                  child: TextField(
                    controller: c.searchText,
                    onChanged: (v) => c.query.value = v,
                    style: GlassText.style(size: 14),
                    cursorColor: GlassColors.blue,
                    decoration: InputDecoration(
                      hintText: 'Search name, email or area',
                      hintStyle: GlassText.style(size: 14, color: GlassColors.faint),
                      prefixIcon: const Icon(Icons.search, size: 20, color: GlassColors.muted),
                      filled: true,
                      fillColor: GlassColors.field,
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: GlassColors.strokeStrong),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: GlassColors.blue, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              _Empty(tab: c.tab.value, searching: c.query.value.isNotEmpty)
            else
              for (final r in items) _ShopRow(c: c, r: r),
          ],
        );
      }),
    );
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
          color: on ? const Color(0xFF1E293B) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => c.tab.value = status,
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text('$label  ${c.count(status)}',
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
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.field,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GlassColors.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tab(DarziStatus.pending, 'Pending'),
          tab(DarziStatus.approved, 'Live'),
          tab(DarziStatus.rejected, 'Rejected'),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(vertical: 48),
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

String _date(DateTime? d) {
  if (d == null) return '';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

class _ShopRow extends StatelessWidget {
  const _ShopRow({required this.c, required this.r});
  final AdminHomeController c;
  final DarziRecord r;

  @override
  Widget build(BuildContext context) {
    final busy = c.busy.contains(r.info.uid);
    final meta = [
      c.areaOf(r),
      '${r.info.services.length} service${r.info.services.length == 1 ? '' : 's'}',
      if (r.createdAt != null) 'Joined ${_date(r.createdAt)}',
    ].join('  ·  ');

    final actions = <Widget>[
      SoftButton(icon: Icons.visibility_outlined, tooltip: 'View profile', onPressed: () => c.view(r)),
      if (!r.isApproved)
        SoftButton(
          label: 'Approve',
          icon: Icons.check,
          tone: GlassColors.green,
          background: GlassColors.soft(GlassColors.green),
          loading: busy,
          onPressed: () => c.setStatus(r, DarziStatus.approved),
        ),
      if (r.isPending)
        SoftButton(
          label: 'Reject',
          icon: Icons.close,
          tone: GlassColors.rose,
          background: GlassColors.soft(GlassColors.rose),
          onPressed: busy ? null : () => c.setStatus(r, DarziStatus.rejected),
        ),
      if (r.isApproved)
        SoftButton(
          label: 'Hide',
          icon: Icons.visibility_off_outlined,
          tone: GlassColors.gold,
          background: GlassColors.soft(GlassColors.gold),
          loading: busy,
          onPressed: () => c.setStatus(r, DarziStatus.rejected),
        ),
      if (!r.isPending)
        SoftButton(
          icon: Icons.delete_outline,
          tooltip: 'Delete shop',
          tone: GlassColors.rose,
          onPressed: busy ? null : () => c.delete(r),
        ),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x8C0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GlassColors.stroke),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final info = Row(
          children: [
            DarziAvatar(r.info.userImgUrl.value, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.info.fullname.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GlassText.style(size: 15.5, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(r.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GlassText.style(size: 13, color: GlassColors.blueText)),
                  const SizedBox(height: 4),
                  Text(meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GlassText.style(size: 12.5, color: GlassColors.faint)),
                ],
              ),
            ),
          ],
        );
        final buttons = Wrap(spacing: 8, runSpacing: 8, children: actions);
        if (box.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [info, const SizedBox(height: 12), buttons],
          );
        }
        return Row(
          children: [
            Expanded(child: info),
            const SizedBox(width: 12),
            buttons,
          ],
        );
      }),
    );
  }
}

// ── Right column ─────────────────────────────────────────────────────

class _Insights extends StatelessWidget {
  const _Insights({required this.c});
  final AdminHomeController c;

  Widget _bars(String title, IconData icon, Color color,
      List<MapEntry<String, int>> data, String empty) {
    final max = data.isEmpty ? 1 : data.first.value;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(title, style: GlassText.style(size: 15, weight: FontWeight.w800)),
          ]),
          const SizedBox(height: 16),
          if (data.isEmpty)
            Text(empty, style: GlassText.small)
          else
            for (final e in data)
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
                            style: GlassText.style(size: 13.5, weight: FontWeight.w600)),
                      ),
                      Text('${e.value}',
                          style: GlassText.style(size: 13, weight: FontWeight.w700, color: GlassColors.muted)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: e.value / max,
                        minHeight: 6,
                        color: color,
                        backgroundColor: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bars('Top services', Icons.content_cut, GlassColors.blue,
                c.topServices, 'Services appear once shops are live.'),
            const SizedBox(height: 16),
            _bars('Live darzi by area', Icons.place_outlined, GlassColors.gold,
                c.byArea, 'No live shops yet.'),
          ],
        ));
  }
}
