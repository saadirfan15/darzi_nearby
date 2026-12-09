import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:intl/intl.dart';

/// Bumped after the name or picture changes so profile pages redraw.
final profileTick = 0.obs;

/// "Dec '26" style date, or a dash.
String monthYear(DateTime? d) => d == null ? '—' : DateFormat("MMM ''yy").format(d);

/// One number in the row of three under the name.
class ProfileStat {
  const ProfileStat(this.value, this.label, {this.color});
  final String value;
  final String label;
  final Color? color;
}

/// Small rounded label under the name, e.g. "Customer" or "Live".
class ProfilePill extends StatelessWidget {
  const ProfilePill(this.text, {super.key, required this.icon, required this.fg, required this.bg});
  final String text;
  final IconData icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 6),
        Text(text, style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}

/// Emerald header with a white card that overlaps it: big picture, name,
/// email, pills and three numbers.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.title,
    required this.avatar,
    required this.name,
    required this.subtitle,
    this.actions = const [],
    this.onAvatarTap,
    this.pills = const [],
    this.stats = const [],
  });

  final String title;
  final Widget avatar;
  final String name;
  final String subtitle;
  final List<Widget> actions;

  /// Shows the small camera button on the picture.
  final VoidCallback? onAvatarTap;
  final List<Widget> pills;
  final List<ProfileStat> stats;

  static const _avatar = 96.0;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    final top = MediaQuery.paddingOf(context).top;
    final heroH = top + (wide ? 24 : 8) + 44 + 120;
    final cardTop = heroH - 72;

    final hero = DNHero(
      radius: wide ? 0 : 34,
      glowLeft: true,
      child: SizedBox(
        height: heroH,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top + (wide ? 24 : 8), 20, 0),
          child: Align(
            alignment: Alignment.topCenter,
            child: Row(children: [
              Expanded(
                child: Text(title.toUpperCase(),
                    style: DNText.sans(size: 14.5, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.92), spacing: 0.4)),
              ),
              for (final a in actions) Padding(padding: const EdgeInsets.only(left: 10), child: a),
            ]),
          ),
        ),
      ),
    );

    final card = DNCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, _avatar / 2 + 12, 18, 18),
      child: Column(children: [
        Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: DNText.serif(size: 24)),
        const SizedBox(height: 3),
        Text(subtitle, textAlign: TextAlign.center, style: DNText.sans(size: 13.5, color: DN.muted)),
        if (pills.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: pills),
        ],
        if (stats.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
                  decoration: BoxDecoration(color: DN.sandSoft, borderRadius: BorderRadius.circular(15)),
                  child: Column(children: [
                    Text(stats[i].value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DNText.sans(size: 17, weight: FontWeight.w800, color: stats[i].color)),
                    const SizedBox(height: 1),
                    Text(stats[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DNText.sans(size: 11.5, weight: FontWeight.w600, color: DN.muted)),
                  ]),
                ),
              ),
            ],
          ]),
        ],
      ]),
    );

    final pic = SizedBox(
      width: _avatar + 30,
      height: _avatar,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: 15,
          child: Container(
            width: _avatar,
            height: _avatar,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: DN.surface, width: 4),
              boxShadow: const [BoxShadow(color: Color(0x8C064E3B), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -14)],
            ),
            child: ClipRRect(borderRadius: BorderRadius.circular(26), child: avatar),
          ),
        ),
        if (onAvatarTap != null)
          Positioned(
            right: 0,
            top: 20,
            child: Tooltip(
              message: 'Change picture',
              child: Material(
                color: DN.emDeep,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                  side: BorderSide(color: DN.surface, width: 3),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: onAvatarTap,
                  child: const SizedBox(width: 34, height: 34, child: Icon(Icons.photo_camera_outlined, size: 16, color: Colors.white)),
                ),
              ),
            ),
          ),
      ]),
    );

    final body = Stack(clipBehavior: Clip.none, children: [
      hero,
      Padding(padding: EdgeInsets.fromLTRB(16, cardTop, 16, 0), child: card),
      Positioned(top: cardTop - _avatar / 2, left: 0, right: 0, child: Center(child: pic)),
    ]);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: wide ? ClipRRect(borderRadius: BorderRadius.circular(30), child: body) : body,
    );
  }
}

/// Letter on a soft background, used when there is no picture.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.text, {super.key, required this.colors, required this.fg});
  final String text;
  final List<Color> colors;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
      child: Text(text.isEmpty ? '?' : text[0].toUpperCase(), style: DNText.serif(size: 40, color: fg)),
    );
  }
}

/// Picture from a built-in avatar or link, or the user's first letter.
Widget userAvatar(String? photo, String name, {required List<Color> colors, required Color fg}) {
  if (photo != null && photo.isNotEmpty) {
    return photo.startsWith('assets/')
        ? Image.asset(photo, fit: BoxFit.cover)
        : CachedNetworkImage(
            imageUrl: photo,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => InitialAvatar(name, colors: colors, fg: fg),
          );
  }
  return InitialAvatar(name, colors: colors, fg: fg);
}

/// Grey heading above a group of rows.
class ProfileGroup extends StatelessWidget {
  const ProfileGroup(this.label, {super.key, required this.children});
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 9),
        child: Text(label.toUpperCase(), style: DNText.sans(size: 12, weight: FontWeight.w800, color: DN.faint, spacing: 1.4)),
      ),
      DNCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: DN.line),
            children[i],
          ],
        ]),
      ),
    ]);
  }
}

