import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';

abstract class ReportRepository {
  Stream<List<Report>> watch();
  Stream<List<Report>> watchAll();
  Future<void> create(Report report);
  Future<void> setStatus(String id, ReportStatus status);
}

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reports');

  List<Report> _list(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(_fromDoc).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<Report>> watch() => _col.where('uid', isEqualTo: _uid).snapshots().map(_list);

  @override
  Stream<List<Report>> watchAll() => _col.snapshots().map(_list);

  @override
  Future<void> create(Report r) => _col.add({
    'uid': _uid,
    'facilityName': r.facilityName,
    'category': r.category.name,
    'description': r.description,
    'status': r.status.name,
    'createdAt': Timestamp.fromDate(r.createdAt),
  });

  @override
  Future<void> setStatus(String id, ReportStatus s) =>
      _col.doc(id).update({'status': s.name, 'times.${s.name}': FieldValue.serverTimestamp()});

  Report _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final Map t = d['times'] is Map ? d['times'] as Map : {};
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
      times: {
        for (final s in ReportStatus.values)
          if (t[s.name] is Timestamp) s: (t[s.name] as Timestamp).toDate(),
      },
    );
  }
}