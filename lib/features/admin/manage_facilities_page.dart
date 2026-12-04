import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/page_header.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/facilities/data/facility_repository.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_image.dart';

class ManageFacilitiesPage extends ConsumerWidget {
  const ManageFacilitiesPage({super.key, this.embedded = false});
  final bool embedded;

  Future<void> _form(BuildContext context, WidgetRef ref, [Facility? f]) {
    final name = TextEditingController(text: f?.name);
    final type = TextEditingController(text: f?.type ?? 'Peralatan olahraga');
    final stock = TextEditingController(text: '${f?.stock ?? 1}');
    final total = TextEditingController(text: '${f?.total ?? 1}');
    var icon = facilityIcons.entries
        .firstWhere((e) => e.value == f?.icon, orElse: () => facilityIcons.entries.first)
        .key;
    var image = f?.image ?? '';
    var error = '';
    var busy = false;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (_, setS) {
          Future<void> save() async {
            final s = int.tryParse(stock.text), t = int.tryParse(total.text);
            if (name.text.trim().isEmpty || s == null || t == null || s < 0 || s > t) {
              setS(() => error = 'Isi nama, dan stok tidak boleh lebih dari total.');
              return;
            }
            setS(() {
              busy = true;
              error = '';
            });
            try {
              await ref.read(facilityRepositoryProvider).save(
                id: f?.id,
                name: name.text.trim(),
                type: type.text.trim(),
                icon: icon,
                image: image,
                stock: s,
                total: t,
              );
              if (sheet.mounted) Navigator.pop(sheet);
            } catch (_) {
              setS(() {
                busy = false;
                error = 'Gagal menyimpan. Coba lagi.';
              });
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(sheet).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f == null ? 'Tambah Fasilitas' : 'Edit Fasilitas',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama fasilitas')),
                  const SizedBox(height: 10),
                  TextField(controller: type, decoration: const InputDecoration(labelText: 'Jenis')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: stock,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Stok'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: total,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Total'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Foto', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 64,
                    child: FutureBuilder<List<String>>(
                      future: ref.read(facilityImagesProvider.future),
                      builder: (_, snap) => ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final p in ['', ...?snap.data])
                            GestureDetector(
                              onTap: () => setS(() => image = p),
                              child: Container(
                                width: 64,
                                margin: const EdgeInsets.only(right: 8),
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: AppColors.line,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: image == p ? AppColors.primary : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: p.isEmpty
                                    ? const Icon(Icons.block, color: AppColors.slate)
                                    : Image.asset(facilityImagePath(p), fit: BoxFit.cover),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final e in facilityIcons.entries)
                        GestureDetector(
                          onTap: () => setS(() => icon = e.key),
                          child: CircleAvatar(
                            backgroundColor: icon == e.key ? AppColors.primary : AppColors.line,
                            child: Icon(e.value, color: icon == e.key ? AppColors.white : AppColors.slate),
                          ),
                        ),
                    ],
                  ),
                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        error,
                        style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: Text(busy ? 'Menyimpan…' : 'Simpan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Facility f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Hapus ${f.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await ref.read(facilityRepositoryProvider).delete(f.id);
  }

  Widget _card(BuildContext context, WidgetRef ref, Facility f) {
    final (label, tone) = f.stock == 0
        ? ('Habis', Tone.neutral)
        : f.stock * 3 <= f.total
        ? ('Menipis', Tone.warning)
        : ('Tersedia', Tone.success);
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          FacilityImage(f, width: 96, height: 96),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(label, tone: tone),
                const SizedBox(height: 4),
                Text(f.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(
                  '${f.type} · Stok ${f.stock} dari ${f.total}',
                  style: const TextStyle(fontSize: 11, color: AppColors.slate),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Mini('Hapus', Icons.delete_outline, AppColors.dangerSoft, AppColors.danger,
                        () => _delete(context, ref, f)),
                    const SizedBox(width: 8),
                    _Mini('Edit', Icons.edit_outlined, AppColors.warningSoft, AppColors.warning,
                        () => _form(context, ref, f)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: embedded
                    ? const Padding(
                        padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          'Kelola Fasilitas',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                      )
                    : const PageHeader('Kelola Fasilitas'),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => _form(context, ref),
                  child: const Text('+ Tambah'),
                ),
              ),
            ],
          ),
          Expanded(
            child: ref.watch(facilitiesProvider).when(
              data: (items) => items.isEmpty
                  ? const Center(child: Text('Belum ada fasilitas.'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                      children: [
                        for (final f in items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _card(context, ref, f),
                          ),
                      ],
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Text('Gagal memuat fasilitas.')),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.icon, this.bg, this.fg, this.onTap);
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