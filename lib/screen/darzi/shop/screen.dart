import 'package:darzi_nearby/darzi_nearby.dart';

/// The darzi (shop owner) app: home, edit shop, account.
class DarziShopScreen extends StatelessWidget {
  const DarziShopScreen({super.key});

  static const _items = [
    DNNavItem(Icons.home_outlined, 'Home'),
    DNNavItem(Icons.storefront_outlined, 'My shop'),
    DNNavItem(Icons.person_outline, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DarziShopController>();
    final wide = DN.wide(context);
    return Obx(() {
      Widget body;
      if (c.loading.value) {
        body = const Center(child: CircularProgressIndicator());
      } else if (c.loadError.value.isNotEmpty) {
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Could not load your shop', style: DNText.title),
              const SizedBox(height: 6),
              Text(c.loadError.value, textAlign: TextAlign.center, style: DNText.body),
              const SizedBox(height: 16),
              DNButton(label: 'Try again', icon: Icons.refresh, onPressed: c.load),
            ]),
          ),
        );
      } else {
        body = IndexedStack(index: c.tab.value, children: [
          _HomeTab(c: c),
          _ShopForm(c: c),
          _AccountTab(c: c),
        ]);
      }
      if (wide) {
        return Scaffold(
          body: Column(children: [
            DNTopBar(
              items: _items,
              index: c.tab.value,
              onTap: (i) => c.tab.value = i,
              subtitle: 'Darzi',
              trailing: Text(c.email, style: DNText.small),
            ),
            Expanded(child: body),
          ]),
        );
      }
      return Scaffold(
        body: body,
        bottomNavigationBar: DNBottomNav(items: _items, index: c.tab.value, onTap: (i) => c.tab.value = i),
      );
    });
  }
}

