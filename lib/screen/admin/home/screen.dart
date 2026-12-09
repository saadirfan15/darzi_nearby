import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:intl/intl.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AdminHomeController>();
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.slash): () => c.searchFocus.requestFocus()},
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 1100 ? _Desktop(c: c) : _Phone(c: c),
        ),
      ),
    );
  }
}

// ── Shared helpers ───────────────────────────────────────────────────

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

String _waitingFor(DateTime? d) {
  if (d == null) return 'No one is waiting';
  final diff = DateTime.now().difference(d);
  if (diff.inHours < 1) return 'Oldest waiting under an hour';
  if (diff.inHours < 24) return 'Oldest waiting ${diff.inHours} hour${diff.inHours == 1 ? '' : 's'}';
  return 'Oldest waiting ${diff.inDays} day${diff.inDays == 1 ? '' : 's'}';
}

Widget _searchField(AdminHomeController c, {String hint = 'Search name, email or area'}) {
  OutlineInputBorder b(Color col, [double w = 1.5]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: col, width: w));
  return TextField(
    controller: c.searchText,
    focusNode: c.searchFocus,
    onChanged: (v) => c.query.value = v,
    style: DNText.sans(size: 15),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: DNText.sans(size: 15, color: DN.faint),
      prefixIcon: Icon(Icons.search, size: 21, color: DN.faint),
      filled: true,
      fillColor: DN.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      enabledBorder: b(DN.line),
      focusedBorder: b(DN.em, 2),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    if (c.state.value == AdminScreenState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DNCard(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              IconBox(Icons.cloud_off_outlined, color: DN.rose, background: DN.roseSoft, size: 52),
              const SizedBox(height: 14),
              Text('Could not load shops', style: DNText.title),
              const SizedBox(height: 6),
              Text(c.error.value, textAlign: TextAlign.center, style: DNText.body),
              const SizedBox(height: 18),
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                DNButton(label: 'Try again', icon: Icons.refresh, height: 46, onPressed: c.load),
                DNButton(label: 'Sign out', icon: Icons.logout, height: 46, kind: DNButtonKind.ghost, onPressed: c.signOut),
              ]),
            ]),
          ),
        ),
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
            DarziStatus.pending => (Icons.task_alt, 'All caught up', 'New darzi sign-ups will appear here for review.'),
            DarziStatus.approved => (Icons.storefront_outlined, 'No live shops yet', 'Approve a pending shop to make it visible.'),
            _ => (Icons.block, 'Nothing hidden', 'Rejected shops will show here.'),
          };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
      child: Column(children: [
        IconBox(icon, color: DN.em, background: DN.emSoft, size: 56),
        const SizedBox(height: 14),
        Text(title, style: DNText.title),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: DNText.body),
      ]),
    );
  }
}

/// Approve / reject / hide / delete buttons for one shop.
List<Widget> _actions(AdminHomeController c, DarziRecord r, {required double height}) {
  final busy = c.busy.contains(r.info.uid);
  return [
    Tooltip(
      message: 'View profile',
      child: SizedBox(
        width: height,
        child: DNButton(label: '', icon: Icons.visibility_outlined, kind: DNButtonKind.ghost, height: height, onPressed: () => c.view(r)),
      ),
    ),
    if (r.isPending)
      DNButton(
        label: 'Reject',
        icon: Icons.close,
        kind: DNButtonKind.danger,
        height: height,
        onPressed: busy ? null : () => c.setStatus(r, DarziStatus.rejected),
      ),
    if (r.isApproved)
      DNButton(
        label: 'Hide',
        icon: Icons.visibility_off_outlined,
        kind: DNButtonKind.ghost,
        height: height,
        loading: busy,
        onPressed: () => c.setStatus(r, DarziStatus.rejected),
      ),
    if (!r.isApproved)
      DNButton(
        label: 'Approve',
        icon: Icons.check,
        height: height,
        loading: busy,
        onPressed: () => c.setStatus(r, DarziStatus.approved),
      ),
    if (!r.isPending)
      Tooltip(
        message: 'Delete shop',
        child: SizedBox(
          width: height,
          child: DNButton(label: '', icon: Icons.delete_outline, kind: DNButtonKind.danger, height: height, onPressed: busy ? null : () => c.delete(r)),
        ),
      ),
  ];
}

