import 'package:darzi_nearby/darzi_nearby.dart';

/// First screen: loads app data, restores the sign-in, and opens the
/// right home for the user.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await AppStorage().init();
    await SearchArea().init();
    final user = await server.login.restoreSession();
    await Future.delayed(const Duration(milliseconds: 600));
    if (user != null) {
      await Session.goHome();
    } else {
      await Session.openCustomerApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DNHero(
        radius: 0,
        child: SizedBox.expand(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const LogoBadge(size: 104),
            const SizedBox(height: 22),
            Text('Darzi Nearby', style: DNText.serif(size: 34, color: Colors.white)),
            const SizedBox(height: 6),
            Text("Lahore's tailor finder",
                style: DNText.sans(size: 15, weight: FontWeight.w600, color: const Color(0xFFFCD34D))),
            const SizedBox(height: 40),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
            ),
          ]),
        ),
      ),
    );
  }
}
