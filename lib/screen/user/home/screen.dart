import 'package:darzi_nearby/app/icon_config.dart';
import 'package:darzi_nearby/app/utility/hover_tap.dart';
import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:darzi_nearby/screen/user/home/darzi_view.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = Get.find<HomeController>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void toFacebook() => launchUrl(Uri.parse('https://facebook.com'));
  void toInstagram() => launchUrl(Uri.parse('https://instagram.com'));
  void onLoginTap() => MyApp.routes.adminLogin.toNamed();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ColorConfig.bgDark,
      drawer: _drawer,
      body: CustomScrollView(
        slivers: [
          ..._homeAppBar(_searchField),
          _buildFilterChips(),
          DarziView(controller: controller),
        ],
      ),
    );
  }

  Widget get _searchField {
    return Obx(() {
      final searchLoc = controller.location.value;
      final showCancel = searchLoc != null;

      return HoverTap(
        onTap: MyApp.routes.search.toNamed,
        borderRadius: 14,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: ColorConfig.bgInput,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: ColorConfig.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              const Icon(Icons.location_on_outlined,
                  color: ColorConfig.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.searchText.text.isEmpty
                      ? 'Search location...'
                      : controller.searchText.text,
                  style: TextStyle(
                    color: controller.searchText.text.isEmpty
                        ? ColorConfig.textHint
                        : ColorConfig.textPrimary,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showCancel)
                HoverTap(
                  onTap: () => controller.updateSearch(clearAll: true),
                  borderRadius: 8,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child:
                        Icon(Icons.cancel, color: ColorConfig.error, size: 18),
                  ),
                ),
              HoverTap(
                onTap: () => controller.showCurrentLocation(),
                borderRadius: 8,
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: ColorConfig.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.my_location_rounded,
                      color: ColorConfig.primary, size: 18),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  SliverToBoxAdapter _buildFilterChips() {
    return SliverToBoxAdapter(
      child: Container(
        color: ColorConfig.bgDark,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Obx(() => Row(
                children: List.generate(HomeController.filters.length, (index) {
                  final isSelected = controller.selectedFilter.value == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: HoverTap(
                      onTap: () => controller.selectedFilter.value = index,
                      borderRadius: 20,
                      hoverColor: ColorConfig.primary.withValues(alpha: 0.1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isSelected ? ColorConfig.gradient : null,
                          color: isSelected ? null : ColorConfig.bgCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : ColorConfig.divider,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: ColorConfig.primary
                                        .withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        child: Text(
                          HomeController.filters[index].label,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : ColorConfig.textSecondary,
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              )),
        ),
      ),
    );
  }

  SliverAppBar _homeTitleAppbar() {
    return SliverAppBar(
      backgroundColor: ColorConfig.bgDark,
      shadowColor: Colors.transparent,
      floating: true,
      pinned: false,
      toolbarHeight: 70,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: HoverTap(
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          borderRadius: 50,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ColorConfig.bgCard,
              border: Border.all(
                color: ColorConfig.primary.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(6),
            child: Image.asset(IconConfig.logo, fit: BoxFit.contain),
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            'Darzi Nearby',
            style: TextStyle(
              color: ColorConfig.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          Text(
            'Find the perfect tailor near you',
            style: TextStyle(
              color: ColorConfig.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        HoverTap(
          onTap: toInstagram,
          borderRadius: 8,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Image.asset(IconConfigX.instagram, height: 26, width: 26),
          ),
        ),
        HoverTap(
          onTap: toFacebook,
          borderRadius: 8,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Image.asset(IconConfigX.facebook, height: 26, width: 26),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: IconButton(
            tooltip: 'Menu',
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.menu_rounded,
                color: ColorConfig.primary, size: 26),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: ColorConfig.divider),
      ),
    );
  }

  SliverAppBar _homeSearchArea(Widget textField) {
    return SliverAppBar(
      backgroundColor: ColorConfig.bgDark,
      shadowColor: Colors.transparent,
      expandedHeight: 0,
      floating: false,
      pinned: true,
      scrolledUnderElevation: 0,
      leadingWidth: 0,
      leading: const SizedBox.shrink(),
      titleSpacing: 12,
      title: textField,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: ColorConfig.divider),
      ),
    );
  }

  Widget get _drawer {
    void closeThen(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    Widget item(IconData icon, String title, VoidCallback onTap) => ListTile(
          leading: Icon(icon, color: ColorConfig.primary),
          title: Text(title),
          tileColor: Colors.transparent,
          onTap: () => closeThen(onTap),
        );

    return Drawer(
      backgroundColor: ColorConfig.bgCard,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  Image.asset(IconConfig.logo, height: 48, width: 48),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Darzi Nearby',
                      style: TextStyle(
                        color: ColorConfig.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            item(Icons.home_outlined, 'Home', () {}),
            item(Icons.search_rounded, 'Search area',
                MyApp.routes.search.toNamed),
            item(Icons.my_location_rounded, 'Use my location',
                controller.showCurrentLocation),
            item(Icons.list_alt_rounded, 'Show all darzi',
                () => controller.updateSearch(clearAll: true)),
            const Divider(height: 1),
            item(Icons.storefront_outlined, 'Join as darzi',
                MyApp.routes.darziJoin.toNamed),
            item(
                Icons.admin_panel_settings_outlined, 'Admin login', onLoginTap),
            item(Icons.info_outline_rounded, 'About', _showAbout),
          ],
        ),
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Darzi Nearby',
      applicationVersion: '1.0.0',
      applicationIcon: Image.asset(IconConfig.logo, height: 40, width: 40),
      children: const [
        Text('Find tailors near you, see their services and contact them '
            'on WhatsApp.'),
      ],
    );
  }

  List<Widget> _homeAppBar(Widget textField) => [
        _homeTitleAppbar(),
        _homeSearchArea(textField),
      ];
}