class _Bars extends StatelessWidget {
  const _Bars({required this.title, required this.subtitle, required this.data, required this.empty, required this.color});
  final String title;
  final String subtitle;
  final List<MapEntry<String, int>> data;
  final String empty;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final max = data.isEmpty ? 1 : data.first.value;
    return DNCard(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: DNText.title),
        const SizedBox(height: 2),
        Text(subtitle, style: DNText.small),
        const SizedBox(height: 16),
        if (data.isEmpty)
          Text(empty, style: DNText.small)
        else
          for (final e in data)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(
                    child: Text(e.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 14, weight: FontWeight.w700)),
                  ),
                  Text('${e.value} darzi', style: DNText.small),
                ]),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(value: e.value / max, minHeight: 7, color: color, backgroundColor: DN.sand),
                ),
              ]),
            ),
      ]),
    );
  }
}

// ── Phone layout ─────────────────────────────────────────────────────

class _Phone extends StatelessWidget {
  const _Phone({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = [
        DNNavItem(Icons.schedule, 'Requests', badge: c.count(DarziStatus.pending)),
        const DNNavItem(Icons.storefront_outlined, 'Shops'),
        const DNNavItem(Icons.bar_chart, 'Insights'),
        const DNNavItem(Icons.person_outline, 'Account'),
      ];
      final ready = c.state.value == AdminScreenState.completed;
      return Scaffold(
        body: SafeArea(
          bottom: false,
          // The account tab draws its own header under the status bar.
          top: !(ready && c.mobileTab.value == 3),
          child: !ready
              ? _Loading(c: c)
              : IndexedStack(index: c.mobileTab.value, children: [
                  _PhoneList(c: c, requests: true),
                  _PhoneList(c: c, requests: false),
                  _PhoneInsights(c: c),
                  _PhoneAccount(c: c),
                ]),
        ),
        bottomNavigationBar: DNBottomNav(
          items: items,
          index: c.mobileTab.value,
          onTap: (i) {
            c.mobileTab.value = i;
            if (i == 0) c.tab.value = DarziStatus.pending;
            if (i == 1 && c.tab.value == DarziStatus.pending) c.tab.value = DarziStatus.approved;
          },
        ),
      );
    });
  }
}

class _PhoneHeader extends StatelessWidget {
  const _PhoneHeader({required this.c, required this.title});
  final AdminHomeController c;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ADMIN', style: DNText.overline),
          const SizedBox(height: 2),
          Text(title, style: DNText.serif(size: 27)),
        ]),
      ),
      Tooltip(
        message: 'Account',
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => c.mobileTab.value = 3,
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [DN.safBright, Color(0xFFFBBF24)]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(c.adminName[0], style: DNText.sans(size: 17, weight: FontWeight.w800, color: const Color(0xFF3B2100))),
          ),
        ),
      ),
      const SizedBox(width: 10),
      const ThemeToggle(size: 46),
    ]);
  }
}

class _PhoneList extends StatelessWidget {
  const _PhoneList({required this.c, required this.requests});
  final AdminHomeController c;

  /// true: pending requests. false: live and hidden shops.
  final bool requests;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Each tab shows its own list without changing the other tab.
      final status = requests ? DarziStatus.pending : (c.tab.value == DarziStatus.pending ? DarziStatus.approved : c.tab.value);
      final q = c.query.value.trim().toLowerCase();
      final items = c.records.where((r) {
        if (r.status != status) return false;
        if (q.isEmpty) return true;
        return r.info.fullname.value.toLowerCase().contains(q) ||
            r.email.toLowerCase().contains(q) ||
            c.areaOf(r).toLowerCase().contains(q);
      }).toList();
      if (requests) items.sort((a, b) => (a.createdAt ?? DateTime(2000)).compareTo(b.createdAt ?? DateTime(2000)));

