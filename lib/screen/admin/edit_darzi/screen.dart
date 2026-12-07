import 'package:darzi_nearby/app/icon_config.dart';
import 'package:darzi_nearby/app/utility/image_picker.dart';
import 'package:darzi_nearby/darzi_nearby.dart';
import 'package:darzi_nearby/screen/admin/add_darzi/select_avatar.dart';

class EditDarziScreen extends StatefulWidget {
  const EditDarziScreen({
    super.key,
    required this.darziInfo,
  });

  final DarziInfo darziInfo;

  @override
  State<EditDarziScreen> createState() => _EditDarziScreenState();
}

class _EditDarziScreenState extends State<EditDarziScreen> {
  final controller = Get.find<EditDarziController>();

  @override
  void initState() {
    controller.onScreenInit(widget.darziInfo);
    super.initState();
  }

  void _setAvatar() {
    Get.back();
    Get.to(() => SelectAvatar(
        setAvatar: (val) =>
            controller.form.darziImage.value = FileOrImgUrl(val)));
  }

  void _uploadDImage() async {
    Get.back();
    final image =
        await MyImagePicker().getImage(maxSize: 200, context: context);
    if (image != null) {
      controller.form.darziImage.value = FileOrImgUrl(image);
    }
  }

  void _uploadDarziImage() {
    Get.bottomSheet(BottomSheet(
        onClosing: () {},
        enableDrag: false,
        showDragHandle: false,
        backgroundColor: Colors.white,
        builder: (context) => Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyTile(
                    icon: IconConfigX.user,
                    text: 'Upload Avatar',
                    onTap: _setAvatar,
                  ),
                  MyTile(
                    icon: IconConfigX.gallery,
                    text: 'Upload Image',
                    onTap: _uploadDImage,
                  ),
                ],
              ),
            )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Btn.floating(
        titleText: 'Save Changes',
        onTap: () => controller.editDarzi(widget.darziInfo),
      ),
      appBar: AppBar(
        title: const Text(
          "Edit Darzi",
          style: MyTextStyles.r24LightBrown,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImageUploader.profile(
              controller.form.darziImage,
              onTap: _uploadDarziImage,
            ),
            DarziOptionalUploadImages(
              images: controller.form.darziMediaImages,
            ),
            Form(
              key: controller.form.key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyInputField(controller.form.fullname),
                  MyInputField(controller.form.phoneNo),
                  MyInputField(controller.form.address),
                  MyInputField(controller.form.addressUrl),
                  Row(
                    children: [
                      Expanded(
                        child: MyInputField(controller.form.latitude),
                      ),
                      Expanded(
                        child: MyInputField(controller.form.longitude),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const HeaderTile(title: 'Services'),
                  Obx(() {
                    final service = controller.form.service;
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children:
                            List.generate(service.data.length + 1, (index) {
                          if (index == service.data.length) {
                            return ServiceFormHeaderTile.add(
                              index,
                              service.add,
                              onTileTap: service.add,
                            );
                          }
                          return ServiceFormTile(
                            items: service,
                            count: index,
                          );
                        }));
                  }),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 300),
          ],
        ),
      ),
    );
  }
}
