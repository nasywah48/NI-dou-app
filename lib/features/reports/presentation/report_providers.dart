import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/reports/data/report_repository.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => FirestoreReportRepository(
    FirebaseFirestore.instance,
    ref.watch(currentUidProvider) ?? '',
  ),
);

final reportsProvider = StreamProvider.autoDispose<List<Report>>(
  (ref) => ref.watch(reportRepositoryProvider).watch(),
);

/// Semua laporan, hanya untuk admin.
final allReportsProvider = StreamProvider.autoDispose<List<Report>>(
  (ref) => ref.watch(reportRepositoryProvider).watchAll(),
);