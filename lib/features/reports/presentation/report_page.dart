import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/reports/domain/report.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';
import 'package:ni_dou_app/features/reports/presentation/report_sent_page.dart';

const _title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});
  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final desc = TextEditingController();
  Facility? facility;
  ReportCategory category = ReportCategory.kerusakan;
  bool busy = false;

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (facility == null || desc.text.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Pilih fasilitas dan isi deskripsi dulu.')));
      return;
    }
    setState(() => busy = true);
    try {
      final now = DateTime.now();
      final report = Report(
        id: now.millisecondsSinceEpoch.toString(),
        facilityName: facility!.name,
        category: category,
        description: desc.text.trim(),
        createdAt: now,
        status: ReportStatus.sent,
        times: {ReportStatus.sent: now},
      );
      await ref.read(reportRepositoryProvider).create(report);
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => ReportSentPage(report: report)),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal mengirim laporan. Coba lagi.')));
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilitiesProvider).asData?.value ?? const <Facility>[];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader('Laporan Masalah'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  const Text('Pilih Fasilitas', style: _title),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<Facility>(
                    initialValue: facility,
                    isExpanded: true,
                    hint: const Text('Pilih fasilitas'),
                    items: [
                      for (final f in facilities) DropdownMenuItem(value: f, child: Text(f.name)),
                    ],
                    onChanged: (v) => setState(() => facility = v),
                  ),
                  const SizedBox(height: 22),
                  const Text('Pilih Kategori', style: _title),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      for (final c in ReportCategory.values)
                        GestureDetector(
                          onTap: () => setState(() => category = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: category == c ? AppColors.infoSoft : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: category == c ? AppColors.blue : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(c.icon, size: 20, color: category == c ? AppColors.blue : AppColors.primary),
                                const SizedBox(height: 4),
                                Text(c.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text('Tambahkan Foto (Opsional)', style: _title),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Fitur foto segera hadir.'))),
                    child: Container(
                      height: 110,
                      width: 150,
                      decoration: BoxDecoration(
                        color: AppColors.field,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.slate.withValues(alpha: .5)),
                      ),
                      child: const Icon(Icons.add_a_photo_outlined, color: AppColors.slate),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('Deskripsi', style: _title),
                  const SizedBox(height: 10),
                  TextField(
                    controller: desc,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'Beritahu kami apa keluhanmu..'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: FilledButton(
                onPressed: busy ? null : submit,
                child: Text(busy ? 'Mengirim…' : 'Kirim Laporan →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}