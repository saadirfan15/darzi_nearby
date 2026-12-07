import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One sign in / create account page for customers, darzi and admins.
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    final wide = DN.wide(context);
    return Scaffold(
      body: wide ? _Wide(c: c) : _Phone(c: c),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.c});
  final AuthController c;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DNHero(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Expanded(child: _Brand()),
                      DNIconButton(icon: Icons.home_outlined, tooltip: 'Home', onDark: true, onPressed: c.browse),
                      const SizedBox(width: 10),
                      const ThemeToggle(onDark: true),
                    ]),
                    const SizedBox(height: 30),
                    Obx(() => _Headline(signUp: c.isSignUp, size: 32)),
                    const SizedBox(height: 10),
                    Text('One sign in for customers, darzi and admins.',
                        style: DNText.sans(size: 15, color: Colors.white.withValues(alpha: 0.8))),
                  ],
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FormCard(c: c),
            ),
          ),
          Transform.translate(offset: const Offset(0, -30), child: _BrowseLink(c: c)),
        ],
      ),
    );
  }
}

class _Wide extends StatelessWidget {
  const _Wide({required this.c});
  final AuthController c;

  Widget _point(IconData icon, Color color, Color bg, String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          IconBox(icon, color: color, background: bg, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: DNText.sans(size: 15.5, weight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 2),
              Text(text, style: DNText.sans(size: 13.5, color: Colors.white.withValues(alpha: 0.75))),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: DNHero(
          radius: 0,
          glowLeft: true,
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(64, 40, 48, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Brand(),
                  const Spacer(),
                  Obx(() => _Headline(signUp: c.isSignUp, size: 52)),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Text('One sign in for everyone. We take you straight to your own home.',
                        style: DNText.sans(size: 17, color: Colors.white.withValues(alpha: 0.8), height: 1.5)),
                  ),
                  const SizedBox(height: 36),
                  _point(Icons.search, const Color(0xFF93C5FD), Colors.white.withValues(alpha: 0.12), 'Customers',
                      'Find darzi near you and chat on WhatsApp.'),
                  _point(Icons.content_cut, const Color(0xFFFCD34D), Colors.white.withValues(alpha: 0.12), 'Darzi',
                      'List your shop and get new customers.'),
                  _point(Icons.verified_user_outlined, const Color(0xFF6EE7B7), Colors.white.withValues(alpha: 0.12),
                      'Admins', 'Review shops before they go live.'),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        width: 560,
        child: Stack(children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(children: [
                _FormCard(c: c),
                const SizedBox(height: 18),
                _BrowseLink(c: c),
              ]),
            ),
          ),
          Positioned(
            top: 24,
            right: 24,
            child: Row(children: [
              DNIconButton(icon: Icons.home_outlined, tooltip: 'Home', onPressed: c.browse),
              const SizedBox(width: 10),
              const ThemeToggle(),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const LogoBadge(size: 50),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Darzi Nearby', style: DNText.sans(size: 17, weight: FontWeight.w700, color: Colors.white)),
        Text("Lahore's tailor finder",
            style: DNText.sans(size: 12.5, weight: FontWeight.w600, color: const Color(0xFFFCD34D))),
      ]),
    ]);
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.signUp, required this.size});
  final bool signUp;
  final double size;

  @override
  Widget build(BuildContext context) {
    final base = DNText.serif(size: size, color: Colors.white, height: 1.12);
    final gold = base.copyWith(color: const Color(0xFFFCD34D));
    return Text.rich(
      TextSpan(
        style: base,
        children: signUp
            ? [const TextSpan(text: 'Join the '), TextSpan(text: 'darzi', style: gold), const TextSpan(text: '\ncircle of Lahore')]
            : [const TextSpan(text: 'Welcome back to\nyour '), TextSpan(text: 'darzi', style: gold), const TextSpan(text: ' circle')],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.c});
  final AuthController c;

  @override
  Widget build(BuildContext context) {
    return DNCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      child: Obx(() {
        final signUp = c.isSignUp;
        return Form(
          key: c.formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DNSegmented(options: const ['Sign in', 'Create account'], index: c.mode.value, onChanged: c.setMode),
                const SizedBox(height: 20),
                if (signUp) ...[
                  Text('I want to…', style: DNText.sans(size: 14, weight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.search,
                        color: DN.blue,
                        bg: DN.blueSoft,
                        title: 'Find a darzi',
                        text: 'Customers, free to use',
                        selected: c.role.value == AppRole.customer,
                        onTap: () => c.role.value = AppRole.customer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.content_cut,
                        color: DN.saf,
                        bg: DN.safSoft,
                        title: 'List my shop',
                        text: 'For tailors',
                        selected: c.role.value == AppRole.darzi,
                        onTap: () => c.role.value = AppRole.darzi,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 18),
                ],
                DNField(
                  label: 'Email',
                  controller: c.email,
                  icon: Icons.mail_outline,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: c.validateEmail,
                ),
                const SizedBox(height: 16),
                DNField(
                  label: 'Password',
                  controller: c.password,
                  icon: Icons.lock_outline,
                  hint: signUp ? 'At least 6 characters' : 'Your password',
                  obscure: c.hidePassword.value,
                  autofillHints: [signUp ? AutofillHints.newPassword : AutofillHints.password],
                  validator: c.validatePassword,
                  onSubmitted: (_) => c.submit(),
                  suffix: IconButton(
                    tooltip: c.hidePassword.value ? 'Show password' : 'Hide password',
                    onPressed: c.hidePassword.toggle,
                    icon: Icon(c.hidePassword.value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: DN.faint, size: 20),
                  ),
                ),
                if (signUp && c.role.value == AppRole.darzi) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: DN.safSoft, borderRadius: BorderRadius.circular(14)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.schedule, size: 18, color: DN.safText),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Darzi shops go live after a quick review by our team.',
                            style: DNText.sans(size: 13, weight: FontWeight.w500, color: DN.safText, height: 1.4)),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 22),
                DNButton(
                  label: !signUp
                      ? 'Sign in'
                      : c.role.value == AppRole.darzi
                          ? 'Create darzi account'
                          : 'Create account',
                  trailingIcon: Icons.arrow_forward,
                  loading: c.loading.value,
                  expand: true,
                  onPressed: c.submit,
                ),
                const SizedBox(height: 18),
                _SocialBox(c: c),
                if (!signUp) ...[
                  const SizedBox(height: 18),
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text("You'll go straight to your own home",
                          style: DNText.sans(size: 12.5, weight: FontWeight.w600, color: DN.faint)),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 12),
                  const Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _RoleHint(Icons.search, 'Customer'),
                      _RoleHint(Icons.content_cut, 'Darzi'),
                      _RoleHint(Icons.verified_user_outlined, 'Admin'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _RoleHint extends StatelessWidget {
  const _RoleHint(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(color: DN.sandSoft, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: DN.em),
        const SizedBox(width: 6),
        Text(label, style: DNText.sans(size: 12.5, weight: FontWeight.w600, color: DN.muted)),
      ]),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? DN.pick(const Color(0xFFF1FAF5), const Color(0xFF0F2A21)) : DN.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected ? DN.em : DN.line, width: 2),
              boxShadow: selected ? const [BoxShadow(color: Color(0x1F047857), blurRadius: 0, spreadRadius: 4)] : null,
            ),
            child: Stack(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                IconBox(icon, color: color, background: bg, size: 44),
                const SizedBox(height: 12),
                Text(title, style: DNText.sans(size: 15, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(text, style: DNText.sans(size: 12.5, color: DN.muted)),
              ]),
              if (selected)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: DN.em, shape: BoxShape.circle),
                    child: const Icon(Icons.check, size: 15, color: Colors.white),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _BrowseLink extends StatelessWidget {
  const _BrowseLink({required this.c});
  final AuthController c;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: c.browse,
        child: Text.rich(TextSpan(
          style: DNText.sans(size: 14, weight: FontWeight.w600, color: DN.muted),
          children: [
            const TextSpan(text: 'Just looking? '),
            TextSpan(text: 'Browse darzi without an account', style: DNText.sans(size: 14, weight: FontWeight.w700, color: DN.em)),
          ],
        )),
      ),
    );
  }
}

