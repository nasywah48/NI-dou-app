import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  Future<void> _seed(BuildContext context) async {
    final m = ScaffoldMessenger.of(context);
    final db = FirebaseFirestore.instance;
    const items = [
      ('Bola Basket', 'basketball', 5, 8),
      ('Badminton', 'badminton', 3, 6),
      ('Bola Voli', 'volleyball', 4, 6),
      ('Bola Futsal', 'soccer', 2, 5),
      ('Bola Kasti', 'baseball', 0, 4),
    ];
    try {
      final batch = db.batch();
      for (final (name, icon, stock, total) in items) {
        batch.set(db.collection('facilities').doc(icon), {
          'name': name,
          'type': 'Peralatan olahraga',
          'icon': icon,
          'stock': stock,
          'total': total,
        });
      }
      await batch.commit();
      m.showSnackBar(const SnackBar(content: Text('Data fasilitas terisi.')));
    } catch (_) {
      m.showSnackBar(const SnackBar(content: Text('Gagal. Cek rules Firestore.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SkyBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hello, admin!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                ref.watch(studentEmailProvider),
                style: const TextStyle(fontSize: 12, color: AppColors.slate),
              ),
              const SizedBox(height: 16),
              const Text('Halaman admin sedang dibuat.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _seed(context),
                child: const Text('Isi data contoh fasilitas'),
              ),
              const Spacer(),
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
    ),
  );
}