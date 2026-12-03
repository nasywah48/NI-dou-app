import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';

abstract class ReportRepository {
  Stream<List<Report>> watch();
  Future<void> create(Report report);
}

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reports');

  @override
  Stream<List<Report>> watch() => _col.where('uid', isEqualTo: _uid).snapshots().map((snap) {
    final items = snap.docs.map(_fromDoc).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  });

  @override
  Future<void> create(Report r) => _col.add({
    'uid': _uid,
    'facilityName': r.facilityName,
    'category': r.category.name,
    'description': r.description,
    'status': r.status.name,
    'createdAt': Timestamp.fromDate(r.createdAt),
  });

  Report _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Report(
      id: doc.id,
      facilityName: d['facilityName'] as String? ?? '',
      category: ReportCategory.values.firstWhere(
        (c) => c.name == d['category'],
        orElse: () => ReportCategory.lainnya,
      ),
      description: d['description'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: ReportStatus.values.firstWhere(
        (s) => s.name == d['status'],
        orElse: () => ReportStatus.sent,
      ),
    );
  }
}