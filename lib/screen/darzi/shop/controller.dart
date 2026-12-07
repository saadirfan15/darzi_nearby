import 'package:darzi_nearby/darzi_nearby.dart';

/// A service being edited on the shop screen.
class ServiceDraft {
  ServiceDraft(this.name, this.description, [this.imageUrl = '']);
  final String name;
  final String description;

  /// Kept from an existing service so saving does not lose its picture.
  final String imageUrl;
}

class DarziShopController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final lat = TextEditingController();
  final lon = TextEditingController();

  final loading = true.obs;
  final loadError = ''.obs;
  final saving = false.obs;
  final locating = false.obs;
  final record = Rxn<DarziRecord>();
  final avatar = AvatarConfig.items.first.obs;
  final services = <ServiceDraft>[].obs;

  /// Bumped when a text field changes so the customer preview updates.
  final tick = 0.obs;

  String get email => server.login.logedInUser?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    if (Get.currentRoute.startsWith('/darzi/shop')) tab.value = 1;
    for (final t in [name, address, phone, lat]) {
      t.addListener(() => tick.value++);
    }
    load();
  }

  @override
  void onClose() {
    for (final t in [name, phone, address, lat, lon]) {
      t.dispose();
    }
    super.onClose();
  }

  Future<void> load() async {
    loading.value = true;
    loadError.value = '';
    try {
      final r = await server.darzi.getMyShop();
      record.value = r;
      if (r != null) {
        final d = r.info;
        name.text = d.fullname.value;
        phone.text = d.phoneNo.value;
        address.text = d.address.value;
        lat.text = d.cordinates.lat.toStringAsFixed(6);
        lon.text = d.cordinates.lon.toStringAsFixed(6);
        if (d.userImgUrl.value.isNotEmpty) avatar.value = d.userImgUrl.value;
        services.assignAll(d.services.map((s) => ServiceDraft(
            s.serviceName.value, s.description.value, s.serviceImgUrl.value)));
      }
    } catch (e) {
      loadError.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  String? validateName(String? v) => Fullname(v ?? '').isValid == null
      ? null
      : 'Use letters and spaces only, e.g. Usman Gents Tailor';
  String? validatePhone(String? v) {
    final p = PhoneNo(v ?? '');
    if (p.isValid != null) return 'Enter a phone number, e.g. 0345 1122334';
    if (!p.isValidWhatsAppNumber) return 'Use a Pakistani mobile number starting with 03';
    return null;
  }

  String? validateAddress(String? v) => Address(v ?? '').isValid;
  String? validateCoord(String? v) {
    final d = double.tryParse((v ?? '').trim());
    return d == null || d <= 0 ? 'Enter a number' : null;
  }

  Future<void> useMyLocation() async {
    if (locating.value) return;
    locating.value = true;
    try {
      final ok = await Location.getPermission && await Location.getLocation;
      final p = Location.position;
      if (!ok || p == null) {
        showDNMessage('Could not get your location. Please allow location access.');
        return;
      }
      lat.text = p.latitude.toStringAsFixed(6);
      lon.text = p.longitude.toStringAsFixed(6);
    } finally {
      locating.value = false;
    }
  }

  void addService(String serviceName, String description) {
    services.add(ServiceDraft(serviceName.trim(), description.trim()));
  }

  void removeService(int i) => services.removeAt(i);

  Future<void> save() async {
    if (saving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) {
      showDNMessage('Please fix the highlighted fields.');
      return;
    }
    if (services.isEmpty) {
      showDNMessage('Add at least one service, e.g. Shalwar Kameez.');
      return;
    }
    final cord = Cordinates.latLng(lat.text.trim(), lon.text.trim());
    if (!cord.isInLahore) {
      showDNMessage('The location must be inside Lahore. Tap "Use my location" at your shop.');
      return;
    }
    saving.value = true;
    try {
      final shop = DarziInfoAdd(
        uid: '',
        fullname: name.text,
        address: address.text,
        phoneNo: phone.text,
        locationUrl: 'https://maps.google.com/?q=${cord.lat},${cord.lon}',
        cordinates: cord,
        userImgFile: FileOrImgUrl(avatar.value),
        serviceAdds: [
          for (final s in services)
            ServiceInfoAdd(
              serviceName: s.name,
              description: s.description,
              serviceImageFile: FileOrImgUrl(s.imageUrl),
            ),
        ],
        optionalMedia: const [],
      );
      final isNew = record.value == null;
      record.value = await server.darzi.saveMyShop(shop);
      tab.value = 0;
      showDNMessage(
        isNew
            ? 'Shop sent for review. You will go live once it is approved.'
            : 'Shop profile saved.',
        isError: false,
      );
    } catch (e) {
      showDNMessage(e.toString());
    } finally {
      saving.value = false;
    }
  }

  Future<void> signOut() => Session.signOut();

  /// Bottom navigation: 0 home, 1 my shop (edit), 2 account.
  final tab = 0.obs;

  /// Checklist shown on the home tab: (done, text).
  List<(bool, String)> get checklist {
    tick.value; // update while typing
    final hasPhone = PhoneNo(phone.text).isValid == null;
    final hasPlace = (double.tryParse(lat.text) ?? 0) > 0 && address.text.trim().isNotEmpty;
    return [
      (name.text.trim().isNotEmpty, 'Shop name added'),
      (hasPhone && hasPlace, 'WhatsApp and location added'),
      (services.isNotEmpty, 'At least one service'),
      (services.length >= 3, services.length >= 3 ? '3 or more services' : 'Add ${3 - services.length} more service${3 - services.length == 1 ? '' : 's'}'),
    ];
  }

  double get strength {
    final list = checklist;
    return list.where((e) => e.$1).length / list.length;
  }

  String get areaName {
    final c = Cordinates.latLng(lat.text.trim(), lon.text.trim());
    if (c.lat == 0) return 'Not set';
    try {
      return SearchArea().nearestArea(c).pakistanArea.name;
    } catch (_) {
      return 'Lahore';
    }
  }

  void preview() {
    final r = record.value;
    if (r == null) {
      showDNMessage('Save your shop first to see the preview.');
      return;
    }
    MyApp.routes.darziProfile.toNamed(r.info);
  }
}
