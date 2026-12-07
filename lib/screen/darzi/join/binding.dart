import 'package:darzi_nearby/darzi_nearby.dart';

class DarziJoinBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DarziJoinController>(DarziJoinController());
  }
}