// ── Home tab ─────────────────────────────────────────────────────────

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, wide ? 28 : 12, 20, 24),
        child: DNPage(
          maxWidth: 920,
          child: Obx(() {
            final r = c.record.value;
            final name = r?.info.fullname.value ?? 'Welcome';
            final grid = [
              _Action(Icons.edit_outlined, DN.em, DN.emSoft, 'Edit details', 'Name, phone, address', () => c.tab.value = 1),
              _Action(Icons.content_cut, DN.saf, DN.safSoft, 'Services', '${c.services.length} added', () => c.tab.value = 1),
              _Action(Icons.place_outlined, DN.blue, DN.blueSoft, 'Location', c.areaName, () => c.tab.value = 1),
              _Action(Icons.visibility_outlined, DN.ink, DN.sand, 'Preview', 'See what customers see', c.preview),
            ];
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Assalam o Alaikum,', style: DNText.sans(size: 13.5, color: DN.muted)),
                    const SizedBox(height: 2),
                    Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: DNText.serif(size: wide ? 34 : 25)),
                  ]),
                ),
                DarziAvatar(c.avatar.value, size: 50),
                if (!wide) ...[const SizedBox(width: 10), const ThemeToggle()],
              ]),
              const SizedBox(height: 18),
              _StatusCard(record: r, onSetup: () => c.tab.value = 1),
              const SizedBox(height: 14),
              _Strength(c: c),
              const DNSection('Manage your shop'),
              LayoutBuilder(builder: (context, box) {
                final cols = box.maxWidth >= 700 ? 4 : 2;
                const gap = 12.0;
                final w = (box.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(spacing: gap, runSpacing: gap, children: [
                  for (final a in grid) SizedBox(width: w, child: a),
                ]);
              }),
            ]);
          }),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.record, required this.onSetup});
  final DarziRecord? record;
  final VoidCallback onSetup;

  @override
  Widget build(BuildContext context) {
    final r = record;
    // Steps: account, shop details, review, live.
    final step = r == null ? 1 : (r.isApproved ? 4 : 2);
    final (bg, border, fg, sub, icon, title, text) = r == null
        ? (DN.dark ? const [Color(0xFF0F2A21), Color(0xFF0B231B)] : const [Color(0xFFEFF8F3), Color(0xFFDDF1E6)], DN.pick(const Color(0xFFB9E2CC), const Color(0xFF1E4D3D)), DN.accent, DN.emText, Icons.storefront_outlined,
            'Set up your shop', 'Add your details so customers can find you.')
        : r.isApproved
            ? (DN.dark ? const [Color(0xFF0F2A21), Color(0xFF0B231B)] : const [Color(0xFFEFF8F3), Color(0xFFDDF1E6)], DN.pick(const Color(0xFFB9E2CC), const Color(0xFF1E4D3D)), DN.accent, DN.emText,
                Icons.check_circle_outline, 'Your shop is live', 'Customers nearby can find you and message you.')
            : r.isRejected
                ? (DN.dark ? const [Color(0xFF2A1219), Color(0xFF221015)] : const [Color(0xFFFFF1F3), Color(0xFFFFE4E8)], DN.pick(const Color(0xFFFBC5CF), const Color(0xFF5A2330)), DN.pick(const Color(0xFF9F1239), const Color(0xFFFDA4AF)), DN.rose, Icons.block,
                    'Your shop is hidden', 'Please check your details. Contact support if this is a mistake.')
                : (DN.dark ? const [Color(0xFF2A200D), Color(0xFF221A0A)] : const [Color(0xFFFFF6E3), Color(0xFFFDEBC6)], DN.pick(const Color(0xFFF6D9A0), const Color(0xFF5A4316)), DN.pick(const Color(0xFF78350F), const Color(0xFFFCD34D)), DN.safText,
                    Icons.schedule, 'Waiting for approval', 'Usually reviewed within a day. You can keep editing.');
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: bg),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: DN.surface, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: sub),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: DNText.sans(size: 16.5, weight: FontWeight.w700, color: fg)),
              Text(text, style: DNText.sans(size: 13, color: sub)),
            ]),
          ),
        ]),
        if (r == null || !r.isRejected) ...[
          const SizedBox(height: 18),
          Row(children: [
            _Step(label: 'Account', state: 2),
            _Line(done: step >= 2),
            _Step(label: 'Shop details', state: step >= 2 ? 2 : 1),
            _Line(done: step >= 4),
            _Step(label: 'Review', state: step >= 4 ? 2 : (step == 2 ? 1 : 0)),
            _Line(done: step >= 4),
            _Step(label: 'Live', state: step >= 4 ? 2 : 0, icon: Icons.storefront_outlined),
          ]),
        ],
        if (r == null) ...[
          const SizedBox(height: 16),
          DNButton(label: 'Add shop details', icon: Icons.arrow_forward, expand: true, onPressed: onSetup),
        ],
      ]),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.state, this.icon = Icons.schedule});
  final String label;

  /// 0 = not reached, 1 = current, 2 = done.
  final int state;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Column(children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: state == 2 ? DN.em : DN.surface.withValues(alpha: state == 1 ? 1 : 0.6),
            shape: BoxShape.circle,
            boxShadow: state == 1 ? const [BoxShadow(color: Color(0x33D97706), spreadRadius: 4)] : null,
          ),
          child: Icon(state == 2 ? Icons.check : icon, size: 16, color: state == 2 ? Colors.white : DN.saf),
        ),
        const SizedBox(height: 6),
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.visible,
            softWrap: false,
            style: DNText.sans(size: 11, weight: FontWeight.w700, color: DN.pick(const Color(0xFF6B4A1E), const Color(0xFFE9D3A8)))),
      ]),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.done});
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: done ? DN.em : const Color(0x66D97706),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _Strength extends StatelessWidget {
  const _Strength({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    return DNCard(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final list = c.checklist;
        final pct = c.strength;
        final todo = list.where((e) => !e.$1).take(2).toList();
        final done = list.where((e) => e.$1).take(2 - todo.length.clamp(0, 2)).toList();
        return Row(children: [
          SizedBox(
            width: 74,
            height: 74,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  color: DN.em,
                  backgroundColor: DN.pick(const Color(0xFFEEF5F1), const Color(0xFF1A2A24)),
                ),
              ),
              Text('${(pct * 100).round()}%', style: DNText.sans(size: 17, weight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Shop profile', style: DNText.sans(size: 15, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final e in [...done, ...todo])
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(children: [
                    Icon(e.$1 ? Icons.check_circle_outline : Icons.add, size: 16, color: e.$1 ? DN.em : DN.saf),
                    const SizedBox(width: 7),
                    Expanded(child: Text(e.$2, style: DNText.small)),
                  ]),
                ),
            ]),
          ),
        ]);
      }),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.color, this.bg, this.title, this.text, this.onTap);
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DNCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBox(icon, color: color, background: bg, size: 44),
        const SizedBox(height: 12),
        Text(title, style: DNText.sans(size: 15, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.small),
      ]),
    );
  }
}

