import 'package:darzi_nearby/darzi_nearby.dart';

/// Sends a user to the right home screen for their role.
class Session {
  static final role = RxnString();

  /// Looks up the signed-in user's role and opens their home.
  /// Customers and visitors go to the customer app.
  static Future<void> goHome() async {
    role.value = await server.login.getRole();
    switch (role.value) {
      case AppRole.admin:
        MyApp.routes.adminHome.offAllNamed();
      case AppRole.darzi:
        MyApp.routes.darziHome.offAllNamed();
      default:
        await openCustomerApp();
    }
  }

  /// Opens the customer home, asking for location first if needed.
  static Future<void> openCustomerApp() async {
    if (Location.position == null && await Location.isPermissionGranted) {
      await Location.getLocation;
    }
    if (Location.position == null && !await Location.isPermissionGranted) {
      MyApp.routes.permission.offAllNamed();
    } else {
      MyApp.routes.home.offAllNamed();
    }
  }

  static Future<void> signOut() async {
    await server.login.logout();
    role.value = null;
    MyApp.routes.login.offAllNamed();
  }
}