      Widget stat(String s, String label, Color dot) {
        final on = s == status;
        return Expanded(
          child: Semantics(
            button: true,
            selected: on,
            child: GestureDetector(
              onTap: () {
                if (s == DarziStatus.pending) {
                  c.mobileTab.value = 0;
                } else {
                  c.tab.value = s;
                  c.mobileTab.value = 1;
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: on ? DN.emDeep : DN.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: on ? DN.emDeep : DN.line, width: 1.5),
                  boxShadow: on ? const [BoxShadow(color: Color(0x66064E3B), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -12)] : null,
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${c.count(s)}', style: DNText.sans(size: 24, weight: FontWeight.w800, color: on ? Colors.white : DN.ink, height: 1.1)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: on ? Colors.white.withValues(alpha: 0.85) : DN.muted)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            _PhoneHeader(c: c, title: requests ? 'Shop requests' : 'All shops'),
            const SizedBox(height: 18),
            Row(children: [
              stat(DarziStatus.pending, 'Pending', const Color(0xFFFBBF24)),
              const SizedBox(width: 10),
              stat(DarziStatus.approved, 'Live', DN.em),
              const SizedBox(width: 10),
              stat(DarziStatus.rejected, 'Hidden', DN.rose),
            ]),
            const SizedBox(height: 14),
            _searchField(c),
            DNSection(
              switch (status) {
                DarziStatus.pending => 'Waiting for review',
                DarziStatus.approved => 'Live shops',
                _ => 'Hidden shops',
              },
              action: requests ? 'Oldest first' : 'Newest first',
            ),
            if (items.isEmpty) _Empty(tab: status, searching: q.isNotEmpty),
            for (final r in items) _PhoneCard(c: c, r: r),
          ],
        ),
      );
    });
  }
}

class _PhoneCard extends StatelessWidget {
  const _PhoneCard({required this.c, required this.r});
  final AdminHomeController c;
  final DarziRecord r;

  @override
  Widget build(BuildContext context) {
    final services = r.info.services.map((s) => s.serviceName.value).where((s) => s.isNotEmpty).toList();
    final acts = _actions(c, r, height: 46);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DNCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DarziAvatar(r.info.userImgUrl.value, size: 50),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.info.fullname.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 15.5, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Row(children: [
                  Icon(Icons.mail_outline, size: 14, color: DN.muted),
                  const SizedBox(width: 5),
                  Expanded(child: Text(r.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 12.5, color: DN.muted))),
                ]),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: DN.safSoft, borderRadius: BorderRadius.circular(8)),
              child: Text(timeAgo(r.createdAt), style: DNText.sans(size: 11.5, weight: FontWeight.w800, color: DN.safText)),
            ),
          ]),
          if (services.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final s in services.take(2)) DNTag(s),
              if (services.length > 2) DNTag('+${services.length - 2}'),
            ]),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 14, runSpacing: 6, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.place_outlined, size: 15, color: DN.muted),
              const SizedBox(width: 4),
              Text(c.areaOf(r), style: DNText.small),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.call_outlined, size: 15, color: DN.muted),
              const SizedBox(width: 4),
              Text(r.info.phoneNo.value, style: DNText.small),
            ]),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            acts.first,
            for (final a in acts.skip(1)) ...[
              const SizedBox(width: 8),
              a is Tooltip ? a : Expanded(child: a),
            ],
          ]),
        ]),
      ),
    );
  }
}

