import 'package:darzi_nearby/darzi_nearby.dart';

class DarziShopScreen extends StatelessWidget {
  const DarziShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DarziShopController>();
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(c: c),
              Expanded(
                child: Obx(() {
                  if (c.loading.value) {
                    return const Center(
                        child: CircularProgressIndicator(color: GlassColors.blue));
                  }
                  if (c.loadError.value.isNotEmpty) {
                    return Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('Could not load your shop', style: GlassText.h2),
                        const SizedBox(height: 6),
                        Text(c.loadError.value, style: GlassText.body),
                        const SizedBox(height: 16),
                        GradientButton(
                            label: 'Try again', icon: Icons.refresh, onPressed: c.load),
                      ]),
                    );
                  }
                  return LayoutBuilder(builder: (context, box) {
                    final wide = box.maxWidth >= 1040;
                    final pad = box.maxWidth < 600 ? 16.0 : 40.0;
                    final form = _ShopForm(c: c);
                    final side = _PreviewPanel(c: c);
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(pad, 24, pad, 40),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1240),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _StatusBanner(c: c),
                              const SizedBox(height: 20),
                              if (wide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: form),
                                    const SizedBox(width: 24),
                                    SizedBox(width: 380, child: side),
                                  ],
                                )
                              else ...[
                                form,
                                const SizedBox(height: 20),
                                side,
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: narrow ? 16 : 40),
      decoration: const BoxDecoration(
        color: Color(0x99070B16),
        border: Border(bottom: BorderSide(color: GlassColors.stroke)),
      ),
      child: Row(children: [
        const LogoBadge(size: 40),
        const SizedBox(width: 12),
        Text('My shop', style: GlassText.style(size: 17, weight: FontWeight.w800)),
        const Spacer(),
        if (!narrow) ...[
          Text(c.email, style: GlassText.small),
          const SizedBox(width: 14),
        ],
        SoftButton(
          icon: Icons.logout,
          label: narrow ? null : 'Sign out',
          tooltip: 'Sign out',
          onPressed: c.signOut,
        ),
      ]),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final r = c.record.value;
      final (color, icon, title, text) = r == null
          ? (
              GlassColors.blue,
              Icons.storefront_outlined,
              'Set up your shop',
              'Fill in your details and save. Our team will review your shop before customers can see it.'
            )
          : r.isApproved
              ? (
                  GlassColors.green,
                  Icons.check_circle_outline,
                  'Your shop is live',
                  'Customers nearby can find you and message you on WhatsApp.'
                )
              : r.isRejected
                  ? (
                      GlassColors.rose,
                      Icons.block,
                      'Your shop is not visible',
                      'Our team hid your shop. Check your details and contact support if you think this is a mistake.'
                    )
                  : (
                      GlassColors.gold,
                      Icons.hourglass_top,
                      'Waiting for approval',
                      'Your shop will appear for customers once our team approves it. You can keep editing meanwhile.'
                    );
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            color.withValues(alpha: 0.16),
            color.withValues(alpha: 0.04),
          ]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(children: [
          IconBox(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GlassText.style(size: 16, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(text, style: GlassText.small),
            ]),
          ),
          if (r != null && MediaQuery.sizeOf(context).width >= 700) ...[
            const SizedBox(width: 12),
            StatusPill(r.status),
          ],
        ]),
      );
    });
  }
}

