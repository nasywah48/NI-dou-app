import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';
import 'package:ni_dou_app/features/loans/presentation/loan_providers.dart';
import 'package:ni_dou_app/features/profile/presentation/profile_providers.dart';
import 'package:ni_dou_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';
import 'package:ni_dou_app/features/reports/presentation/report_tracking_page.dart';

class AdminHomePage extends ConsumerWidget {
  const AdminHomePage({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  Widget _stat(String n, String label, VoidCallback tap) => Expanded(
    child: AppCard(
      onTap: tap,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Text(n, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.slate)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(allLoansProvider).asData?.value ?? const <Loan>[];
    final reports = ref.watch(allReportsProvider).asData?.value ?? const <Report>[];
    final facilities = ref.watch(facilitiesProvider).asData?.value ?? const <Facility>[];

    final pending = loans.where((l) => l.status == LoanStatus.pending).toList();
    final fresh = reports.where((r) => r.status == ReportStatus.sent).toList();
    final borrowed = loans.where((l) => l.status == LoanStatus.approved).length;
    final low = facilities.where((f) => f.stock * 3 <= f.total).length;

    final todo = <({String title, String sub, String tag, Tone tone, DateTime at, VoidCallback onTap})>[
      for (final l in pending)
        (
          title: l.facilityName,
          sub: '${DateFormat('EEE, d MMM y', 'id').format(l.date)} · ${l.slot}',
          tag: 'Permintaan',
          tone: Tone.warning,
          at: l.date,
          onTap: () => onOpenTab(1),
        ),
      for (final r in fresh)
        (
          title: r.facilityName,
          sub: DateFormat('EEE, d MMM y, HH:mm', 'id').format(r.createdAt),
          tag: 'Laporan',
          tone: Tone.info,
          at: r.createdAt,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ReportTrackingPage(report: r, admin: true)),
          ),
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              Row(
                children: [
                  const ProfileAvatar(radius: 20),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${ref.watch(displayNameProvider)}!',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Ada ${todo.length} hal yang perlu tindakan hari ini',
                        style: const TextStyle(fontSize: 11, color: AppColors.slate),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _stat('${pending.length}', 'Menunggu Persetujuan', () => onOpenTab(1)),
                  const SizedBox(width: 12),
                  _stat('${fresh.length}', 'Laporan Baru', () => onOpenTab(2)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat('$borrowed', 'Sedang Dipinjam', () => onOpenTab(1)),
                  const SizedBox(width: 12),
                  _stat('$low', 'Stok Menipis', () => onOpenTab(3)),
                ],
              ),
              const SizedBox(height: 26),
              const Text('Perlu Tindakan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (todo.isEmpty)
                const Text('Tidak ada yang perlu ditindak.', style: TextStyle(fontSize: 12, color: AppColors.slate)),
              for (final t in todo.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    onTap: t.onTap,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.line,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.sports, color: AppColors.slate),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(t.sub, style: const TextStyle(fontSize: 11, color: AppColors.slate)),
                            ],
                          ),
                        ),
                        StatusChip(t.tag, tone: t.tone),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}