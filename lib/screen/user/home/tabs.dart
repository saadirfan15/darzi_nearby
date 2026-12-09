import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:url_launcher/url_launcher.dart';

void openWhatsApp(DarziInfo d) =>
    launchUrl(Uri.parse('https://wa.me/${d.phoneNo.toWhatsAppFormat.replaceAll('+', '')}'),
        mode: LaunchMode.externalApplication);

// ── Darzi card ───────────────────────────────────────────────────────

class DarziCard extends StatelessWidget {
  const DarziCard({super.key, required this.data, required this.onTap});
  final DarziInfoWithDistance data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = data.darziInfo;
    String area;
    try {
      area = SearchArea().nearestArea(d.cordinates).pakistanArea.name;
    } catch (_) {
      area = 'Lahore';
    }
    final services = d.services.map((s) => s.serviceName.value).where((s) => s.isNotEmpty).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DNCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(children: [
          DarziAvatar(d.userImgUrl.value, size: 58),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.fullname.value,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 15.5, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.place_outlined, size: 15, color: DN.muted),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(area, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.small),
                ),
                if (data.isValidDistance) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: DN.emSoft, borderRadius: BorderRadius.circular(8)),
                    child: Text(formatDistance(data.distance),
                        style: DNText.sans(size: 12, weight: FontWeight.w700, color: DN.emText)),
                  ),
                ],
              ]),
              if (services.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final s in services.take(2)) DNTag(s),
                  if (services.length > 2) DNTag('+${services.length - 2}'),
                ]),
              ],
            ]),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: 'Chat on WhatsApp',
            child: Material(
              color: DN.wa,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => openWhatsApp(d),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 21),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Home tab ─────────────────────────────────────────────────────────

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.c});
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    final header = _Header(c: c, wide: wide);
    final mapCard = _MapCard(c: c, height: wide ? 460 : 190);
    final chips = Obx(() => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (var i = 0; i < HomeController.filters.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: DNChip(
                  label: HomeController.filters[i].label,
                  selected: c.selectedFilter.value == i,
                  onTap: () => c.selectedFilter.value = i,
                ),
              ),
          ]),
        ));
    final list = _DarziList(c: c);

    if (wide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
        child: DNPage(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header,
            const SizedBox(height: 24),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 6,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  chips,
                  _ListTitle(c: c),
                  list,
                ]),
              ),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: mapCard),
            ]),
          ]),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          header,
          const SizedBox(height: 16),
          mapCard,
          const SizedBox(height: 16),
          chips,
          _ListTitle(c: c),
          list,
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.c, required this.wide});
  final HomeController c;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final location = InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => c.tab.value = 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your location', style: DNText.sans(size: 12.5, color: DN.muted)),
          const SizedBox(height: 2),
          Obx(() => Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.place_outlined, size: 19, color: DN.em),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(c.locationLabel,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 16, weight: FontWeight.w700)),
                ),
                Icon(Icons.keyboard_arrow_down, size: 20, color: DN.ink),
              ])),
        ]),
      ),
    );

    final search = Row(children: [
      Expanded(
        child: TextField(
          controller: c.searchText,
          onSubmitted: c.searchByName,
          textInputAction: TextInputAction.search,
          style: DNText.sans(size: 15.5),
          decoration: InputDecoration(
            hintText: 'Search darzi by name',
            hintStyle: DNText.sans(size: 15.5, color: DN.faint),
            prefixIcon: Icon(Icons.search, size: 21, color: DN.faint),
            filled: true,
            fillColor: DN.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: DN.line, width: 1.5)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: DN.em, width: 2)),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Tooltip(
        message: 'Use my location',
        child: Material(
          color: DN.emDeep,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: c.showCurrentLocation,
            child: const SizedBox(width: 54, height: 54, child: Icon(Icons.my_location, color: Colors.white)),
          ),
        ),
      ),
    ]);

    final title = Text.rich(TextSpan(style: DNText.serif(size: wide ? 40 : 29), children: [
      const TextSpan(text: 'Find a '),
      TextSpan(text: 'darzi', style: DNText.serif(size: wide ? 40 : 29, color: DN.em)),
      TextSpan(text: wide ? ' near you' : '\nnear you'),
    ]));

    if (wide) {
      return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            location,
            const SizedBox(height: 10),
            title,
          ]),
        ),
        const SizedBox(width: 24),
        SizedBox(width: 440, child: search),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: location),
        const SizedBox(width: 10),
        _AccountButton(c: c),
        const SizedBox(width: 10),
        const ThemeToggle(),
      ]),
      const SizedBox(height: 14),
      title,
      const SizedBox(height: 16),
      search,
    ]);
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton({required this.c});
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    final email = server.login.logedInUser?.email ?? '';
    return Tooltip(
      message: 'Account',
      child: Material(
        color: DN.safSoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => c.tab.value = 3,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: email.isEmpty
                  ? Icon(Icons.person_outline, color: DN.safText)
                  : Text(email[0].toUpperCase(),
                      style: DNText.sans(size: 17, weight: FontWeight.w800, color: DN.safText)),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({required this.c, required this.height});
  final HomeController c;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DN.line),
      ),
      child: Obx(() {
        final items = c.filteredDarzis;
        final center = c.mapCenter;
        final max = HomeController.filters[c.selectedFilter.value].maxMeters;
        final count = items.where((d) => d.isValidDistance).length;
        final full = height == double.infinity;
        final noCenter = center == null || c.byName.value;
        final chip = DN.pick(const Color(0xF2FFFFFF), const Color(0xF2131D19));
        return Stack(children: [
          Positioned.fill(
            child: NearbyMap(
              center: c.byName.value ? null : center,
              darzis: items,
              onTapDarzi: c.openProfile,
              pinSize: full ? 46 : 38,
              // The small card is short, so zoom in on the 1 km ring.
              radiusMeters: full ? 2300 : 1300,
              interactive: full,
              showControls: full,
            ),
          ),
          if (!full)
            // Preview only: a tap opens the full map tab.
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: () => c.tab.value = 2),
              ),
            ),
          Positioned(
            left: 12,
            bottom: 12,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: chip, borderRadius: BorderRadius.circular(12), boxShadow: DN.shadow),
                child: Row(children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: DN.em, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(
                      noCenter
                          ? '${items.length} darzi in Lahore'
                          : '$count darzi within ${max == null ? '2.5' : (max / 1000).toStringAsFixed(0)} km',
                      style: DNText.sans(size: 13, weight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: noCenter
                ? DNButton(label: 'Use my location', icon: Icons.my_location, height: 40, onPressed: c.showCurrentLocation)
                : full
                    ? const SizedBox()
                    : DNButton(label: 'Open map', icon: Icons.map_outlined, height: 38, onPressed: () => c.tab.value = 2),
          ),
        ]);
      }),
    );
  }
}

