import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/loans/data/loan_repository.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';

final loanRepositoryProvider = Provider<LoanRepository>(
  (ref) => FirestoreLoanRepository(
    FirebaseFirestore.instance,
    ref.watch(currentUidProvider) ?? '',
  ),
);

final loansProvider = StreamProvider.autoDispose<List<Loan>>(
  (ref) => ref.watch(loanRepositoryProvider).watch(),
);

/// Semua pinjaman, hanya untuk admin.
final allLoansProvider = StreamProvider.autoDispose<List<Loan>>(
  (ref) => ref.watch(loanRepositoryProvider).watchAll(),
);