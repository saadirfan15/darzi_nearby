import 'package:darzi_nearby/darzi_nearby.dart';

enum ScreenState { loading, error, completed }

class HomeController extends GetxController {
  final searchText = TextEditingController();
  final UserSearchDarzi sd = UserSearchDarzi();
  final SearchArea sa = SearchArea();
  final state = ScreenState.loading.obs;
  bool isLoading = false;
  late final RxList<DarziInfoWithDistance> darizs =
      <DarziInfoWithDistance>[].obs;
  //  late final RxList<DarziInfoWithDistance>  =
  // <DarziInfoWithDistance>[].obs;
  /// Distance filters shown as chips on the home screen.
  /// `null` max distance means "show all".
  static const List<({String label, double? maxMeters})> filters = [
    (label: 'All', maxMeters: null),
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

  final Rx<PakistanAreaWithDistance?> location =
      Rx<PakistanAreaWithDistance?>(null);
  PakistanAreaWithDistance? get currentLocation => Location.position != null
      ? sa.nearestArea(Location.position!.toCordinates)
      : null;
  @override
  void onInit() {
    super.onInit();
    location.value = Location.position != null
        ? sa.nearestArea(Location.position!.toCordinates)
        : null;

    Future.delayed(const Duration(milliseconds: 150))
        .then((value) => _onInit());
  }

  void _onInit() {
    updateSearch();
  }

  Future<void> updateSearch(
      {PakistanAreaWithDistance? data,
      String? name,
      bool clearAll = false}) async {
    try {
      if (!clearAll) {
        data ??= currentLocation;
      } else {
        data = null;
      }
      if (!isLoading) {
        isLoading = true;
        location.value = data;
        state.value = ScreenState.loading;
        if (data != null) {
          // WHEN SOME LOCATION IS HIT
          searchText.text = data.pakistanArea.name;
          final res = await server.darzi
              .getDarziByCordinates(data.pakistanArea.cordinates);
          res.sort((a, b) => a.distance.compareTo(b.distance));
          darizs.assignAll(res);
        } else {
          final sValue = name ?? '';
          searchText.text = sValue;
          final res = await server.darzi.getDarziByName(sValue);
          darizs
              .assignAll(res.map((e) => DarziInfoWithDistance(e, -1)).toList());
        }

        state.value = ScreenState.completed;
        isLoading = false;
      }
    } catch (e) {
      state.value = ScreenState.error;
    }
  }

  Future<void> showCurrentLocation() async =>
      await updateSearch(data: currentLocation);
}
