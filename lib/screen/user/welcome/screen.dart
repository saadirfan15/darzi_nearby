import 'package:darzi_nearby/darzi_nearby.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    SplashController().init();
  }

  void onGetStarted() {
    AppStorage().saveIsFirstTime(false);
    MyApp.routes.home.offAllNamed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.bgDark,
      body: Stack(
        children: [
          // ── Background decorative circles ─────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorConfig.primary.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 150,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorConfig.accent.withValues(alpha: 0.07),
              ),
            ),
          ),

          // ── Main Content ──────────────────────────────────────
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Logo + Title
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ColorConfig.bgCard,
                          border: Border.all(
                            color: ColorConfig.primary.withValues(alpha: 0.4),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  ColorConfig.primary.withValues(alpha: 0.25),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Image.asset(
                          'assets/logo/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Darzi Nearby',
                        style: TextStyle(
                          color: ColorConfig.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your perfect tailor, nearby',
                        style: TextStyle(
                          color: ColorConfig.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50),

                // ── Feature Cards ─────────────────────────────────
                _featureCard(
                  icon: Icons.location_on_rounded,
                  title: 'Find Nearby Tailors',
                  subtitle: 'Discover skilled tailors within 2km of you',
                  color: const Color(0xFF3B82F6),
                ),
                _featureCard(
                  icon: Icons.star_rounded,
                  title: 'Reviews & Ratings',
                  subtitle: 'Read honest reviews before you decide',
                  color: const Color(0xFFF59E0B),
                ),
                _featureCard(
                  icon: Icons.phone_rounded,
                  title: 'Direct Contact',
                  subtitle: 'Reach tailors instantly via WhatsApp or call',
                  color: const Color(0xFF10B981),
                ),

                const Spacer(),

                // ── Get Started Button ────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: GestureDetector(
                    onTap: onGetStarted,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: ColorConfig.gradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: ColorConfig.primary.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Get Started',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ColorConfig.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      color: ColorConfig.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: const TextStyle(
                      color: ColorConfig.textSecondary,
                      fontSize: 12,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Legacy classes ────────────────────────────────────────────────────
class BottomSheetWelcome extends StatelessWidget {
  const BottomSheetWelcome({super.key});
  final title = 'Welcome to Darzi Nearby';
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConfig.bgCard,
        borderRadius: BorderRadius.circular(36),
      ),
      padding: const EdgeInsets.only(top: 36, bottom: 16),
      width: double.infinity,
      child: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Welcome to Darzi Nearby',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ColorConfig.textPrimary)),
            SizedBox(height: 10),
            WelcomeText(),
            SizedBox(height: 70),
          ],
        ),
      ),
    );
  }
}

class LocationText extends StatelessWidget {
  const LocationText({super.key});
  static const text =
      "Embark on a journey of sartorial elegance with Darzi Nearby, the ultimate tailor app designed to redefine your wardrobe experience.";
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Text(text,
          style: TextStyle(fontSize: 15, color: ColorConfig.textSecondary),
          textAlign: TextAlign.justify),
    );
  }
}

class InnerShadowContainer extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final BorderRadius borderRadius;
  final double spreadRadius;
  final double blurRadius;
  final Offset offset;
  final Widget child;
  final Color shadowColor;

  const InnerShadowContainer({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.borderRadius,
    required this.spreadRadius,
    required this.blurRadius,
    required this.offset,
    required this.child,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.4),
            spreadRadius: spreadRadius,
            blurRadius: blurRadius,
            offset: offset,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration:
                    BoxDecoration(borderRadius: borderRadius, color: color),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