const _googleSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
    '<path fill="#FFC107" d="M43.6 20.1H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 8 3l5.7-5.7C34 6.1 29.3 4 24 4 13 4 4 13 4 24s9 20 20 20 20-9 20-20c0-1.3-.1-2.6-.4-3.9z"/>'
    '<path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 8 3l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/>'
    '<path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2A12 12 0 0 1 24 36c-5.2 0-9.6-3.3-11.3-7.9l-6.5 5C9.5 39.6 16.2 44 24 44z"/>'
    '<path fill="#1976D2" d="M43.6 20.1H42V20H24v8h11.3a12 12 0 0 1-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.6-.4-3.9z"/>'
    '</svg>';

const _facebookSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
    '<circle cx="24" cy="24" r="22" fill="#1877F2"/>'
    '<path fill="#FFFFFF" d="M26.6 46V30.3h5.2l.8-6.1h-6v-3.9c0-1.8.5-3 3-3h3.2v-5.4c-.6-.1-2.4-.2-4.6-.2-4.6 0-7.7 2.8-7.7 7.9v4.5h-5.2v6.1h5.2V46z"/>'
    '</svg>';

/// Soft box with round Google and Facebook buttons.
class _SocialBox extends StatelessWidget {
  const _SocialBox({required this.c});
  final AuthController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: DN.sandSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DN.line),
      ),
      child: Column(children: [
        Text('or continue with', style: DNText.sans(size: 12.5, weight: FontWeight.w600, color: DN.faint)),
        const SizedBox(height: 12),
        Obx(() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _SocialCircle(
                label: 'Google',
                svg: _googleSvg,
                busy: c.socialBusy.value == 'google',
                onTap: () => c.social('google'),
              ),
              const SizedBox(width: 34),
              _SocialCircle(
                label: 'Facebook',
                svg: _facebookSvg,
                busy: c.socialBusy.value == 'facebook',
                onTap: () => c.social('facebook'),
              ),
            ])),
      ]),
    );
  }
}

class _SocialCircle extends StatefulWidget {
  const _SocialCircle({required this.label, required this.svg, required this.busy, required this.onTap});
  final String label;
  final String svg;
  final bool busy;
  final VoidCallback onTap;

  @override
  State<_SocialCircle> createState() => _SocialCircleState();
}

class _SocialCircleState extends State<_SocialCircle> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scale = _down ? 0.92 : (_hover ? 1.07 : 1.0);
    return Semantics(
      button: true,
      label: 'Continue with ${widget.label}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DN.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _hover ? DN.em.withValues(alpha: 0.5) : DN.line, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: _hover ? 0.12 : 0.06),
                      blurRadius: _hover ? 16 : 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: widget.busy
                    ? CircularProgressIndicator(strokeWidth: 2.4, color: DN.em)
                    : SvgPicture.string(widget.svg),
              ),
            ),
            const SizedBox(height: 7),
            Text(widget.label, style: DNText.sans(size: 12.5, weight: FontWeight.w700, color: DN.muted)),
          ]),
        ),
      ),
    );
  }
}
