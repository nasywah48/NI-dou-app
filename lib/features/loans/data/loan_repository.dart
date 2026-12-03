import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';

abstract class LoanRepository {
  Stream<List<Loan>> watch();
  Future<void> create(Loan loan);
}

class FirestoreLoanRepository implements LoanRepository {
  FirestoreLoanRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('loans');

  @override
  Stream<List<Loan>> watch() {
    if (_uid.isEmpty) return Stream.value(const <Loan>[]);
    return _col.where('uid', isEqualTo: _uid).snapshots().map(
      (s) => s.docs.map(_fromDoc).toList()..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  @override
  Future<void> create(Loan l) => _col.add({
    'uid': _uid,
    'facilityId': l.facilityId,
    'facilityName': l.facilityName,
    'date': Timestamp.fromDate(l.date),
    'slot': l.slot,
    'quantity': l.quantity,
    'status': l.status.name,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Loan _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Loan(
      id: d.id,
      facilityId: m['facilityId'] as String? ?? '',
      facilityName: m['facilityName'] as String? ?? '',
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      slot: m['slot'] as String? ?? '',
      quantity: (m['quantity'] as num?)?.toInt() ?? 1,
      status: LoanStatus.values.firstWhere(
        (s) => s.name == m['status'],
        orElse: () => LoanStatus.pending,
      ),
    );
  }
}