class _PhoneInsights extends StatelessWidget {
  const _PhoneInsights({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() => ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            _PhoneHeader(c: c, title: 'Insights'),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: _MiniStat(value: c.count(DarziStatus.approved), label: 'Live darzi', color: DN.em)),
              const SizedBox(width: 10),
              Expanded(child: _MiniStat(value: c.serviceCount, label: 'Live services', color: DN.blue)),
            ]),
            const SizedBox(height: 14),
            _Bars(title: 'Top services', subtitle: 'How many live darzi offer each', data: c.topServices, empty: 'Services appear once shops are live.', color: DN.em),
            const SizedBox(height: 14),
            _Bars(title: 'Darzi by area', subtitle: 'Nearest Lahore area to each live shop', data: c.byArea, empty: 'No live shops yet.', color: DN.saf),
          ],
        ));
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label, required this.color});
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DNCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: DNText.sans(size: 26, weight: FontWeight.w800, color: color)),
        Text(label, style: DNText.small),
      ]),
    );
  }
}

class _PhoneAccount extends StatelessWidget {
  const _PhoneAccount({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      profileTick.value;
      final user = server.login.logedInUser;
      final display = user?.displayName ?? '';
      final name = display.isNotEmpty ? display : c.adminName;
      final pending = c.count(DarziStatus.pending);

      // New shops per day for the last 7 days, from real sign-up dates.
      final now = DateTime.now();
      final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day).subtract(Duration(days: i))];
      final perDay = [
        for (final d in days)
          c.records.where((r) {
            final t = r.createdAt;
            return t != null && t.year == d.year && t.month == d.month && t.day == d.day;
          }).length,
      ];
      final week = perDay.fold<int>(0, (a, b) => a + b);
      final top = perDay.fold<int>(0, max);

      final header = ProfileHeader(
        title: 'Admin profile',
        avatar: userAvatar(user?.photoURL, name, colors: const [Color(0xFFF59E0B), Color(0xFFFBBF24)], fg: const Color(0xFF3B2100)),
        onAvatarTap: changeAccountPicture,
        name: name,
        subtitle: c.adminEmail,
        actions: [
          DNIconButton(icon: Icons.refresh, tooltip: 'Refresh', onDark: true, onPressed: c.load),
          const ThemeToggle(onDark: true),
        ],
        pills: [
          ProfilePill('Administrator',
              icon: Icons.verified_user_outlined,
              fg: const Color(0xFFFCD34D),
              bg: DN.pick(const Color(0xFF0F2A22), const Color(0xFF26332E))),
          ProfilePill('Full access', icon: Icons.check_circle_outline, fg: DN.emText, bg: DN.emSoft),
        ],
        stats: [
          ProfileStat('$pending', 'Pending', color: DN.saf),
          ProfileStat('${c.count(DarziStatus.approved)}', 'Live', color: DN.em),
          ProfileStat('${c.count(DarziStatus.rejected)}', 'Hidden', color: DN.rose),
        ],
      );