class _ListTitle extends StatelessWidget {
  const _ListTitle({required this.c});
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() => DNSection(
          c.byName.value ? 'Darzi in Lahore' : 'Nearby darzi',
          action: c.byName.value ? 'Show nearby' : 'See all',
          onAction: c.byName.value ? c.showCurrentLocation : () => c.searchByName(''),
        ));
  }
}

class _DarziList extends StatelessWidget {
  const _DarziList({required this.c});
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (c.state.value) {
        case ScreenState.loading:
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        case ScreenState.error:
          return _Empty(
            icon: Icons.wifi_off,
            title: 'Could not load darzi',
            text: 'Check your internet and try again.',
            action: DNButton(label: 'Try again', icon: Icons.refresh, height: 44, onPressed: () => c.updateSearch()),
          );
        case ScreenState.completed:
          final items = c.filteredDarzis;
          if (items.isEmpty) {
            return _Empty(
              icon: Icons.content_cut,
              title: 'No darzi here yet',
              text: c.byName.value
                  ? 'Try a different name.'
                  : 'Try a bigger distance, another area, or see all darzi in Lahore.',
              action: c.byName.value
                  ? null
                  : DNButton(label: 'See all darzi', height: 44, kind: DNButtonKind.soft, onPressed: () => c.searchByName('')),
            );
          }
          return Column(children: [
            for (final d in items) DarziCard(data: d, onTap: () => c.openProfile(d.darziInfo)),
          ]);
      }
    });
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.text, this.action});
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(children: [
        IconBox(icon, color: DN.em, background: DN.emSoft, size: 56),
        const SizedBox(height: 14),
        Text(title, style: DNText.title),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: DNText.body),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ]),
    );
  }
}

