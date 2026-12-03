import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_tracking_page.dart';

class ReportSentPage extends StatelessWidget {
  const ReportSentPage({super.key, required this.report});
  final Report report;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      height: 520,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(color: AppColors.successSoft, shape: BoxShape.circle),
                child: const Icon(Icons.event_available, size: 48, color: AppColors.success),
              ),
              const SizedBox(height: 22),
              const Text('Laporan Terkirim!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                'Laporanmu sudah kami terima.\nKami akan mengabari perkembangannya.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.slate),
              ),
              const SizedBox(height: 26),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Laporan ${report.category.label}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const StatusChip('Dalam Proses', tone: Tone.info),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(report.facilityName, style: const TextStyle(fontSize: 12)),
                    Text(
                      DateFormat('d MMM y, HH:mm', 'id').format(report.createdAt),
                      style: const TextStyle(fontSize: 12, color: AppColors.slate),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReportTrackingPage(report: report)),
                        ),
                        child: const Text('Lihat Detail →'),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