/// One row: coloured icon, title, small text and a chevron, switch or badge.
class ProfileItem extends StatelessWidget {
  const ProfileItem({
    super.key,
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(children: [
          IconBox(icon, color: color, background: bg, size: 38),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: DNText.sans(size: 14.5, weight: FontWeight.w700)),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: DNText.sans(size: 12.5, color: DN.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          trailing ?? Icon(Icons.chevron_right, size: 20, color: DN.faint),
        ]),
      ),
    );
  }
}

/// Dark mode row. The switch flips the theme with the liquid spread.
class DarkModeItem extends StatelessWidget {
  const DarkModeItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (ctx) {
      void flip() {
        final box = ctx.findRenderObject() as RenderBox?;
        final at = box == null
            ? Offset(MediaQuery.sizeOf(context).width - 40, 40)
            : box.localToGlobal(Offset(box.size.width - 40, box.size.height / 2));
        ThemeCtl.toggle(at);
      }

      return Obx(() => ProfileItem(
            icon: Icons.dark_mode_outlined,
            color: const Color(0xFF6366F1),
            bg: DN.pick(const Color(0xFFEEF0FF), const Color(0xFF1E1F3D)),
            title: 'Dark mode',
            subtitle: 'Easy on the eyes at night',
            onTap: flip,
            trailing: Switch(value: ThemeCtl.isDark.value, onChanged: (_) => flip(), activeTrackColor: DN.em),
          ));
    });
  }
}

/// Password row: email sign-in gets a reset link, Google/Facebook are named.
class PasswordItem extends StatelessWidget {
  const PasswordItem({super.key});

  @override
  Widget build(BuildContext context) {
    final p = server.login.providers;
    final sub = p.contains('google.com')
        ? 'Signed in with Google'
        : p.contains('facebook.com')
            ? 'Signed in with Facebook'
            : 'Get a link to set a new password';
    return ProfileItem(
      icon: Icons.lock_outline,
      color: DN.ink,
      bg: DN.sand,
      title: 'Password & sign in',
      subtitle: sub,
      onTap: p.contains('password') ? () => sendPasswordReset() : null,
      trailing: p.contains('password') ? null : const SizedBox(),
    );
  }
}

Future<void> sendPasswordReset() async {
  final email = server.login.logedInUser?.email ?? '';
  final ok = await confirmDN(
    title: 'Reset password?',
    message: 'We will email a link to $email so you can set a new password.',
    confirm: 'Send link',
    danger: false,
  );
  if (!ok) return;
  final err = await server.login.sendPasswordReset();
  showDNMessage(err ?? 'Link sent. Please check your email.', isError: err != null);
}

/// Lets the user change the name on their account.
Future<void> editAccountName() async {
  final ctl = TextEditingController(text: server.login.logedInUser?.displayName ?? '');
  final name = await Get.dialog<String>(AlertDialog(
    backgroundColor: DN.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    title: Text('Your name', style: DNText.serif(size: 22)),
    content: SizedBox(
      width: 360,
      child: DNField(label: 'Name', controller: ctl, icon: Icons.person_outline, hint: 'e.g. Ayesha Khan'),
    ),
    actions: [
      TextButton(onPressed: Get.back, child: Text('Cancel', style: DNText.sans(weight: FontWeight.w700, color: DN.muted))),
      DNButton(label: 'Save', height: 44, onPressed: () => Get.back(result: ctl.text)),
    ],
  ));
  if (name == null || name.trim().isEmpty) return;
  final err = await server.login.updateName(name);
  profileTick.value++;
  showDNMessage(err ?? 'Name saved.', isError: err != null);
}

/// Built-in pictures to choose from. Returns the chosen asset or null.
Future<String?> pickAvatar(String? current) {
  return Get.dialog<String>(AlertDialog(
    backgroundColor: DN.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    title: Text('Choose a picture', style: DNText.serif(size: 22)),
    content: SizedBox(
      width: 320,
      child: Wrap(spacing: 12, runSpacing: 12, children: [
        for (final a in AvatarConfig.items)
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => Get.back(result: a),
            child: Container(
              width: 88,
              height: 88,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: a == current ? DN.em : DN.line, width: a == current ? 3 : 1.5),
              ),
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset(a, fit: BoxFit.cover)),
            ),
          ),
      ]),
    ),
  ));
}

/// Picks a built-in picture and saves it on the account.
Future<void> changeAccountPicture() async {
  final chosen = await pickAvatar(server.login.logedInUser?.photoURL);
  if (chosen == null) return;
  final err = await server.login.updatePhoto(chosen);
  profileTick.value++;
  if (err != null) showDNMessage(err);
}

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: DNButton(label: 'Sign out', icon: Icons.logout, kind: DNButtonKind.danger, expand: true, onPressed: onPressed),
    );
  }
}

/// Scrolling profile page: header on top, then the rows.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.header, required this.children});
  final Widget header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = DN.wide(context);
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: wide ? 28 : 0, bottom: 28),
      child: DNPage(
        maxWidth: 640,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ]),
        ),
      ),
    );
  }
}
