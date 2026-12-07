import 'package:darzi_nearby/api/darzi_nearby_api.dart';
import 'package:flutter/foundation.dart';

class DarziApi extends MyApi {
  DarziApi(super.api);

  static const String statusKey = DarziRecord.statusKey;
  static const String emailKey = DarziRecord.emailKey;
  static const String createdAtKey = DarziRecord.createdAtKey;

  CollectionReference get _coll => api.firestore.collection('darzi');
  DocumentReference _darziDoc(String uid) => _coll.doc(uid);

  // ── Customer side ──────────────────────────────────────────────────

  Future<Iterable<Map<String, dynamic>>> get _approvedDarzi async {
    final snapshot =
        await _coll.where(statusKey, isEqualTo: DarziStatus.approved).get();
    return snapshot.docs.map((e) => e.data() as Map<String, dynamic>);
  }

  Future<List<DarziInfo>> getDarziByName(String darziName) async {
    try {
      final allDarzi = await _approvedDarzi;
      final res = <DarziInfo>[];
      darziName = darziName.toLowerCase();
      for (var darzi in allDarzi) {
        try {
          String name = darzi[DarziInfoBasicK.fullname] ?? '';
          if (name.toLowerCase().contains(darziName)) {
            res.add(DarziInfo.fromJson(darzi));
          }
        } catch (e) {
          debugPrint("Skipping invalid darzi: $e");
        }
      }
      return res;
    } catch (e) {
      debugPrint("getDarziByName failed: $e");
      return [];
    }
  }

  Future<List<DarziInfoWithDistance>> getDarziByCordinates(
      Cordinates cordinates) async {
    try {
      final allDarzi = await _approvedDarzi;
      final res = <DarziInfoWithDistance>[];
      for (var darzi in allDarzi) {
        try {
          final dCor = Cordinates.fromJson(darzi[DarziInfoBasicK.cordinates]);
          final distance = cordinates.distance(dCor);
          if (distance <= 2500) {
            res.add(DarziInfoWithDistance(DarziInfo.fromJson(darzi), distance));
          }
        } catch (e) {
          debugPrint("Skipping invalid darzi: $e");
        }
      }
      return res;
    } catch (e) {
      debugPrint("getDarziByCordinates failed: $e");
      return [];
    }
  }

  // ── Darzi (shop owner) side ────────────────────────────────────────

  /// The signed-in darzi's own shop, or null if they haven't created it yet.
  Future<DarziRecord?> getMyShop() async {
    final user = api.login.logedInUser;
    if (user == null) throw 'Please sign in first';
    final snap = await _darziDoc(user.uid).get();
    if (!snap.exists) return null;
    return DarziRecord.fromJson(snap.data() as Map<String, dynamic>);
  }

  /// Creates or updates the signed-in darzi's shop. A new shop starts as
  /// pending; editing keeps the current review status.
  Future<DarziRecord> saveMyShop(DarziInfoAdd shop) async {
    final user = api.login.logedInUser;
    if (user == null) throw 'Please sign in first';
    try {
      final data = DarziInfoAdd.uid(user.uid, shop);
      final imageUrl = await _addDarziImage(data.userImgFile, data);
      final services = await _addServicesImages(data.serviceAdds, data);
      final gallery = await _addOptionalImages(data.optionalMedia, data);
      final darzi = DarziInfo.basic(
        basic: data,
        userImgUrl: imageUrl,
        optionalImages: gallery,
        services: services,
      );

      final ref = _darziDoc(user.uid);
      final existing = await ref.get();
      final json = darzi.toDbJson;
      json[emailKey] = user.email ?? '';
      if (existing.exists) {
        final old = existing.data() as Map<String, dynamic>;
        json[statusKey] = old[statusKey] ?? DarziStatus.pending;
        await ref.update(json);
      } else {
        json[statusKey] = DarziStatus.pending;
        json[createdAtKey] = FieldValue.serverTimestamp();
        await ref.set(json);
      }
      return (await getMyShop())!;
    } catch (e) {
      throw handleError(e, 'Shop profile not saved');
    }
  }

  // ── Admin side ─────────────────────────────────────────────────────

  Future<List<DarziRecord>> getAllForAdmin() async =>
      adminOnly<List<DarziRecord>>((_) async {
        final snapshot = await _coll.get();
        final res = <DarziRecord>[];
        for (final doc in snapshot.docs) {
          try {
            res.add(DarziRecord.fromJson(doc.data() as Map<String, dynamic>));
          } catch (e) {
            debugPrint("Skipping invalid darzi ${doc.id}: $e");
          }
        }
        res.sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
        return res;
      });

  Future<void> setStatus(String darziUid, String status) async =>
      adminOnly<void>((_) async {
        try {
          await _darziDoc(darziUid).update({statusKey: status});
        } catch (e) {
          throw handleError(e, 'Status not updated');
        }
      });

  Future<String?> removeDarzi(String darziUid) async =>
      adminOnly<String?>((_) async {
        try {
          await _darziDoc(darziUid).delete();
          return null;
        } catch (e) {
          return handleError(e, "Darzi not removed");
        }
      });

  // ── Image uploads ──────────────────────────────────────────────────

  static final SettableMetadata metadata =
      SettableMetadata(contentType: 'image/jpeg');

  Future<ImageUrl> _addDarziImage(
      FileOrImgUrl val, DarziInfoBasic darzi) async {
    if (val.isFile || val.isXFile || val.isCroppedFile) {
      try {
        final storageRef =
            api.storage.ref().child('profile_pic').child('${darzi.uid}.jpg');
        await storageRef.putData((await val.data)!, metadata);
        return ImageUrl(await storageRef.getDownloadURL());
      } catch (e) {
        debugPrint("Profile upload failed: $e");
        throw "Unable to upload image";
      }
    }
    return ImageUrl(val.imgStringValue);
  }

  Future<ServiceInfo> _addServiceImage(
      ServiceInfoAdd data, DarziInfoBasic darzi) async {
    final imgFile = data.serviceImageFile;
    String path = imgFile.imgStringValue;
    if (imgFile.isFile || imgFile.isXFile || imgFile.isCroppedFile) {
      final imageName = '${darzi.uid}_${data.serviceName.value}.jpg';
      final ref = api.storage.ref().child('service_images/$imageName');
      await ref.putData((await imgFile.data)!, metadata);
      path = await ref.getDownloadURL();
    }
    return ServiceInfo(
      serviceName: data.serviceName,
      description: data.description,
      serviceImageUrl: path,
    );
  }

  Future<List<ServiceInfo>> _addServicesImages(
      List<ServiceInfoAdd> data, DarziInfoBasic darzi) {
    return Future.wait(data.map((s) => _addServiceImage(s, darzi)));
  }

  Future<List<String>> _addOptionalImages(
      List<FileOrImgUrl> data, DarziInfoBasic darzi) {
    final images = data.take(5).toList();
    return Future.wait([
      for (var i = 0; i < images.length; i++)
        _addOptionalImage(images[i], darzi, i),
    ]);
  }

  Future<String> _addOptionalImage(
      FileOrImgUrl data, DarziInfoBasic darzi, int count) async {
    if (data.isFile || data.isXFile || data.isCroppedFile) {
      final ref =
          api.storage.ref().child('optional_images/${darzi.uid}_$count.jpg');
      await ref.putData((await data.data)!, metadata);
      return ref.getDownloadURL();
    }
    return data.imgStringValue;
  }
}
