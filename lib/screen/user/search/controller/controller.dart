import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:geolocator/geolocator.dart';

extension PositionX on Position {
  Cordinates get toCordinates {
    return Cordinates.latLng(
      latitude,
      longitude,
    );
  }
}

class MySearchController extends GetxController {
  final _searchAreas = SearchArea();

  RxList<PakistanAreaWithDistance> pakistanAreas =
      <PakistanAreaWithDistance>[].obs;

  void search(String val) {
    // if (Location.position == null) {
    // MyApp.routes.permission.offAllNamed();
    // } else {
    try {
      final areas = _searchAreas.search(
        val,
        Location.position == null
            ? null
            : Cordinates.latLng(
                Location.position!.latitude,
                Location.position!.longitude,
              ),
      );
      pakistanAreas.assignAll(areas);
    } catch (e) {
      debugPrint("ERROR ON SEARCH $e");
    }

    // }
  }

  Future<void> useCurrentLocation() async {
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().showCurrentLocation();
    }
    if (Get.currentRoute == MyApp.routes.search.name) Get.back();
  }
}
