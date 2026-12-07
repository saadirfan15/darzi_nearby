import 'package:darzi_nearby/darzi_nearby.dart';

/// Sends a darzi who is not signed in to the join screen.
class DarziMiddleware extends MyMiddleware {
  @override
  List<GetMiddleware> get middleware => [this];
  @override
  int? get priority => 2;
  @override
  RouteSettings? redirect(String? route) {
    if (server.auth.currentUser == null) {
      return MyApp.routes.darziJoin.routeSettings();
    }
    return null;
  }
}
