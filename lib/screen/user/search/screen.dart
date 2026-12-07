import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:url_launcher/url_launcher.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = Get.find<MySearchController>();

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      controller.search('');
    });
    super.initState();
  }

  void _onChanged(String val) {
    controller.search(val);
  }

  void onTap(PakistanAreaWithDistance data) {
    Get.find<HomeController>().updateSearch(data: data);
    Get.back();
  }

  Future<void> _openInGoogleMaps() async {
    final position = Location.position;
    String url;
    if (position != null) {
      url =
          'https://www.google.com/maps/search/tailor+near+me/@${position.latitude},${position.longitude},14z';
    } else {
      url = 'https://www.google.com/maps/search/tailor+near+me';
    }
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Utility.showError('Could not open Google Maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.bgDark,
      appBar: AppBar(
        backgroundColor: ColorConfig.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ColorConfig.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Select Location',
          style: TextStyle(
            color: ColorConfig.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Search Bar ──────────────────────────────────────────
          _searchBar(_onChanged),
          const SizedBox(height: 12),

          // ── Use Current Location ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: controller.useCurrentLocation,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: ColorConfig.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ColorConfig.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.my_location_rounded,
                        color: ColorConfig.primary, size: 20),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Use Current Location',
                          style: TextStyle(
                            color: ColorConfig.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Automatically detect your location',
                          style: TextStyle(
                            color: ColorConfig.textHint,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ── Open in Google Maps ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: _openInGoogleMaps,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A3A2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ColorConfig.success.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.map_rounded,
                        color: ColorConfig.success, size: 20),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Open in Google Maps',
                          style: TextStyle(
                            color: ColorConfig.success,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Find tailors on Google Maps near you',
                          style: TextStyle(
                            color: ColorConfig.textHint,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Icon(Icons.open_in_new_rounded,
                        color: ColorConfig.success, size: 16),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Results Header ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: ColorConfig.bgSurface,
            child: const Text(
              'Nearby Areas',
              style: TextStyle(
                color: ColorConfig.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // ── Areas List ──────────────────────────────────────────
          Expanded(
            child: Obx(() {
              return ListView.builder(
                itemCount: controller.pakistanAreas.length,
                itemBuilder: (context, index) =>
                    _areaTile(controller.pakistanAreas[index]),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _areaTile(PakistanAreaWithDistance area) {
    return Column(
      children: [
        ListTile(
          tileColor: ColorConfig.bgDark,
          onTap: () => onTap(area),
          leading: const Icon(
            Icons.location_on_outlined,
            color: ColorConfig.textHint,
            size: 20,
          ),
          title: Text(
            area.pakistanArea.name,
            style: const TextStyle(
              color: ColorConfig.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: area.isValidDistance
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorConfig.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    area.toKm,
                    style: const TextStyle(
                      color: ColorConfig.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : null,
        ),
        Divider(height: 0, color: ColorConfig.divider),
      ],
    );
  }

  Padding _searchBar(void Function(String value) onChanged) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        onChanged: onChanged,
        autofocus: true,
        style: const TextStyle(color: ColorConfig.textPrimary),
        decoration: InputDecoration(
          fillColor: ColorConfig.bgInput,
          filled: true,
          hintText: 'Search area...',
          hintStyle: const TextStyle(color: ColorConfig.textHint),
          prefixIcon: const Icon(Icons.search, color: ColorConfig.textHint),
          border: _border,
          errorBorder: _border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConfig.primary,
              width: 1.5,
            ),
          ),
          enabledBorder: _border,
          disabledBorder: _border,
          focusedErrorBorder: _border,
        ),
      ),
    );
  }
}

OutlineInputBorder get _border => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(
        color: Color(0xFF1E293B),
        width: 1,
      ),
    );
