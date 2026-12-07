import 'package:darzi_nearby/darzi_nearby.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeController>(HomeController(), permanent: true);
    if (!Get.isRegistered<MySearchController>()) {
      Get.put<MySearchController>(MySearchController(), permanent: true);
    }
  }
}
