import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/loans/presentation/loan_providers.dart';
import 'package:ni_dou_app/features/loans/presentation/my_loans_page.dart';
import 'package:ni_dou_app/features/profile/presentation/profile_providers.dart';
import 'package:ni_dou_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:ni_dou_app/features/reports/presentation/report_providers.dart';
import 'package:ni_dou_app/features/reports/presentation/reports_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await ref.read(profileRepositoryProvider).save(photo: bytes);
      messenger.showSnackBar(const SnackBar(content: Text('Foto profil diperbarui.')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menyimpan foto. Coba lagi.')));
    }
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ubah nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Nama kamu'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(dialog, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      await ref.read(profileRepositoryProvider).save(name: name);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menyimpan nama. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider).asData?.value.length ?? 0;
    final reports = ref.watch(reportsProvider).asData?.value.length ?? 0;
    final name = ref.watch(displayNameProvider);

    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => _pickPhoto(context, ref),
                  child: Stack(
                    children: [
                      const ProfileAvatar(radius: 48),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.photo_camera, size: 16, color: AppColors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onTap: () => _editName(context, ref, name),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_outlined, size: 16, color: AppColors.slate),
                    ],
                  ),
                ),
              ),
              Center(
                child: Text(
                  ref.watch(studentEmailProvider),
                  style: const TextStyle(fontSize: 12, color: AppColors.slate),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _Stat('$loans', 'Pinjaman')),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat('$reports', 'Laporan')),
                ],
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    _Row(
                      Icons.event_note_outlined,
                      'Pinjaman',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyLoansPage()),
                      ),
                    ),
                    const Divider(height: 1),
                    _Row(
                      Icons.description_outlined,
                      'Laporan',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReportsPage()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.dangerSoft,
                  foregroundColor: AppColors.primary,
                ),
                onPressed: () => ref.read(authActionsProvider).signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.slate)),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.primary),
    title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}