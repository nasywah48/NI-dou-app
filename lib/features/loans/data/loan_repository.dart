import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';

abstract class LoanRepository {
  Stream<List<Loan>> watch();
  Stream<List<Loan>> watchAll();
  Future<void> create(Loan loan);
  Future<void> setStatus(Loan loan, LoanStatus status);
}

class FirestoreLoanRepository implements LoanRepository {
  FirestoreLoanRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('loans');

  List<Loan> _list(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(_fromDoc).toList()..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<Loan>> watch() {
    if (_uid.isEmpty) return Stream.value(const <Loan>[]);
    return _col.where('uid', isEqualTo: _uid).snapshots().map(_list);
  }

  @override
  Stream<List<Loan>> watchAll() => _col.snapshots().map(_list);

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

  /// Setujui mengurangi stok, tandai selesai mengembalikannya.
  @override
  Future<void> setStatus(Loan l, LoanStatus s) => _db.runTransaction((tx) async {
    final ref = _col.doc(l.id);
    final current = (await tx.get(ref)).data()?['status'];
    if (current != (s == LoanStatus.done ? 'approved' : 'pending')) return; // sudah diproses

    final stockChange = s == LoanStatus.approved
        ? -l.quantity
        : s == LoanStatus.done
        ? l.quantity
        : 0;
    if (stockChange != 0 && l.facilityId.isNotEmpty) {
      final fRef = _db.collection('facilities').doc(l.facilityId);
      final stock = ((await tx.get(fRef)).data()?['stock'] as num?)?.toInt() ?? 0;
      if (stock + stockChange < 0) throw StateError('Stok tidak cukup.');
      tx.update(fRef, {'stock': stock + stockChange});
    }
    tx.update(ref, {'status': s.name});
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