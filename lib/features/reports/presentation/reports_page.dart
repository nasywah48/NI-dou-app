import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_page.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';
import 'package:ni_dou_app/features/reports/presentation/report_tracking_page.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          embedded
              ? const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Laporan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                )
              : const PageHeader('Laporan'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportPage()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Laporkan Masalah'),
            ),
          ),
          Expanded(
            child: ref.watch(reportsProvider).when(
              data: (items) => items.isEmpty
                  ? const Center(child: Text('Belum ada laporan.'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      children: [
                        for (final r in items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppCard(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ReportTrackingPage(report: r)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: AppColors.infoSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(r.category.icon, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Laporan ${r.category.label}',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          r.facilityName,
                                          style: const TextStyle(fontSize: 12, color: AppColors.slate),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusChip(
                                    r.status == ReportStatus.done ? 'Selesai' : 'Dalam Proses',
                                    tone: r.status == ReportStatus.done ? Tone.success : Tone.info,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text('Gagal memuat laporan.')),
            ),
          ),
        ],
      ),
    ),
  );
}