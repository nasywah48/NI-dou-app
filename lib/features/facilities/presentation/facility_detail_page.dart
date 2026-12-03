import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/choice_box.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_image.dart';
import 'package:ni_dou_app/features/loans/domain/loan.dart';
import 'package:ni_dou_app/features/loans/presentation/borrow_calendar_page.dart';
import 'package:ni_dou_app/features/loans/presentation/loan_providers.dart';

const _title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
const _slots = ['07.45 - 08.20', '11.00 - 13.00', '14.30 - 15.00'];

class FacilityDetailPage extends ConsumerStatefulWidget {
  const FacilityDetailPage({super.key, required this.facility});
  final Facility facility;
  @override
  ConsumerState<FacilityDetailPage> createState() => _FacilityDetailPageState();
}

class _FacilityDetailPageState extends ConsumerState<FacilityDetailPage> {
  final days = List.generate(5, (i) => DateUtils.dateOnly(DateTime.now()).add(Duration(days: i + 1)));
  int qty = 1;
  DateTime? date;
  String? slot;
  bool busy = false;

  Future<void> submit() async {
    final m = ScaffoldMessenger.of(context), nav = Navigator.of(context);
    void say(String t) => m.showSnackBar(SnackBar(content: Text(t)));
    if (date == null || slot == null) return say('Pilih tanggal dan waktu pinjam.');
    setState(() => busy = true);
    try {
      await ref.read(loanRepositoryProvider).create(Loan(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        facilityId: widget.facility.id,
        facilityName: widget.facility.name,
        date: date!, slot: slot!, quantity: qty, status: LoanStatus.pending,
      ));
      nav.pop();
      say('Pengajuan peminjaman terkirim.');
    } catch (_) {
      say('Gagal mengajukan. Coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _row(String title, Widget trailing) =>
      Row(children: [Expanded(child: Text(title, style: _title)), trailing]);

  Widget _choices<T>(List<T> items, T? selected, String Function(T) label, void Function(T) onTap,
          [double h = 52]) =>
      Row(children: [
        for (final i in items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ChoiceBox(label: label(i), selected: selected == i, onTap: () => onTap(i), height: h),
            ),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final f = widget.facility;
    const div = Divider(height: 28);
    return Scaffold(
      body: Stack(children: [
        Positioned(top: 0, left: 0, right: 0, height: 260, child: FacilityImage(f, radius: 0, iconSize: 96)),
        Positioned(
          top: 228, left: 0, right: 0, bottom: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(children: [
                Expanded(
                  child: ListView(padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), children: [
                    Row(children: [
                      Expanded(child: Text(f.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                      StatusChip(f.available ? 'Tersedia' : 'Habis', tone: f.available ? Tone.success : Tone.neutral),
                    ]),
                    const SizedBox(height: 6),
                    Text('Stok ${f.stock} dari ${f.total}', style: const TextStyle(fontSize: 12, color: AppColors.slate)),
                    div,
                    _row('Jumlah', _Stepper(
                      value: qty,
                      onMinus: qty > 1 ? () => setState(() => qty--) : null,
                      onPlus: qty < f.stock ? () => setState(() => qty++) : null,
                    )),
                    div,
                    _row('Tanggal Pinjam', TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BorrowCalendarPage())),
                      child: const Text('Lihat Kalender →'),
                    )),
                    const SizedBox(height: 8),
                    _choices(days, date, (d) => DateFormat('E\nd', 'id').format(d), (d) => setState(() => date = d), 60),
                    div,
                    const Text('Waktu Pinjam', style: _title),
                    const SizedBox(height: 10),
                    _choices(_slots, slot, (s) => s.replaceFirst(' - ', '\n'), (s) => setState(() => slot = s)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: FilledButton(
                    onPressed: busy || !f.available ? null : submit,
                    child: Text(busy ? 'Mengirim…' : 'Ajukan Peminjaman'),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Positioned(
          top: 0, left: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircleAvatar(
                backgroundColor: AppColors.white,
                child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onMinus, required this.onPlus});
  final int value;
  final VoidCallback? onMinus, onPlus;

  Widget _btn(String t, VoidCallback? f) => GestureDetector(
    onTap: f,
    child: Container(
      width: 28, height: 28, alignment: Alignment.center,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.line)),
      child: Text(t, style: TextStyle(fontWeight: FontWeight.w700, color: f == null ? AppColors.line : AppColors.primary)),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    _btn('-', onMinus),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
    _btn('+', onPlus),
  ]);
}