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
  runApp(const _MyApp());
}

class _MyApp extends StatelessWidget {
  const _MyApp();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Darzi Nearby',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ColorConfig.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: ColorConfig.primary,
          secondary: ColorConfig.accent,
          surface: ColorConfig.bgCard,
          error: ColorConfig.error,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: ColorConfig.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: ColorConfig.bgDark,
          foregroundColor: ColorConfig.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: ColorConfig.bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: ColorConfig.bgInput,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF1E293B),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConfig.primary,
              width: 1.5,
            ),
          ),
          hintStyle: const TextStyle(color: ColorConfig.textHint),
          labelStyle: const TextStyle(color: ColorConfig.textSecondary),
        ),
        dividerTheme: const DividerThemeData(
          color: ColorConfig.divider,
          thickness: 1,
        ),
        listTileTheme: const ListTileThemeData(
          tileColor: ColorConfig.bgCard,
          textColor: ColorConfig.textPrimary,
          iconColor: ColorConfig.textSecondary,
        ),
      ),
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.native,
      transitionDuration: const Duration(milliseconds: 250),
      getPages: MyApp.routes.getPages,
      initialRoute: MyApp.routes.initialRoute,
      builder: (context, child) {
        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(),
          ),
          child: child!,
        );
      },
    );
  }
}