      return ProfilePage(header: header, children: [
        const SizedBox(height: 16),
        DNCard(
          padding: const EdgeInsets.all(15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('New shops this week', style: DNText.sans(size: 15, weight: FontWeight.w700)),
                  Text('$week new · $pending waiting for review', style: DNText.sans(size: 12.5, color: DN.muted)),
                ]),
              ),
              DNTag('Last 7 days'),
            ]),
            const SizedBox(height: 14),
            SizedBox(
              height: 64,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: 7),
                  Expanded(
                    child: Tooltip(
                      message: '${perDay[i]} new on ${DateFormat('EEE d MMM').format(days[i])}',
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        height: top == 0 ? 6 : 6 + 58 * perDay[i] / top,
                        decoration: BoxDecoration(
                          color: i == 6 ? DN.em : DN.emSoft,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                        ),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 6),
            Row(children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(
                  child: Text(i == 6 ? 'Today' : DateFormat('EEE').format(days[i]),
                      textAlign: TextAlign.center,
                      style: DNText.sans(size: 11, weight: FontWeight.w600, color: i == 6 ? DN.em : DN.faint)),
                ),
              ],
            ]),
          ]),
        ),
        ProfileGroup('Admin tools', children: [
          ProfileItem(
            icon: Icons.inbox_outlined,
            color: DN.saf,
            bg: DN.safSoft,
            title: 'Shop requests',
            subtitle: pending == 0 ? 'Nothing waiting' : '$pending shop${pending == 1 ? '' : 's'} waiting for review',
            trailing: pending == 0 ? null : DNTag('$pending', saffron: true),
            onTap: () {
              c.tab.value = DarziStatus.pending;
              c.mobileTab.value = 0;
            },
          ),
          ProfileItem(
            icon: Icons.bar_chart,
            color: DN.em,
            bg: DN.emSoft,
            title: 'Insights',
            subtitle: 'Shops per area, top services',
            onTap: () => c.mobileTab.value = 2,
          ),
          ProfileItem(
            icon: Icons.open_in_new,
            color: DN.blue,
            bg: DN.blueSoft,
            title: 'Open customer app',
            subtitle: 'Browse like a customer',
            onTap: () => MyApp.routes.home.toNamed(),
          ),
        ]),
        ProfileGroup('Security & settings', children: [
          ProfileItem(
            icon: Icons.badge_outlined,
            color: DN.ink,
            bg: DN.sand,
            title: 'Your name',
            subtitle: display.isEmpty ? 'Add the name shown on your profile' : display,
            onTap: editAccountName,
          ),
          const PasswordItem(),
          const DarkModeItem(),
        ]),
        SignOutButton(onPressed: c.signOut),
      ]);
    });
  }
}

// ── Desktop layout ───────────────────────────────────────────────────