// ── Search area tab ──────────────────────────────────────────────────

class AreaSearchView extends StatefulWidget {
  const AreaSearchView({super.key, required this.onPick, required this.onUseLocation, this.showToggle = false});
  final ValueChanged<PakistanAreaWithDistance> onPick;
  final VoidCallback onUseLocation;
  final bool showToggle;

  @override
  State<AreaSearchView> createState() => _AreaSearchViewState();
}

class _AreaSearchViewState extends State<AreaSearchView> {
  final s = Get.find<MySearchController>();

  @override
  void initState() {
    super.initState();
    // Filling the list while widgets are still building trips Obx.
    WidgetsBinding.instance.addPostFrameCallback((_) => s.search(''));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: DNPage(
        maxWidth: 720,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text('Choose an area', style: DNText.serif(size: 28))),
              if (widget.showToggle) const ThemeToggle(),
            ]),
            const SizedBox(height: 6),
            Text('See darzi around any part of Lahore.', style: DNText.body),
            const SizedBox(height: 16),
            TextField(
              autofocus: false,
              onChanged: s.search,
              style: DNText.sans(size: 15.5),
              decoration: InputDecoration(
                hintText: 'Search area, e.g. Johar Town',
                hintStyle: DNText.sans(size: 15.5, color: DN.faint),
                prefixIcon: Icon(Icons.search, color: DN.faint),
                filled: true,
                fillColor: DN.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: DN.line, width: 1.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: DN.em, width: 2)),
              ),
            ),
            const SizedBox(height: 12),
            DNCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: widget.onUseLocation,
              child: Row(children: [
                IconBox(Icons.my_location, color: DN.blue, background: DN.blueSoft, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Use my current location', style: DNText.sans(size: 15, weight: FontWeight.w700)),
                    Text('Find darzi closest to you', style: DNText.small),
                  ]),
                ),
                Icon(Icons.chevron_right, color: DN.faint),
              ]),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() => ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24, top: 8),
                    itemCount: s.pakistanAreas.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final a = s.pakistanAreas[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        leading: Icon(Icons.place_outlined, color: DN.em),
                        title: Text(a.pakistanArea.name, style: DNText.sans(size: 15, weight: FontWeight.w600)),
                        trailing: a.isValidDistance ? Text(a.toKm, style: DNText.small) : null,
                        onTap: () => widget.onPick(a),
                      );
                    },
                  )),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Map tab ──────────────────────────────────────────────────────────

class MapTab extends StatelessWidget {
  const MapTab({super.key, required this.c});
  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('Darzi map', style: DNText.serif(size: 28))),
            Obx(() => Text(c.locationLabel, style: DNText.small)),
            if (!DN.wide(context)) ...[const SizedBox(width: 12), const ThemeToggle()],
          ]),
          const SizedBox(height: 4),
          Text('Tap a picture to open the shop. Rings show 1 km and 2 km.', style: DNText.body),
          const SizedBox(height: 14),
          Expanded(child: _MapCard(c: c, height: double.infinity)),
        ]),
      ),
    );
  }
}

