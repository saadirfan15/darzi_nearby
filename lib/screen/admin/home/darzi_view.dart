import 'package:darzi_nearby/darzi_nearby.dart';

class AdminDarziView extends StatelessWidget {
  const AdminDarziView({super.key, required this.controller});
  final AdminHomeController controller;

  _child(Widget child) {
    return SliverFillRemaining(
      child: Center(child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;

      switch (state) {
        case AdminScreenState.loading:
          return _child(const CircularProgressIndicator(
            color: ColorConfig.primary,
          ));
        case AdminScreenState.error:
          return _child(Btn(
            titleText: 'Retry',
            height: 50,
            width: 100,
            onTap: () async =>
                controller.updateSearch(controller.searchText.text),
          ));
        case AdminScreenState.completed:
          final data = controller.darizs; // .value hata diya
          if (data.isEmpty) {
            return _child(const Text(
              'No Darzi Found',
              style: TextStyle(color: ColorConfig.textSecondary),
            ));
          } else {
            return SliverList.builder(
              itemCount: data.length,
              itemBuilder: (context, index) => AdminDarziTile(
                data[index],
                onEditTap: onEditTap,
                onRemoveTap: onRemoveTap,
              ),
            );
          }
      }
    });
  }

  onEditTap(DarziInfo data) {
    MyApp.routes.adminEditDarziProfile.toNamed(data);
  }

  onRemoveTap(DarziInfo data) async {
    Get.defaultDialog(
      backgroundColor: ColorConfig.bgCard,
      title: 'Confirmation',
      middleText: 'Are you sure you want to delete?',
      titleStyle: const TextStyle(color: ColorConfig.textPrimary),
      middleTextStyle: const TextStyle(color: ColorConfig.textSecondary),
      actions: [
        Btn(
          titleText: 'Yes',
          onTap: () async {
            try {
              await controller.removeDarzi(data);
              Get.back();
            } catch (e) {
              Get.back();
              rethrow;
            }
          },
        ),
        TextButton(
          onPressed: () => Get.back(),
          child: const Text(
            'No',
            style: TextStyle(color: ColorConfig.textSecondary),
          ),
        ),
      ],
    );
  }
}
