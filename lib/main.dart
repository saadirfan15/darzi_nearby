import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:url_strategy/url_strategy.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setPathUrlStrategy();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ThemeCtl.load();
  runApp(const _MyApp());
}

class _MyApp extends StatelessWidget {
  const _MyApp();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Darzi Nearby',
      theme: dnTheme(),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.native,
      transitionDuration: const Duration(milliseconds: 250),
      getPages: MyApp.routes.getPages,
      initialRoute: MyApp.routes.initialRoute,
      builder: (context, child) {
        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          ),
          child: ThemeReveal(child: child!),
        );
      },
    );
  }
}