// ── My shop (edit) tab ───────────────────────────────────────────────

class _ShopForm extends StatelessWidget {
  const _ShopForm({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, wide ? 28 : 12, 20, 24),
            child: DNPage(
              maxWidth: 720,
              child: Form(
                key: c.formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Obx(() => Text(c.record.value == null ? 'Set up your shop' : 'Edit shop', style: DNText.serif(size: 28)))),
                    Obx(() => c.record.value == null ? const SizedBox() : StatusPill(c.record.value!.status)),
                    if (!wide) ...[const SizedBox(width: 10), const ThemeToggle()],
                  ]),
                  const SizedBox(height: 4),
                  Text('This is what customers see on your profile.', style: DNText.body),
                  const SizedBox(height: 18),
                  Text('Profile picture', style: DNText.label),
                  const SizedBox(height: 10),
                  Obx(() => Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final a in AvatarConfig.items)
                          Semantics(
                            button: true,
                            selected: c.avatar.value == a,
                            label: 'Choose picture',
                            child: GestureDetector(
                              onTap: () => c.avatar.value = a,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(width: 3, color: c.avatar.value == a ? DN.em : Colors.transparent),
                                  ),
                                  child: DarziAvatar(a, size: 50),
                                ),
                              ),
                            ),
                          ),
                      ])),
                  const SizedBox(height: 18),
                  DNField(
                    label: 'Shop name',
                    controller: c.name,
                    icon: Icons.storefront_outlined,
                    hint: 'Usman Gents Tailor',
                    validator: c.validateName,
                  ),
                  const SizedBox(height: 14),
                  DNField(
                    label: 'WhatsApp number',
                    controller: c.phone,
                    icon: Icons.call_outlined,
                    hint: '0345 1122334',
                    keyboardType: TextInputType.phone,
                    validator: c.validatePhone,
                  ),
                  const SizedBox(height: 14),
                  DNField(
                    label: 'Address',
                    controller: c.address,
                    icon: Icons.place_outlined,
                    hint: 'Shop 12, Liberty Market, Gulberg III',
                    validator: c.validateAddress,
                  ),
                  const SizedBox(height: 14),
                  _LocationCard(c: c),
                  Obx(() => DNSection('Services', action: '${c.services.length} added')),
                  Obx(() => Column(children: [
                        for (var i = 0; i < c.services.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: DNCard(
                              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                              child: Row(children: [
                                IconBox(Icons.content_cut, color: DN.em, background: DN.emSoft, size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(c.services[i].name, style: DNText.sans(size: 14.5, weight: FontWeight.w700)),
                                    if (c.services[i].description.isNotEmpty)
                                      Text(c.services[i].description,
                                          maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.small),
                                  ]),
                                ),
                                IconButton(
                                  tooltip: 'Remove ${c.services[i].name}',
                                  onPressed: () => c.removeService(i),
                                  icon: Icon(Icons.delete_outline, color: DN.faint),
                                ),
                              ]),
                            ),
                          ),
                      ])),
                  _AddService(c: c),
                  if (wide) ...[
                    const SizedBox(height: 24),
                    _SaveButton(c: c),
                  ],
                ]),
              ),
            ),
          ),
        ),
        if (!wide)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: BoxDecoration(color: DN.surface, border: Border(top: BorderSide(color: DN.line))),
            child: _SaveButton(c: c),
          ),
      ]),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() => DNButton(
          label: c.record.value == null ? 'Submit for review' : 'Save changes',
          icon: Icons.check,
          expand: true,
          loading: c.saving.value,
          onPressed: c.save,
        ));
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.c});
  final DarziShopController c;

  Future<void> _editByHand() async {
    final lat = TextEditingController(text: c.lat.text);
    final lon = TextEditingController(text: c.lon.text);
    final key = GlobalKey<FormState>();
    await Get.dialog(AlertDialog(
      backgroundColor: DN.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text('Enter location', style: DNText.serif(size: 22)),
      content: SizedBox(
        width: 380,
        child: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Copy the numbers from Google Maps: press and hold your shop, then copy.', style: DNText.small),
            const SizedBox(height: 14),
            DNField(label: 'Latitude', controller: lat, hint: '31.510240', validator: c.validateCoord,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 12),
            DNField(label: 'Longitude', controller: lon, hint: '74.344120', validator: c.validateCoord,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: Get.back, child: Text('Cancel', style: DNText.sans(size: 14, weight: FontWeight.w600, color: DN.muted))),
        DNButton(
          label: 'Use these',
          height: 44,
          onPressed: () {
            if (key.currentState?.validate() ?? false) {
              c.lat.text = lat.text.trim();
              c.lon.text = lon.text.trim();
              Get.back();
            }
          },
        ),
      ],
    ));
    lat.dispose();
    lon.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DNCard(
      padding: const EdgeInsets.all(12),
      child: Obx(() {
        c.tick.value;
        final has = (double.tryParse(c.lat.text) ?? 0) > 0;
        return Row(children: [
          Container(
            width: 84,
            height: 72,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
            child: Stack(children: [
              Positioned.fill(
                child: NearbyMap(
                  center: has ? Cordinates.latLng(double.parse(c.lat.text), double.tryParse(c.lon.text) ?? 0) : null,
                  darzis: const [],
                  onTapDarzi: _noop,
                  showRings: false,
                  interactive: false,
                  radiusMeters: 350,
                ),
              ),
              Center(child: Icon(Icons.place, color: has ? DN.em : DN.faint, size: 30)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(has ? c.areaName : 'Shop location not set', style: DNText.sans(size: 14.5, weight: FontWeight.w700)),
              Text(has ? '${c.lat.text}, ${c.lon.text}' : 'Needed so customers nearby find you', style: DNText.small),
              const SizedBox(height: 6),
              Wrap(spacing: 4, children: [
                TextButton.icon(
                  onPressed: c.locating.value ? null : c.useMyLocation,
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6), minimumSize: const Size(0, 36)),
                  icon: c.locating.value
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.my_location, size: 17, color: DN.em),
                  label: Text('Use my current location', style: DNText.sans(size: 13, weight: FontWeight.w700, color: DN.em)),
                ),
                TextButton(
                  onPressed: _editByHand,
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6), minimumSize: const Size(0, 36)),
                  child: Text('Enter by hand', style: DNText.sans(size: 13, weight: FontWeight.w600, color: DN.muted)),
                ),
              ]),
            ]),
          ),
        ]);
      }),
    );
  }
}

