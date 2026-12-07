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
        adminLogin,
        darziJoin,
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

  final adminLogin = AppRouteModalSimple(
    name: '/admin/login',
    page: () => const LoginScreen(),
    binding: LoginBinding(),
  );

  final darziJoin = AppRouteModalSimple(
    name: '/darzi/join',
    page: () => const DarziJoinScreen(),
    binding: DarziJoinBinding(),
  );

  final darziShop = AppRouteModalSimple(
    name: '/darzi/shop',
    page: () => const DarziShopScreen(),
    binding: DarziShopBinding(),
    middlewares: [Middleware.darzi],
  );
}
