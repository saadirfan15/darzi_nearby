import 'package:darzi_nearby/darzi_nearby.dart';

enum AdminScreenState { loading, error, completed }

class AdminHomeController extends GetxController {
  final state = AdminScreenState.loading.obs;
  final error = ''.obs;
  final records = <DarziRecord>[].obs;

  /// Which list is shown: pending, approved or rejected.
  final tab = DarziStatus.pending.obs;
  final query = ''.obs;
  final searchText = TextEditingController();

  /// UIDs with an action in progress, so their buttons show a spinner.
  final busy = <String>{}.obs;

  final _areaCache = <String, String>{};

  /// Sidebar selection: overview, pending, approved or rejected.
  final section = 'overview'.obs;
  final searchFocus = FocusNode();

  void openSection(String s) {
    section.value = s;
    tab.value = s == 'overview' ? DarziStatus.pending : s;
  }

  /// First name from the admin email, e.g. saad@gmail.com -> Saad.
  String get adminName {
    final p = adminEmail.split('@').first.replaceAll(RegExp(r'[^A-Za-z]'), '');
    return p.isEmpty ? 'Admin' : p[0].toUpperCase() + p.substring(1);
  }

  DateTime? get oldestPending {
    DateTime? oldest;
    for (final r in records) {
      final d = r.createdAt;
      if (r.isPending && d != null && (oldest == null || d.isBefore(oldest))) {
        oldest = d;
      }
    }
    return oldest;
  }

  String get adminEmail => server.login.logedInUser?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    searchText.dispose();
    searchFocus.dispose();
    super.onClose();
  }

  Future<void> load() async {
    state.value = AdminScreenState.loading;
    try {
      await SearchArea().init();
      final res = await server.darzi.getAllForAdmin();
      records.assignAll(res);
      state.value = AdminScreenState.completed;
    } catch (e) {
      error.value = e.toString();
      state.value = AdminScreenState.error;
    }
  }

  int count(String status) => records.where((r) => r.status == status).length;

  int get serviceCount => records
      .where((r) => r.isApproved)
      .fold(0, (sum, r) => sum + r.info.services.length);

  List<DarziRecord> get visible {
    final q = query.value.trim().toLowerCase();
    return records.where((r) {
      if (r.status != tab.value) return false;
      if (q.isEmpty) return true;
      return r.info.fullname.value.toLowerCase().contains(q) ||
          r.email.toLowerCase().contains(q) ||
          areaOf(r).toLowerCase().contains(q);
    }).toList();
  }

  String areaOf(DarziRecord r) => _areaCache.putIfAbsent(r.info.uid, () {
        try {
          return SearchArea().nearestArea(r.info.cordinates).pakistanArea.name;
        } catch (_) {
          return 'Lahore';
        }
      });

  /// Most offered services among live shops.
  List<MapEntry<String, int>> get topServices {
    final counts = <String, int>{};
    for (final r in records.where((r) => r.isApproved)) {
      for (final s in r.info.services) {
        final name = s.serviceName.value.trim();
        if (name.isEmpty) continue;
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  /// Live shops grouped by nearest area.
  List<MapEntry<String, int>> get byArea {
    final counts = <String, int>{};
    for (final r in records.where((r) => r.isApproved)) {
      final a = areaOf(r);
      counts[a] = (counts[a] ?? 0) + 1;
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  Future<void> setStatus(DarziRecord r, String status) async {
    final uid = r.info.uid;
    if (busy.contains(uid)) return;
    busy.add(uid);
    try {
      await server.darzi.setStatus(uid, status);
      final i = records.indexWhere((e) => e.info.uid == uid);
      if (i != -1) {
        records[i] = DarziRecord(
          info: r.info,
          status: status,
          email: r.email,
          createdAt: r.createdAt,
        );
      }
      final name = r.info.fullname.value;
      showGlassMessage(
        switch (status) {
          DarziStatus.approved => '$name is now live for customers.',
          DarziStatus.rejected => '$name is hidden from customers.',
          _ => 'Status updated.',
        },
        isError: false,
      );
    } catch (e) {
      showGlassMessage(e.toString());
    } finally {
      busy.remove(uid);
    }
  }

  Future<void> delete(DarziRecord r) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GlassColors.strokeStrong),
        ),
        title: Text('Delete this shop?', style: GlassText.h2),
        content: Text(
          '${r.info.fullname.value} will be removed for good. The darzi can '
          'create a new profile later.',
          style: GlassText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel',
                style: GlassText.style(
                    size: 14, weight: FontWeight.w600, color: GlassColors.muted)),
          ),
          SoftButton(
            label: 'Delete',
            icon: Icons.delete_outline,
            tone: GlassColors.rose,
            background: GlassColors.soft(GlassColors.rose),
            onPressed: () => Get.back(result: true),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final uid = r.info.uid;
    busy.add(uid);
    final res = await server.darzi.removeDarzi(uid);
    busy.remove(uid);
    if (res != null) {
      showGlassMessage(res);
    } else {
      records.removeWhere((e) => e.info.uid == uid);
      showGlassMessage('Shop deleted.', isError: false);
    }
  }

  void view(DarziRecord r) => MyApp.routes.darziProfile.toNamed(r.info);

  Future<void> signOut() async {
    await server.login.logout();
    MyApp.routes.adminLogin.offAllNamed();
  }
}
