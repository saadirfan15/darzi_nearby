import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:darzi_nearby/models/models.dart';

/// Who a signed-in account belongs to. Decides which home they land on.
class AppRole {
  static const customer = 'customer';
  static const darzi = 'darzi';
  static const admin = 'admin';
}

/// Review state of a darzi shop. Only [approved] shops are shown to customers.
class DarziStatus {
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
}

/// A darzi profile together with its review status and owner email.
class DarziRecord {
  DarziRecord({
    required this.info,
    required this.status,
    required this.email,
    this.createdAt,
  });

  static const String statusKey = 'status';
  static const String emailKey = 'email';
  static const String createdAtKey = 'created_at';

  factory DarziRecord.fromJson(Map<String, dynamic> json) {
    final created = json[createdAtKey];
    return DarziRecord(
      info: DarziInfo.fromJson(json),
      status: json[statusKey] ?? DarziStatus.pending,
      email: json[emailKey] ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  final DarziInfo info;
  final String status;
  final String email;
  final DateTime? createdAt;

  bool get isPending => status == DarziStatus.pending;
  bool get isApproved => status == DarziStatus.approved;
  bool get isRejected => status == DarziStatus.rejected;
}
