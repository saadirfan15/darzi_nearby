import 'package:darzi_nearby/darzi_nearby.dart';

/// Standalone "choose an area" page (same view as the Search tab).
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<MySearchController>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: DN.bg,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(child: DNIconButton(icon: Icons.chevron_left, tooltip: 'Back', onPressed: Get.back)),
        ),
        leadingWidth: 68,
        actions: const [ThemeToggle(), SizedBox(width: 16)],
      ),
      body: AreaSearchView(
        onPick: (a) {
          if (Get.isRegistered<HomeController>()) Get.find<HomeController>().chooseArea(a);
          Get.back();
        },
        onUseLocation: s.useCurrentLocation,
      ),
    );
  }
}
