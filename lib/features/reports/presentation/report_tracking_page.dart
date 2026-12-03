import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';

const _notes = [
  'Laporan terkirim',
  'Laporan diterima oleh admin',
  'Masalah sedang diperbaiki',
  'Masalah sudah selesai',
];
const _actions = ['Tandai Dibaca', 'Mulai Diperbaiki', 'Tandai Selesai'];

class ReportTrackingPage extends ConsumerWidget {
  const ReportTrackingPage({super.key, required this.report, this.admin = false});
  final Report report;
  final bool admin;

  Future<void> _advance(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context), nav = Navigator.of(context);
    try {
      await ref
          .read(reportRepositoryProvider)
          .setStatus(report.id, ReportStatus.values[report.status.index + 1]);
      nav.pop();
      m.showSnackBar(const SnackBar(content: Text('Status laporan diperbarui.')));
    } catch (_) {
      m.showSnackBar(const SnackBar(content: Text('Gagal memperbarui. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = report.status == ReportStatus.done;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(admin ? 'Laporan ${report.category.label}' : 'Report Tracking'),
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
                                  done ? 'Selesai' : 'Dalam Proses',
                                  tone: done ? Tone.success : Tone.info,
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
                  if (admin) ...[
                    const SizedBox(height: 16),
                    Text(report.description),
                  ],
                  const SizedBox(height: 26),
                  for (var i = 0; i < ReportStatus.values.length; i++) _Step(report, i),
                ],
              ),
            ),
            if (admin && !done)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: FilledButton(
                  onPressed: () => _advance(context, ref),
                  child: Text(_actions[report.status.index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.report, this.i);
  final Report report;
  final int i;

  @override
  Widget build(BuildContext context) {
    final s = ReportStatus.values[i], cur = report.status.index;
    final reached = i <= cur;
    final time = i == 0 ? report.createdAt : report.times[s];
    return IntrinsicHeight(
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
                    color: reached ? AppColors.blue : AppColors.white,
                    border: Border.all(color: reached ? AppColors.blue : AppColors.line, width: 2),
                  ),
                  child: reached ? const Icon(Icons.check, size: 13, color: AppColors.white) : null,
                ),
                if (i < ReportStatus.values.length - 1)
                  Expanded(child: Container(width: 2, color: i < cur ? AppColors.blue : AppColors.line)),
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
                    s.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: i == cur ? AppColors.blue : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reached
                        ? '${time == null ? 'Sudah diproses' : DateFormat('d MMM y, HH:mm', 'id').format(time)}\n${_notes[i]}'
                        : 'Menunggu',
                    style: const TextStyle(fontSize: 11, color: AppColors.slate),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}