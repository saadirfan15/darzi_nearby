import 'package:darzi_nearby/darzi_nearby.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _items = [
    DNNavItem(Icons.home_outlined, 'Home'),
    DNNavItem(Icons.search, 'Search'),
    DNNavItem(Icons.map_outlined, 'Map'),
    DNNavItem(Icons.person_outline, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HomeController>();
    final wide = DN.wide(context);
    return Obx(() {
      final i = c.tab.value;
      final body = IndexedStack(index: i, children: [
        HomeTab(c: c),
        AreaSearchView(onPick: c.chooseArea, onUseLocation: c.showCurrentLocation, showToggle: !wide),
        MapTab(c: c),
        const AccountTab(),
      ]);
      if (wide) {
        return Scaffold(
          body: Column(children: [
            DNTopBar(
              items: _items,
              index: i,
              onTap: (v) => c.tab.value = v,
              trailing: server.login.isLoggedIn
                  ? null
                  : DNButton(label: 'Sign in', height: 44, onPressed: () => MyApp.routes.login.toNamed()),
            ),
            Expanded(child: body),
          ]),
        );
      }
      return Scaffold(
        body: body,
        bottomNavigationBar: DNBottomNav(items: _items, index: i, onTap: (v) => c.tab.value = v),
      );
    });
  }
}
