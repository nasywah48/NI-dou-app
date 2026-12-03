import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';
import 'package:ni_dou_app/features/loans/presentation/loan_providers.dart';

Tone _tone(LoanStatus s) => switch (s) {
  LoanStatus.approved => Tone.success,
  LoanStatus.pending => Tone.warning,
  LoanStatus.cancelled => Tone.neutral,
  LoanStatus.done => Tone.info,
};

class MyLoansPage extends ConsumerStatefulWidget {
  const MyLoansPage({super.key});
  @override
  ConsumerState<MyLoansPage> createState() => _MyLoansPageState();
}

class _MyLoansPageState extends ConsumerState<MyLoansPage> {
  bool upcoming = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const PageHeader('Pinjaman Saya'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  _Tab('Mendatang', upcoming, () => setState(() => upcoming = true)),
                  _Tab('Selesai', !upcoming, () => setState(() => upcoming = false)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ref.watch(loansProvider).when(
              data: (all) {
                final items = all.where((l) {
                  final isUpcoming = l.status == LoanStatus.pending || l.status == LoanStatus.approved;
                  return isUpcoming == upcoming;
                }).toList();
                if (items.isEmpty) return const Center(child: Text('Belum ada pinjaman.'));
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    for (final l in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _LoanCard(l),
                      ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text('Gagal memuat pinjaman.')),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.primary,
          ),
        ),
      ),
    ),
  );
}

class _LoanCard extends StatelessWidget {
  const _LoanCard(this.loan);
  final Loan loan;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.surface,
    padding: const EdgeInsets.all(10),
    child: Row(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            color: AppColors.line,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.sports, color: AppColors.slate),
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
                      loan.facilityName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusChip(loan.status.label, tone: _tone(loan.status)),
                ],
              ),
              const SizedBox(height: 6),
              _line(Icons.calendar_today_outlined, DateFormat('EEE, d MMM y', 'id').format(loan.date)),
              const SizedBox(height: 2),
              _line(Icons.schedule, loan.slot),
              const SizedBox(height: 6),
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

  Widget _line(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 12, color: AppColors.slate),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 11, color: AppColors.slate)),
    ],
  );
}