// ── Account tab ──────────────────────────────────────────────────────

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HomeController>();
    final wide = DN.wide(context);
    return Obx(() {
      profileTick.value;
      final user = server.login.logedInUser;
      final display = user?.displayName ?? '';
      final name = display.isNotEmpty ? display : (user?.email?.split('@').first ?? 'Guest');
      final near = c.darizs.where((d) => d.isValidDistance).toList();
      final closest = near.isEmpty ? '—' : formatDistance(near.map((d) => d.distance).reduce(min));
      final area = c.byName.value ? null : c.location.value?.pakistanArea.name;
      final located = Location.position != null;

      final header = ProfileHeader(
        title: user == null ? 'Welcome' : 'My profile',
        avatar: user == null
            ? Container(color: DN.emSoft, child: Icon(Icons.person_outline, size: 44, color: DN.em))
            : userAvatar(user.photoURL, name, colors: const [Color(0xFFDBEAFE), Color(0xFFBFDBFE)], fg: const Color(0xFF1D4ED8)),
        onAvatarTap: user == null ? null : changeAccountPicture,
        name: user == null ? 'Guest' : name,
        subtitle: user?.email ?? 'Browsing without an account',
        actions: [
          if (user != null) DNIconButton(icon: Icons.edit_outlined, tooltip: 'Edit name', onDark: true, onPressed: editAccountName),
          if (!wide) const ThemeToggle(onDark: true),
        ],
        pills: [
          ProfilePill(user == null ? 'Guest' : 'Customer',
              icon: Icons.search, fg: DN.pick(const Color(0xFF1D4ED8), const Color(0xFF93C5FD)), bg: DN.blueSoft),
          if (area != null) ProfilePill(area, icon: Icons.place_outlined, fg: DN.emText, bg: DN.emSoft),
        ],
        stats: [
          ProfileStat('${near.length}', 'Darzi nearby'),
          ProfileStat(closest, 'Closest'),
          ProfileStat(user == null ? '—' : monthYear(user.metadata.creationTime), 'Joined'),
        ],
      );

      void location() {
        if (located) {
          showDNMessage('Location is on. You can turn it off in your phone or browser settings.', isError: false);
        } else {
          c.showCurrentLocation();
        }
      }

      return ProfilePage(header: header, children: [
        if (user == null) ...[
          const SizedBox(height: 16),
          DNCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Sign in to Darzi Nearby', style: DNText.title),
              const SizedBox(height: 4),
              Text('You can browse without an account. Sign in to save your name and picture.', style: DNText.body),
              const SizedBox(height: 14),
              DNButton(label: 'Sign in or create account', expand: true, onPressed: () => MyApp.routes.login.toNamed()),
            ]),
          ),
        ] else
          ProfileGroup('Account', children: [
            ProfileItem(
              icon: Icons.person_outline,
              color: DN.blue,
              bg: DN.blueSoft,
              title: 'Personal details',
              subtitle: display.isEmpty ? 'Add your name' : display,
              onTap: editAccountName,
            ),
            ProfileItem(
              icon: Icons.place_outlined,
              color: DN.em,
              bg: DN.emSoft,
              title: 'My area',
              subtitle: c.locationLabel,
              onTap: () => c.tab.value = 1,
            ),
            const PasswordItem(),
          ]),
        ProfileGroup('Preferences', children: [
          const DarkModeItem(),
          ProfileItem(
            icon: Icons.my_location,
            color: DN.em,
            bg: DN.emSoft,
            title: 'Location access',
            subtitle: located ? 'On, finding darzi near you' : 'Off, tap to find darzi near you',
            onTap: location,
            trailing: Switch(value: located, onChanged: (_) => location(), activeTrackColor: DN.em),
          ),
          if (user == null)
            ProfileItem(
              icon: Icons.place_outlined,
              color: DN.blue,
              bg: DN.blueSoft,
              title: 'My area',
              subtitle: c.locationLabel,
              onTap: () => c.tab.value = 1,
            ),
          ProfileItem(
            icon: Icons.info_outline,
            color: DN.saf,
            bg: DN.safSoft,
            title: 'About Darzi Nearby',
            subtitle: 'Find tailors near you in Lahore',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Darzi Nearby',
              applicationVersion: '1.0',
              applicationIcon: const LogoBadge(size: 48),
              children: [Text('Find a trusted darzi near you in Lahore and message them on WhatsApp.', style: DNText.body)],
            ),
          ),
        ]),
        const SizedBox(height: 16),
        DNCard(
          color: DN.safSoft,
          onTap: () => user == null ? MyApp.routes.darziJoin.toNamed() : Session.goHome(),
          child: Row(children: [
            IconBox(Icons.content_cut, color: DN.saf, background: DN.surface, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Are you a darzi?',
                    style: DNText.sans(
                        size: 15.5, weight: FontWeight.w700, color: DN.pick(const Color(0xFF78350F), const Color(0xFFFCD34D)))),
                Text('List your shop and get customers nearby.', style: DNText.sans(size: 13, color: DN.safText)),
              ]),
            ),
            Icon(Icons.arrow_forward, color: DN.saf),
          ]),
        ),
        if (user != null) const SignOutButton(onPressed: Session.signOut),
        const SizedBox(height: 14),
        Center(child: Text('Darzi Nearby · version 1.0', style: DNText.sans(size: 12, color: DN.faint))),
      ]);
    });
  }
}
