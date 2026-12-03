import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/choice_box.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';

class BorrowCalendarPage extends StatefulWidget {
  const BorrowCalendarPage({super.key});
  @override
  State<BorrowCalendarPage> createState() => _BorrowCalendarPageState();
}

class _BorrowCalendarPageState extends State<BorrowCalendarPage> {
  static const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const slots = ['07.00 - 09.00', '09.00 - 11.00', '14.00 - 16.00'];

  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selected;
  String? slot;

  bool _blocked(DateTime d) =>
      d.weekday == DateTime.sunday || d.isBefore(DateUtils.dateOnly(DateTime.now()));

  Widget _cell(int d, int total) {
    if (d < 1 || d > total) return const SizedBox.shrink();
    final date = DateTime(month.year, month.month, d);
    final blocked = _blocked(date);
    final isSel = selected == date;
    final partial = !blocked && date.weekday == DateTime.saturday;
    return GestureDetector(
      onTap: blocked
          ? null
          : () => setState(() {
              selected = date;
              slot = null;
            }),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSel
              ? AppColors.primary
              : blocked
              ? AppColors.dangerSoft.withValues(alpha: .35)
              : partial
              ? AppColors.warningSoft
              : AppColors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$d',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSel
                ? AppColors.white
                : blocked
                ? AppColors.slate.withValues(alpha: .6)
                : AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _legend(Color c, String text) => Row(
    children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 10, color: AppColors.slate)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final total = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateTime(month.year, month.month, 1).weekday - 1;
    final rows = ((offset + total) / 7).ceil();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader('Kalender Pinjaman'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  AppCard(
                    color: AppColors.field,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => setState(
                                () => month = DateTime(month.year, month.month - 1),
                              ),
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  DateFormat('MMMM y', 'id').format(month),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(
                                () => month = DateTime(month.year, month.month + 1),
                              ),
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (final n in dayNames)
                              Expanded(
                                child: Center(
                                  child: Text(
                                    n,
                                    style: const TextStyle(fontSize: 11, color: AppColors.slate),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GridView.count(
                          crossAxisCount: 7,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          children: [
                            for (var i = 0; i < rows * 7; i++) _cell(i - offset + 1, total),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _legend(AppColors.dangerSoft, 'Tidak tersedia'),
                            _legend(AppColors.warningSoft, 'Tersedia di waktu tertentu'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Waktu yang Tersedia',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  if (selected == null)
                    const Text(
                      'Pilih tanggal untuk melihat waktu yang tersedia.',
                      style: TextStyle(fontSize: 12, color: AppColors.slate),
                    )
                  else
                    Row(
                      children: [
                        for (final s in slots)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceBox(
                                label: s.replaceFirst(' - ', '\n'),
                                selected: slot == s,
                                onTap: () => setState(() => slot = s),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}