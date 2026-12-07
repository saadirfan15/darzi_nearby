import 'package:darzi_nearby/darzi_nearby.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<LoginController>();
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final wide = box.maxWidth >= 980;
            final form = _LoginCard(c: c);
            if (!wide) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        const LogoBadge(size: 64),
                        const SizedBox(height: 16),
                        Text('Darzi Nearby Admin', style: GlassText.h2),
                        const SizedBox(height: 24),
                        form,
                      ],
                    ),
                  ),
                ),
              );
            }
            return Row(
              children: [
                const Expanded(child: _Hero()),
                SizedBox(
                  width: 520,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: form,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  Widget _point(IconData icon, Color color, String title, String text) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          children: [
            IconBox(icon, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GlassText.style(size: 15, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(text, style: GlassText.small),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(72, 48, 40, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            const LogoBadge(size: 56),
            const SizedBox(width: 14),
            Text('Darzi Nearby', style: GlassText.h2),
          ]),
          const SizedBox(height: 40),
          const Kicker('ADMIN CONSOLE', icon: Icons.shield_outlined),
          const SizedBox(height: 20),
          Text('Keep Lahore\'s', style: GlassText.display),
          GradientText('tailors trusted.', style: GlassText.display),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              'Darzi create their own shop profiles. You review them and decide what customers see.',
              style: GlassText.style(size: 16.5, color: GlassColors.muted, height: 1.5),
            ),
          ),
          const SizedBox(height: 36),
          _point(Icons.how_to_reg_outlined, GlassColors.gold, 'Approve new shops',
              'New sign-ups wait for your review.'),
          _point(Icons.visibility_outlined, GlassColors.blue, 'Control what is live',
              'Hide or remove a shop at any time.'),
          _point(Icons.map_outlined, GlassColors.green, 'See coverage by area',
              'Know which parts of Lahore have darzi.'),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.c});
  final LoginController c;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(36),
      radius: 24,
      child: Form(
        key: c.formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Welcome back', style: GlassText.h1),
              const SizedBox(height: 6),
              Text('Sign in with your admin account.', style: GlassText.body),
              const SizedBox(height: 28),
              GlassField(
                label: 'Email',
                controller: c.email,
                icon: Icons.mail_outline,
                hint: 'admin@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: c.validateEmail,
              ),
              const SizedBox(height: 18),
              Obx(() => GlassField(
                    label: 'Password',
                    controller: c.password,
                    icon: Icons.lock_outline,
                    hint: 'Your password',
                    obscure: c.hidePassword.value,
                    autofillHints: const [AutofillHints.password],
                    validator: c.validatePassword,
                    onSubmitted: (_) => c.doLogin(),
                    suffix: IconButton(
                      tooltip: c.hidePassword.value
                          ? 'Show password'
                          : 'Hide password',
                      onPressed: c.hidePassword.toggle,
                      icon: Icon(
                        c.hidePassword.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: GlassColors.muted,
                        size: 20,
                      ),
                    ),
                  )),
              const SizedBox(height: 28),
              Obx(() => GradientButton(
                    label: 'Sign in',
                    trailingIcon: Icons.arrow_forward,
                    loading: c.loading.value,
                    expand: true,
                    height: 52,
                    onPressed: c.doLogin,
                  )),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline,
                      size: 15, color: GlassColors.faint),
                  const SizedBox(width: 6),
                  Text('Only accounts listed as admin can sign in.',
                      style: GlassText.style(size: 12.5, color: GlassColors.faint)),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => MyApp.routes.home.offAllNamed(),
                child: Text('Back to the customer app',
                    style: GlassText.style(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: GlassColors.blueText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
