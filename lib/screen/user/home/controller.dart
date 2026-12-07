import 'package:darzi_nearby/darzi_nearby.dart';

enum ScreenState { loading, error, completed }

class HomeController extends GetxController {
  final searchText = TextEditingController();
  final SearchArea sa = SearchArea();
  final state = ScreenState.loading.obs;
  bool isLoading = false;
  final darizs = <DarziInfoWithDistance>[].obs;

  /// Bottom navigation: 0 home, 1 search area, 2 map, 3 account.
  final tab = 0.obs;

  /// Distance filters shown as chips. `null` means "show all".
  static const List<({String label, double? maxMeters})> filters = [
    (label: 'All nearby', maxMeters: null),
    (label: 'Within 1 km', maxMeters: 1000),
    (label: 'Within 2 km', maxMeters: 2000),
  ];
  final selectedFilter = 0.obs;

  /// Darzi list after applying the selected distance filter.
  List<DarziInfoWithDistance> get filteredDarzis {
    final max = filters[selectedFilter.value].maxMeters;
    if (max == null) return darizs;
    return darizs.where((d) => d.isValidDistance && d.distance <= max).toList();
  }

  /// Area the list is centred on; null when searching by name.
  final location = Rx<PakistanAreaWithDistance?>(null);

  /// True when the list came from a name search, not a location.
  final byName = false.obs;

  PakistanAreaWithDistance? get currentLocation =>
      Location.position != null ? sa.nearestArea(Location.position!.toCordinates) : null;

  /// Centre of the map: the chosen area, or the user's position.
  Cordinates? get mapCenter {
    final area = location.value;
    if (area != null) {
      final p = Location.position;
      // When the area is the user's own nearest area, centre on the user.
      if (p != null && currentLocation?.pakistanArea.name == area.pakistanArea.name) {
        return p.toCordinates;
      }
      return area.pakistanArea.cordinates;
    }
    return Location.position?.toCordinates;
  }

  String get locationLabel {
    final area = location.value;
    if (byName.value) return 'All of Lahore';
    if (area == null) return 'Choose your area';
    return '${area.pakistanArea.name}, Lahore';
  }

  @override
  void onInit() {
    super.onInit();
    location.value = currentLocation;
    Future.delayed(const Duration(milliseconds: 150)).then((_) => updateSearch());
  }

  Future<void> updateSearch({PakistanAreaWithDistance? data, String? name, bool clearAll = false}) async {
    if (isLoading) return;
    try {
      if (clearAll) {
        data = null;
      } else if (name == null) {
        data ??= currentLocation;
      }
      isLoading = true;
      location.value = data;
      state.value = ScreenState.loading;
      if (data != null) {
        byName.value = false;
        searchText.clear();
        final center = (data == currentLocation && Location.position != null)
            ? Location.position!.toCordinates
            : data.pakistanArea.cordinates;
        final res = await server.darzi.getDarziByCordinates(center);
        res.sort((a, b) => a.distance.compareTo(b.distance));
        darizs.assignAll(res);
      } else {
        byName.value = true;
        final res = await server.darzi.getDarziByName(name ?? '');
        final here = Location.position?.toCordinates;
        darizs.assignAll(res.map((e) => here == null
            ? DarziInfoWithDistance(e, -1)
            : DarziInfoWithDistance.byCordinates(e, here)));
        if (here != null) darizs.sort((a, b) => a.distance.compareTo(b.distance));
      }
      state.value = ScreenState.completed;
    } catch (e) {
      state.value = ScreenState.error;
    } finally {
      isLoading = false;
    }
  }

  void searchByName(String name) {
    selectedFilter.value = 0;
    updateSearch(name: name.trim());
  }

  Future<void> showCurrentLocation() async {
    if (!await Location.isPermissionGranted && !await Location.getPermission) {
      showDNMessage('Please allow location access to find darzi near you.');
      return;
    }
    await Location.getLocation;
    await updateSearch(data: currentLocation);
    tab.value = 0;
  }

  void chooseArea(PakistanAreaWithDistance area) {
    updateSearch(data: area);
    tab.value = 0;
  }

  void openProfile(DarziInfo d) => MyApp.routes.darziProfile.toNamed(d);
}
