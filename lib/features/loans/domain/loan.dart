enum LoanStatus {
  pending('Pending'),
  approved('Disetujui'),
  cancelled('Dibatalkan'),
  done('Selesai');

  const LoanStatus(this.label);
  final String label;
}

class Loan {
  const Loan({
    required this.id,
    required this.facilityName,
    required this.date,
    required this.slot,
    required this.quantity,
    required this.status,
    this.facilityId = '',
  });
  final String id, facilityName, slot, facilityId;
  final DateTime date;
  final int quantity;
  final LoanStatus status;
}