class _Desktop extends StatelessWidget {
  const _Desktop({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.all(16), child: SizedBox(width: 236, child: _Sidebar(c: c))),
        Expanded(
          child: Obx(() {
            if (c.state.value != AdminScreenState.completed) {
              return Column(children: [
                _DesktopHeader(c: c),
                Expanded(child: _Loading(c: c)),
              ]);
            }
            return LayoutBuilder(builder: (context, box) {
              final fixed = box.maxHeight >= 720;
              final content = [
                _DesktopHeader(c: c),
                _Stats(c: c),
                const SizedBox(height: 20),
              ];
              final mainRow = Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: _TablePanel(c: c, fill: fixed)),
                const SizedBox(width: 18),
                SizedBox(
                  width: 330,
                  child: fixed
                      ? SingleChildScrollView(child: _DesktopInsights(c: c))
                      : _DesktopInsights(c: c),
                ),
              ]);
              if (fixed) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 24, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...content, Expanded(child: mainRow)]),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 0, 24, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...content, IntrinsicHeight(child: mainRow)]),
              );
            });
          }),
        ),
      ]),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, String section, {int? badge, Color? badgeBg, Color? badgeFg}) {
      final on = c.section.value == section;
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: on ? DN.emSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () => c.openSection(section),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Icon(icon, size: 20, color: on ? DN.accent : DN.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label, style: DNText.sans(size: 14.5, weight: on ? FontWeight.w700 : FontWeight.w600, color: on ? DN.accent : DN.muted)),
                ),
                if (badge != null)
                  Container(
                    constraints: const BoxConstraints(minWidth: 26),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: badgeBg ?? DN.sand, borderRadius: BorderRadius.circular(99)),
                    child: Text('$badge', style: DNText.sans(size: 12, weight: FontWeight.w800, color: badgeFg ?? DN.muted)),
                  ),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: DN.card(radius: 24),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const LogoBadge(size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Darzi Nearby', style: DNText.sans(size: 16, weight: FontWeight.w800)),
              Text('Admin panel', style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: DN.saf)),
            ]),
          ),
        ]),
        const SizedBox(height: 28),
        Padding(padding: const EdgeInsets.only(left: 12, bottom: 10), child: Text('MANAGE', style: DNText.overline.copyWith(color: DN.faint))),
        Obx(() => Column(children: [
              item(Icons.grid_view_rounded, 'Overview', 'overview'),
              item(Icons.schedule, 'Pending', DarziStatus.pending,
                  badge: c.count(DarziStatus.pending),
                  badgeBg: c.count(DarziStatus.pending) > 0 ? DN.safSoft : null,
                  badgeFg: c.count(DarziStatus.pending) > 0 ? DN.safText : null),
              item(Icons.storefront_outlined, 'Live darzi', DarziStatus.approved, badge: c.count(DarziStatus.approved)),
              item(Icons.visibility_off_outlined, 'Hidden', DarziStatus.rejected, badge: c.count(DarziStatus.rejected)),
            ])),
        const SizedBox(height: 20),
        Padding(padding: const EdgeInsets.only(left: 12, bottom: 10), child: Text('APP', style: DNText.overline.copyWith(color: DN.faint))),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () => MyApp.routes.home.toNamed(),
            child: SizedBox(
              height: 46,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(children: [
                  Icon(Icons.open_in_new, size: 20, color: DN.muted),
                  const SizedBox(width: 12),
                  Text('Open customer app', style: DNText.sans(size: 14.5, weight: FontWeight.w600, color: DN.muted)),
                ]),
              ),
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: DN.sandSoft, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [DN.safBright, Color(0xFFFBBF24)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(c.adminName[0], style: DNText.sans(size: 16, weight: FontWeight.w800, color: const Color(0xFF3B2100))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.adminName, style: DNText.sans(size: 14.5, weight: FontWeight.w700)),
                  Text(c.adminEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 12, color: DN.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            DNButton(label: 'Sign out', icon: Icons.logout, kind: DNButtonKind.danger, height: 44, expand: true, onPressed: c.signOut),
          ]),
        ),
      ]),
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    final pending = c.count(DarziStatus.pending);
    final sub = c.state.value != AdminScreenState.completed
        ? 'Loading shops…'
        : pending == 0
            ? 'No shops are waiting for review.'
            : '$pending new shop${pending == 1 ? ' is' : 's are'} waiting for your review.';
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 22),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_greeting()}, ${c.adminName}', style: DNText.serif(size: 32)),
            const SizedBox(height: 4),
            Text(sub, style: DNText.body),
          ]),
        ),
        const SizedBox(width: 20),
        SizedBox(width: 320, child: _searchField(c, hint: 'Search darzi   ( / )')),
        const SizedBox(width: 10),
        DNIconButton(icon: Icons.refresh, tooltip: 'Refresh', size: 50, onPressed: c.load),
        const SizedBox(width: 10),
        const ThemeToggle(size: 50),
      ]),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    Widget card(IconData icon, Color color, Color bg, int value, String label, String caption, [VoidCallback? onTap]) => Expanded(
          child: DNCard(
            onTap: onTap,
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              IconBox(icon, color: color, background: bg, size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$value', style: DNText.sans(size: 27, weight: FontWeight.w800, height: 1.05)),
                  const SizedBox(height: 3),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 14, weight: FontWeight.w700)),
                  Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 12.5, color: DN.muted)),
                ]),
              ),
            ]),
          ),
        );
    return Row(children: [
      card(Icons.schedule, DN.saf, DN.safSoft, c.count(DarziStatus.pending), 'Pending review', _waitingFor(c.oldestPending),
          () => c.openSection(DarziStatus.pending)),
      const SizedBox(width: 16),
      card(Icons.storefront_outlined, DN.em, DN.emSoft, c.count(DarziStatus.approved), 'Live darzi', 'Visible to customers',
          () => c.openSection(DarziStatus.approved)),
      const SizedBox(width: 16),
      card(Icons.content_cut, DN.blue, DN.blueSoft, c.serviceCount, 'Services offered', 'Across live darzi'),
      const SizedBox(width: 16),
      card(Icons.visibility_off_outlined, DN.rose, DN.roseSoft, c.count(DarziStatus.rejected), 'Hidden', 'Not shown to customers',
          () => c.openSection(DarziStatus.rejected)),
    ]);
  }
}

