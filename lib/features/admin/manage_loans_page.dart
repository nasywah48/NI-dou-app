import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';
import 'package:ni_dou_app/features/loans/presentation/loan_providers.dart';

const _small = TextStyle(fontSize: 11, color: AppColors.slate);

Tone _tone(LoanStatus s) => switch (s) {
  LoanStatus.approved => Tone.success,
  LoanStatus.pending => Tone.warning,
  LoanStatus.cancelled => Tone.neutral,
  LoanStatus.done => Tone.info,
};

class ManageLoansPage extends ConsumerStatefulWidget {
  const ManageLoansPage({super.key});
  @override
  ConsumerState<ManageLoansPage> createState() => _ManageLoansPageState();
}

class _ManageLoansPageState extends ConsumerState<ManageLoansPage> {
  static const tabs = ['Baru', 'Disetujui', 'Selesai'];
  int tab = 0;

  bool _match(Loan l) => switch (tab) {
    0 => l.status == LoanStatus.pending,
    1 => l.status == LoanStatus.approved,
    _ => l.status == LoanStatus.done || l.status == LoanStatus.cancelled,
  };

  Future<void> _set(Loan l, LoanStatus s) async {
    final m = ScaffoldMessenger.of(context);
    try {
      await ref.read(loanRepositoryProvider).setStatus(l, s);
    } on StateError catch (e) {
      m.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      m.showSnackBar(const SnackBar(content: Text('Gagal memperbarui. Coba lagi.')));
    }
  }

  Widget _card(Loan l) => AppCard(
    color: AppColors.surface,
    padding: const EdgeInsets.all(10),
    child: Row(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(18)),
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
                      l.facilityName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusChip(
                    l.status == LoanStatus.pending ? 'Menunggu' : l.status.label,
                    tone: _tone(l.status),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('${DateFormat('EEE, d MMM y', 'id').format(l.date)} · ${l.slot}', style: _small),
              Text('Jumlah ${l.quantity}', style: _small),
              const SizedBox(height: 8),
              if (l.status == LoanStatus.pending)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _Act('Tolak', Icons.close, AppColors.dangerSoft, AppColors.danger,
                        () => _set(l, LoanStatus.cancelled)),
                    const SizedBox(width: 8),
                    _Act('Setujui', Icons.check_circle_outline, AppColors.successSoft, AppColors.success,
                        () => _set(l, LoanStatus.approved)),
                  ],
                )
              else if (l.status == LoanStatus.approved)
                Align(
                  alignment: Alignment.centerRight,
                  child: _Act('Tandai Selesai', Icons.assignment_turned_in_outlined, AppColors.infoSoft,
                      AppColors.blue, () => _set(l, LoanStatus.done)),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Kelola Peminjaman', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(30)),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => tab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tab == i ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Text(
                            tabs[i],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tab == i ? AppColors.white : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ref.watch(allLoansProvider).when(
              data: (all) {
                final items = all.where(_match).toList();
                if (items.isEmpty) return const Center(child: Text('Belum ada pinjaman.'));
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  children: [
                    for (final l in items)
                      Padding(padding: const EdgeInsets.only(bottom: 14), child: _card(l)),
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

class _Act extends StatelessWidget {
  const _Act(this.label, this.icon, this.bg, this.fg, this.onTap);
  final String label;
  final IconData icon;
  final Color bg, fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    ),
  );
}