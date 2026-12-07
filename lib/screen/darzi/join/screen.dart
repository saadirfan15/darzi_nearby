import 'package:darzi_nearby/darzi_nearby.dart';

class DarziJoinScreen extends StatelessWidget {
  const DarziJoinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DarziJoinController>();
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final wide = box.maxWidth >= 980;
            final card = _JoinCard(c: c);
            if (!wide) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(children: [
                      const LogoBadge(size: 64),
                      const SizedBox(height: 14),
                      Text('List your shop on Darzi Nearby',
                          textAlign: TextAlign.center, style: GlassText.h2),
                      const SizedBox(height: 22),
                      card,
                    ]),
                  ),
                ),
              );
            }
            return Row(children: [
              const Expanded(child: _Hero()),
              SizedBox(
                width: 520,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: card,
                  ),
                ),
              ),
              const SizedBox(width: 40),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  Widget _step(int n, String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: GlassColors.brandGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$n', style: GlassText.style(size: 16, weight: FontWeight.w800)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GlassText.style(size: 15, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(text, style: GlassText.small),
            ]),
          ),
        ]),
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
          const Kicker('FOR TAILORS', icon: Icons.content_cut),
          const SizedBox(height: 20),
          Text('Get found by', style: GlassText.display),
          GradientText('customers nearby.', style: GlassText.display),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              'Create a free shop profile. People in your area will see your services and message you on WhatsApp.',
              style: GlassText.style(size: 16.5, color: GlassColors.muted, height: 1.5),
            ),
          ),
          const SizedBox(height: 36),
          _step(1, 'Create your account', 'Just an email and a password.'),
          _step(2, 'Add your shop details', 'Name, WhatsApp, location and services.'),
          _step(3, 'Go live after review', 'Our team checks your shop, usually within a day.'),
        ],
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.c});
  final DarziJoinController c;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      radius: 24,
      child: Obx(() {
        final signUp = c.isSignUp.value;
        Widget modeTab(bool value, String label) {
          final on = signUp == value;
          return Expanded(
            child: Semantics(
              selected: on,
              button: true,
              child: Material(
                color: on ? const Color(0xFF1E293B) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => c.setMode(value),
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    child: Text(label,
                        style: GlassText.style(
                            size: 14,
                            weight: FontWeight.w700,
                            color: on ? GlassColors.text : GlassColors.muted)),
                  ),
                ),
              ),
            ),
          );
        }

        return Form(
          key: c.formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: GlassColors.field,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: GlassColors.stroke),
                  ),
                  child: Row(children: [
                    modeTab(true, 'Create account'),
                    modeTab(false, 'Sign in'),
                  ]),
                ),
                const SizedBox(height: 24),
                Text(signUp ? 'Start your shop profile' : 'Welcome back',
                    style: GlassText.h1),
                const SizedBox(height: 6),
                Text(
                  signUp
                      ? 'It is free and takes about two minutes.'
                      : 'Sign in to edit your shop.',
                  style: GlassText.body,
                ),
                const SizedBox(height: 24),
                GlassField(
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
                GlassField(
                  label: 'Password',
                  controller: c.password,
                  icon: Icons.lock_outline,
                  hint: signUp ? 'At least 6 characters' : 'Your password',
                  obscure: c.hidePassword.value,
                  autofillHints: [
                    signUp ? AutofillHints.newPassword : AutofillHints.password
                  ],
                  validator: c.validatePassword,
                  textInputAction:
                      signUp ? TextInputAction.next : TextInputAction.done,
                  onSubmitted: signUp ? null : (_) => c.submit(),
                  suffix: IconButton(
                    tooltip: c.hidePassword.value ? 'Show password' : 'Hide password',
                    onPressed: c.hidePassword.toggle,
                    icon: Icon(
                      c.hidePassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: GlassColors.muted,
                      size: 20,
                    ),
                  ),
                ),
                if (signUp) ...[
                  const SizedBox(height: 16),
                  GlassField(
                    label: 'Confirm password',
                    controller: c.confirm,
                    icon: Icons.lock_outline,
                    hint: 'Type it again',
                    obscure: c.hidePassword.value,
                    validator: c.validateConfirm,
                    onSubmitted: (_) => c.submit(),
                  ),
                ],
                const SizedBox(height: 26),
                GradientButton(
                  label: signUp ? 'Create account' : 'Sign in',
                  trailingIcon: Icons.arrow_forward,
                  loading: c.loading.value,
                  expand: true,
                  height: 52,
                  onPressed: c.submit,
                ),
                const SizedBox(height: 14),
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
        );
      }),
    );
  }
}