class _TablePanel extends StatelessWidget {
  const _TablePanel({required this.c, required this.fill});
  final AdminHomeController c;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: DN.card(radius: 22),
      child: Obx(() {
        final items = c.visible;
        final tab = c.tab.value;
        final rows = items.isEmpty
            ? _Empty(tab: tab, searching: c.query.value.trim().isNotEmpty)
            : Column(children: [for (final r in items) _Row(c: c, r: r)]);
        Widget seg(String s, String label) {
          final on = tab == s;
          return Material(
            color: on ? DN.emDeep : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => c.tab.value = s,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Text('$label · ${c.count(s)}',
                    style: DNText.sans(size: 13.5, weight: FontWeight.w700, color: on ? Colors.white : DN.muted)),
              ),
            ),
          );
        }

        return Column(mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 16, 16),
            child: Row(children: [
              Expanded(
                child: Text(
                    switch (tab) {
                      DarziStatus.approved => 'Live darzi',
                      DarziStatus.rejected => 'Hidden shops',
                      _ => 'Shop requests',
                    },
                    style: DNText.title),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: DN.sand, borderRadius: BorderRadius.circular(13)),
                child: Row(children: [
                  seg(DarziStatus.pending, 'Pending'),
                  const SizedBox(width: 4),
                  seg(DarziStatus.approved, 'Live'),
                  const SizedBox(width: 4),
                  seg(DarziStatus.rejected, 'Hidden'),
                ]),
              ),
            ]),
          ),
          const Divider(height: 1),
          if (items.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: DN.line))),
              child: Row(children: [
                Expanded(flex: 5, child: Text('DARZI', style: DNText.overline.copyWith(color: DN.faint))),
                Expanded(flex: 3, child: Text('AREA', style: DNText.overline.copyWith(color: DN.faint))),
                Expanded(flex: 2, child: Text('JOINED', style: DNText.overline.copyWith(color: DN.faint))),
                SizedBox(width: 260, child: Align(alignment: Alignment.centerRight, child: Text('DECISION', style: DNText.overline.copyWith(color: DN.faint)))),
              ]),
            ),
          if (fill) Expanded(child: SingleChildScrollView(child: rows)) else rows,
        ]);
      }),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.c, required this.r});
  final AdminHomeController c;
  final DarziRecord r;

  @override
  Widget build(BuildContext context) {
    final acts = _actions(c, r, height: 40);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: DN.line))),
      child: Row(children: [
        Expanded(
          flex: 5,
          child: Row(children: [
            DarziAvatar(r.info.userImgUrl.value, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.info.fullname.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 14.5, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(r.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 12.5, color: DN.muted)),
              ]),
            ),
          ]),
        ),
        Expanded(
          flex: 3,
          child: Row(children: [
            Icon(Icons.place_outlined, size: 16, color: DN.em),
            const SizedBox(width: 5),
            Flexible(child: Text(c.areaOf(r), maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 14, weight: FontWeight.w600))),
          ]),
        ),
        Expanded(flex: 2, child: Text(timeAgo(r.createdAt), style: DNText.sans(size: 13.5, color: DN.muted))),
        SizedBox(
          width: 260,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            for (var i = 0; i < acts.length; i++) ...[if (i > 0) const SizedBox(width: 6), acts[i]],
          ]),
        ),
      ]),
    );
  }
}

class _DesktopInsights extends StatelessWidget {
  const _DesktopInsights({required this.c});
  final AdminHomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Bars(title: 'Top services', subtitle: 'How many live darzi offer each', data: c.topServices, empty: 'Services appear once shops are live.', color: DN.em),
          const SizedBox(height: 16),
          _Bars(title: 'Darzi by area', subtitle: 'Nearest Lahore area to each live shop', data: c.byArea, empty: 'No live shops yet.', color: DN.saf),
        ]));
  }
}
