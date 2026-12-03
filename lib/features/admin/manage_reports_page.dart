import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/pill_tabs.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';
import 'package:ni_dou_app/features/reports/presentation/report_tracking_page.dart';

const _small = TextStyle(fontSize: 11, color: AppColors.slate);

(String, Tone) _badge(ReportStatus s) => switch (s) {
  ReportStatus.sent => ('Baru', Tone.info),
  ReportStatus.read => ('Dibaca', Tone.warning),
  ReportStatus.repairing => ('Diperbaiki', Tone.warning),
  ReportStatus.done => ('Selesai', Tone.success),
};

class ManageReportsPage extends ConsumerStatefulWidget {
  const ManageReportsPage({super.key});
  @override
  ConsumerState<ManageReportsPage> createState() => _ManageReportsPageState();
}

class _ManageReportsPageState extends ConsumerState<ManageReportsPage> {
  int tab = 0;
  ReportCategory? category;

  bool _inTab(Report r) => switch (tab) {
    0 => r.status == ReportStatus.sent,
    1 => r.status == ReportStatus.read || r.status == ReportStatus.repairing,
    _ => r.status == ReportStatus.done,
  };

  Widget _chip(String label, bool on, VoidCallback tap) => GestureDetector(
    onTap: tap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: on ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: on ? AppColors.primary : AppColors.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: on ? AppColors.white : AppColors.primary,
        ),
      ),
    ),
  );

  Widget _card(Report r) {
    final (label, tone) = _badge(r.status);
    return AppCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReportTrackingPage(report: r, admin: true)),
      ),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(18)),
            child: Icon(r.category.icon, color: AppColors.slate),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.facilityName,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    StatusChip(label, tone: tone),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Laporan ${r.category.label}', style: _small),
                Text(DateFormat('EEE, d MMM y, HH:mm', 'id').format(r.createdAt), style: _small),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('Lihat Details →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Kelola Laporan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: PillTabs(
              labels: const ['Baru', 'Diproses', 'Selesai'],
              index: tab,
              onChanged: (i) => setState(() => tab = i),
            ),
          ),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('Semua', category == null, () => setState(() => category = null)),
                for (final c in ReportCategory.values)
                  _chip(c.label, category == c, () => setState(() => category = c)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ref.watch(allReportsProvider).when(
              data: (all) {
                final items = all.where((r) => _inTab(r) && (category == null || r.category == category)).toList();
                if (items.isEmpty) return const Center(child: Text('Belum ada laporan.'));
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  children: [
                    for (final r in items)
                      Padding(padding: const EdgeInsets.only(bottom: 14), child: _card(r)),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text('Gagal memuat laporan.')),
            ),
          ),
        ],
      ),
    ),
  );
}