class _ShopForm extends StatelessWidget {
  const _ShopForm({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(26),
      child: Form(
        key: c.formKey,
        child: LayoutBuilder(builder: (context, box) {
          final two = box.maxWidth >= 560;
          Widget pair(Widget a, Widget b) => two
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: a),
                  const SizedBox(width: 18),
                  Expanded(child: b),
                ])
              : Column(children: [a, const SizedBox(height: 16), b]);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Shop details', style: GlassText.h2),
              const SizedBox(height: 4),
              Text('This is what customers see on your profile.', style: GlassText.small),
              const SizedBox(height: 22),
              pair(
                GlassField(
                  label: 'Shop name',
                  controller: c.name,
                  icon: Icons.storefront_outlined,
                  hint: 'Usman Gents Tailor',
                  validator: c.validateName,
                ),
                GlassField(
                  label: 'WhatsApp number',
                  controller: c.phone,
                  icon: Icons.phone_outlined,
                  hint: '0345 1122334',
                  keyboardType: TextInputType.phone,
                  validator: c.validatePhone,
                ),
              ),
              const SizedBox(height: 16),
              GlassField(
                label: 'Address',
                controller: c.address,
                icon: Icons.place_outlined,
                hint: 'Shop 12, Liberty Market, Gulberg III, Lahore',
                validator: c.validateAddress,
              ),
              const SizedBox(height: 22),
              Text('Shop location', style: GlassText.label),
              const SizedBox(height: 4),
              Text('Stand at your shop and tap "Use my location", or type the numbers from Google Maps.',
                  style: GlassText.style(size: 12.5, color: GlassColors.faint)),
              const SizedBox(height: 10),
              pair(
                GlassField(
                  label: 'Latitude',
                  controller: c.lat,
                  hint: '31.510240',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: c.validateCoord,
                ),
                GlassField(
                  label: 'Longitude',
                  controller: c.lon,
                  hint: '74.344120',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: c.validateCoord,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Obx(() => SoftButton(
                      icon: Icons.my_location,
                      label: 'Use my location',
                      tone: GlassColors.blueText,
                      height: 44,
                      loading: c.locating.value,
                      onPressed: c.useMyLocation,
                    )),
              ),
              const SizedBox(height: 26),
              Row(children: [
                Expanded(child: Text('Services', style: GlassText.h2)),
                Obx(() => Text('${c.services.length} added', style: GlassText.small)),
              ]),
              const SizedBox(height: 12),
              Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < c.services.length; i++)
                        _ServiceRow(
                          s: c.services[i],
                          onRemove: () => c.removeService(i),
                        ),
                    ],
                  )),
              _AddServiceButton(c: c),
            ],
          );
        }),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.s, required this.onRemove});
  final ServiceDraft s;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0x8C0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GlassColors.stroke),
      ),
      child: Row(children: [
        const IconBox(Icons.content_cut, color: GlassColors.blue, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: GlassText.style(size: 14.5, weight: FontWeight.w700)),
            if (s.description.isNotEmpty)
              Text(s.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GlassText.style(size: 12.5, color: GlassColors.muted)),
          ]),
        ),
        IconButton(
          tooltip: 'Remove ${s.name}',
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline, color: GlassColors.faint, size: 20),
        ),
      ]),
    );
  }
}

class _AddServiceButton extends StatelessWidget {
  const _AddServiceButton({required this.c});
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

    await Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GlassColors.strokeStrong),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Add a service', style: GlassText.h2),
                  const SizedBox(height: 18),
                  GlassField(
                    label: 'Service name',
                    controller: name,
                    hint: 'Shalwar Kameez',
                    textInputAction: TextInputAction.next,
                    validator: (v) => Fullname(v ?? '').isValid == null
                        ? null
                        : 'Use letters and spaces only',
                  ),
                  const SizedBox(height: 14),
                  GlassField(
                    label: 'Short description (optional)',
                    controller: desc,
                    hint: 'Gents, 2-day delivery',
                    onSubmitted: (_) => submit(),
                  ),
                  const SizedBox(height: 22),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel',
                          style: GlassText.style(
                              size: 14, weight: FontWeight.w600, color: GlassColors.muted)),
                    ),
                    const SizedBox(width: 8),
                    GradientButton(label: 'Add service', icon: Icons.add, height: 46, onPressed: submit),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    name.dispose();
    desc.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _open,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x8060A5FA)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.add, size: 20, color: GlassColors.blueText),
            const SizedBox(width: 8),
            Text('Add a service',
                style: GlassText.style(size: 14, weight: FontWeight.w700, color: GlassColors.blueText)),
          ]),
        ),
      ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({required this.c});
  final DarziShopController c;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Obx(() {
        c.tick.value; // rebuild while typing
        final shopName = c.name.text.trim().isEmpty ? 'Your shop name' : c.name.text.trim();
        final addr = c.address.text.trim().isEmpty ? 'Your address' : c.address.text.trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('CUSTOMER PREVIEW', style: GlassText.overline),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xB30F172A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: GlassColors.stroke),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  DarziAvatar(c.avatar.value, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(shopName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GlassText.style(size: 17, weight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.place_outlined, size: 15, color: GlassColors.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(addr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GlassText.style(size: 13, color: GlassColors.muted)),
                        ),
                      ]),
                    ]),
                  ),
                ]),
                if (c.services.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final s in c.services)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: GlassColors.soft(GlassColors.blue),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(s.name,
                            style: GlassText.style(
                                size: 12, weight: FontWeight.w600, color: GlassColors.blueText)),
                      ),
                  ]),
                ],
                const SizedBox(height: 16),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.chat_outlined, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('Chat on WhatsApp',
                        style: GlassText.style(size: 14, weight: FontWeight.w700, color: Colors.white)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 22),
            Text('Profile picture', style: GlassText.label),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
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
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            width: 2,
                            color: c.avatar.value == a ? GlassColors.blue : Colors.transparent,
                          ),
                        ),
                        child: DarziAvatar(a, size: 48),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 22),
            GradientButton(
              label: c.record.value == null ? 'Submit for review' : 'Save shop profile',
              icon: Icons.check,
              expand: true,
              height: 52,
              loading: c.saving.value,
              onPressed: c.save,
            ),
            const SizedBox(height: 10),
            Text(
              c.record.value == null
                  ? 'Your shop goes live after our team approves it.'
                  : 'Changes show on your profile straight away.',
              textAlign: TextAlign.center,
              style: GlassText.style(size: 12.5, color: GlassColors.muted),
            ),
          ],
        );
      }),
    );
  }
}
