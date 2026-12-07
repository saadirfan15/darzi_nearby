import 'package:darzi_nearby/darzi_nearby.dart';

class DarziView extends StatelessWidget {
  const DarziView({super.key, required this.controller});
  final HomeController controller;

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
        case ScreenState.loading:
          return _child(const CircularProgressIndicator(
            color: ColorConfig.primary,
          ));
        case ScreenState.error:
          return _child(Btn(
            titleText: 'Retry',
            height: 50,
            width: 100,
            onTap: () async => controller.updateSearch(),
          ));
        case ScreenState.completed:
          final data = controller.filteredDarzis;
          if (data.isEmpty) {
            final filtering = controller.selectedFilter.value != 0;
            final hasLocation = controller.location.value != null;
            return _child(Text(
              filtering && !hasLocation
                  ? 'Select a location to filter by distance'
                  : 'No Darzi Found',
              style: const TextStyle(color: ColorConfig.textSecondary),
            ));
          } else {
            return SliverList.builder(
              itemCount: data.length,
              itemBuilder: (context, index) => DarziTile(
                data[index],
                onTap: () => onTap(data[index].darziInfo),
              ),
            );
          }
      }
    });
  }

  onTap(DarziInfo data) {
    MyApp.routes.darziProfile.toNamed(data);
  }
}