void _noop(DarziInfo _) {}

class _AddService extends StatelessWidget {
  const _AddService({required this.c});
  final DarziShopController c;

  Future<void> _open() async {
    final key = GlobalKey<FormState>();
    final name = TextEditingController();
    final desc = TextEditingController();
    void submit() {
      if (key.currentState?.validate() ?? false) {
        c.addService(name.text, desc.text);
        Get.back();
      }
    }

    await Get.dialog(AlertDialog(
      backgroundColor: DN.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text('Add a service', style: DNText.serif(size: 22)),
      content: SizedBox(
        width: 400,
        child: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DNField(
              label: 'Service name',
              controller: name,
              hint: 'Shalwar Kameez',
              textInputAction: TextInputAction.next,
              validator: (v) => Fullname(v ?? '').isValid == null ? null : 'Use letters and spaces only',
            ),
            const SizedBox(height: 12),
            DNField(label: 'Short description (optional)', controller: desc, hint: 'Gents, 2-day delivery', onSubmitted: (_) => submit()),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: Get.back, child: Text('Cancel', style: DNText.sans(size: 14, weight: FontWeight.w600, color: DN.muted))),
        DNButton(label: 'Add service', icon: Icons.add, height: 44, onPressed: submit),
      ],
    ));
    name.dispose();
    desc.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: _open,
        child: CustomPaint(
          painter: _DashedBorder(),
          child: SizedBox(
            height: 52,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add, color: DN.em, size: 20),
              const SizedBox(width: 8),
              Text('Add a service', style: DNText.sans(size: 14.5, weight: FontWeight.w700, color: DN.em)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DN.pick(const Color(0xFFA7D8C2), const Color(0xFF2F6B55))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(15)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Account tab ──────────────────────────────────────────────────────

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    return Obx(() {
      profileTick.value;
      c.tick.value;
      final r = c.record.value;
      final user = server.login.logedInUser;
      final shopName = c.name.text.trim().isNotEmpty ? c.name.text.trim() : (r?.info.fullname.value ?? 'Your shop');
      final phone = c.phone.text.trim();
      final hasPlace = (double.tryParse(c.lat.text) ?? 0) > 0;
      final names = c.services.map((s) => s.name).where((n) => n.isNotEmpty).toList();
      final (statusText, statusIcon, statusFg, statusBg) = r == null
          ? ('Not sent yet', Icons.edit_note, DN.muted, DN.sand)
          : r.isApproved
              ? ('Live', Icons.check_circle_outline, DN.emText, DN.emSoft)
              : r.isRejected
                  ? ('Hidden', Icons.block, DN.rose, DN.roseSoft)
                  : ('Pending review', Icons.schedule, DN.safText, DN.safSoft);
      void edit() => c.tab.value = 1;

      final header = ProfileHeader(
        title: 'Shop profile',
        avatar: DarziAvatar(c.avatar.value, size: 96),
        onAvatarTap: edit,
        name: shopName,
        subtitle: [c.email, phone].where((t) => t.isNotEmpty).join(' · '),
        actions: [
          DNIconButton(icon: Icons.edit_outlined, tooltip: 'Edit shop', onDark: true, onPressed: edit),
          if (!wide) const ThemeToggle(onDark: true),
        ],
        pills: [
          ProfilePill(statusText, icon: statusIcon, fg: statusFg, bg: statusBg),
          ProfilePill('Darzi', icon: Icons.content_cut, fg: DN.safText, bg: DN.safSoft),
          if (hasPlace)
            ProfilePill(c.areaName,
                icon: Icons.place_outlined, fg: DN.pick(const Color(0xFF1D4ED8), const Color(0xFF93C5FD)), bg: DN.blueSoft),
        ],
        stats: [
          ProfileStat('${c.services.length}', 'Services'),
          ProfileStat('${(c.strength * 100).round()}%', 'Profile'),
          ProfileStat(monthYear(r?.createdAt ?? user?.metadata.creationTime), 'Joined'),
        ],
      );

      return ProfilePage(header: header, children: [
        const SizedBox(height: 16),
        DNCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            IconBox(r == null ? Icons.storefront_outlined : Icons.visibility_outlined,
                color: Colors.white, background: DN.emDeep, size: 44),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r == null ? 'Set up your shop' : 'Your public page', style: DNText.sans(size: 15, weight: FontWeight.w700)),
                Text(r == null ? 'Add details so customers can find you' : 'See exactly what customers see',
                    style: DNText.sans(size: 12.5, color: DN.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            DNButton(label: r == null ? 'Start' : 'View', height: 40, onPressed: r == null ? edit : c.preview),
          ]),
        ),
        ProfileGroup('Shop', children: [
          ProfileItem(
            icon: Icons.storefront_outlined,
            color: DN.em,
            bg: DN.emSoft,
            title: 'Shop details',
            subtitle: c.address.text.trim().isEmpty ? 'Name, phone, address' : c.address.text.trim(),
            onTap: edit,
          ),
          ProfileItem(
            icon: Icons.content_cut,
            color: DN.saf,
            bg: DN.safSoft,
            title: 'Services',
            subtitle: names.isEmpty
                ? 'No services yet'
                : names.length <= 3
                    ? names.join(', ')
                    : '${names.take(3).join(', ')} +${names.length - 3}',
            onTap: edit,
          ),
          ProfileItem(
            icon: Icons.place_outlined,
            color: DN.blue,
            bg: DN.blueSoft,
            title: 'Shop location',
            subtitle: hasPlace ? '${c.lat.text.trim()}, ${c.lon.text.trim()} · ${c.areaName}' : 'Not set yet',
            onTap: edit,
          ),
          ProfileItem(
            icon: Icons.chat_bubble_outline,
            color: DN.wa,
            bg: DN.pick(const Color(0xFFE7F8EE), const Color(0xFF0F2E1C)),
            title: 'WhatsApp',
            subtitle: phone.isEmpty ? 'Not added yet' : phone,
            onTap: edit,
          ),
        ]),
        ProfileGroup('Settings', children: const [DarkModeItem(), PasswordItem()]),
        SignOutButton(onPressed: c.signOut),
      ]);
    });
  }
}
