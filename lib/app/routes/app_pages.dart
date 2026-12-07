import 'package:darzi_nearby/app/middleware/direct_url.dart';
import 'package:darzi_nearby/darzi_nearby.dart';

class AppPages extends AppRoutes {
  @override
  String get initialRoute => splash.name;
  @override
  List<AppRouteModal> get appRoutes => [
        splash,
        // welcome,
        home,
        search,
        darziProfile,
        permission,
        adminHome,
        login,
        adminLogin,
        darziJoin,
        darziHome,
        darziShop,
      ];
  static final directUrl = DirectUrlMiddleware();

  final splash = AppRouteModalSimple(
    name: '/',
    page: () => const SplashScreen(),
  );
  final home = AppRouteModalSimple(
    name: '/home',
    page: () => const HomeScreen(),
    binding: HomeBinding(),
    middlewares: [directUrl],
  );
  final search = AppRouteModalSimple(
    name: '/search',
    page: () => const SearchScreen(),
    binding: SearchBinding(),
    middlewares: [directUrl],
  );
  final darziProfile = AppRouteModalData<DarziInfo>(
    name: '/darzi_profile',
    page: (data) => DarziProfileScreen(data: data),
    onErrorData: () => DarziInfo.fromJson({"random": ''}),
    binding: DarziProfileBinding(),
    middlewares: [directUrl],
  );
  final permission = AppRouteModalSimple(
    name: '/permission',
    page: () => const LocationPermissionScreen(),
    middlewares: [directUrl, MyApp.middlewar.location],
  );

  final adminHome = AppRouteModalSimple(
      name: '/admin/home',
      page: () => const AdminHomeScreen(),
      binding: AdminHomeBinding(),
      middlewares: [Middleware.login]);

  final login = AppRouteModalSimple(
    name: '/login',
    page: () => const AuthScreen(),
    binding: AuthBinding(),
  );

  // Old links still open the same sign-in page.
  final adminLogin = AppRouteModalSimple(
    name: '/admin/login',
    page: () => const AuthScreen(),
    binding: AuthBinding(),
  );

  final darziJoin = AppRouteModalSimple(
    name: '/darzi/join',
    page: () => const AuthScreen(),
    binding: AuthBinding(),
  );

  final darziHome = AppRouteModalSimple(
    name: '/darzi/home',
    page: () => const DarziShopScreen(),
    binding: DarziShopBinding(),
    middlewares: [Middleware.darzi],
  );

  final darziShop = AppRouteModalSimple(
    name: '/darzi/shop',
    page: () => const DarziShopScreen(),
    binding: DarziShopBinding(),
    middlewares: [Middleware.darzi],
  );
}
