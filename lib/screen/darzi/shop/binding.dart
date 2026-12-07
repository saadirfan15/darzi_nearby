import 'package:darzi_nearby/darzi_nearby.dart';

class DarziShopBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DarziShopController>(DarziShopController());
  }
}
