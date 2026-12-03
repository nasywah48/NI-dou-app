import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';

class ReportTrackingPage extends StatelessWidget {
  const ReportTrackingPage({super.key, required this.report});
  final Report report;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const PageHeader('Report Tracking'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        width: 78,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.line,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(report.category.icon, color: AppColors.slate),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: StatusChip(
                                report.status == ReportStatus.done ? 'Selesai' : 'Dalam Proses',
                                tone: report.status == ReportStatus.done ? Tone.success : Tone.info,
                              ),
                            ),
                            Text(report.facilityName, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(
                              DateFormat('EEE, d MMM y', 'id').format(report.createdAt),
                              style: const TextStyle(fontSize: 11, color: AppColors.slate),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                _Timeline(report),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.report);
  final Report report;

  @override
  Widget build(BuildContext context) {
    final steps = ReportStatus.values;
    final current = report.status.index;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= current ? AppColors.blue : AppColors.white,
                          border: Border.all(
                            color: i <= current ? AppColors.blue : AppColors.line,
                            width: 2,
                          ),
                        ),
                        child: i <= current
                            ? const Icon(Icons.check, size: 13, color: AppColors.white)
                            : null,
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: i < current ? AppColors.blue : AppColors.line,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: i == current ? AppColors.blue : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          i == 0
                              ? DateFormat('d MMM y, HH:mm', 'id').format(report.createdAt)
                              : (i <= current ? 'Sudah diproses' : 'Menunggu'),
                          style: const TextStyle(fontSize: 11, color: AppColors.slate),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}