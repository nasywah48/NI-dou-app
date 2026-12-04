import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/profile/presentation/profile_providers.dart';
import 'package:ni_dou_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_detail_page.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_card.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_image.dart';
import 'package:ni_dou_app/features/loans/presentation/my_loans_page.dart';
import 'package:ni_dou_app/features/reports/presentation/report_page.dart';

const _section = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

class HomePage extends ConsumerWidget {
  const HomePage({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(Facility f) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FacilityDetailPage(facility: f)),
    );

    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              Row(
                children: [
                  const ProfileAvatar(radius: 20),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${ref.watch(displayNameProvider)}!',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const Text(
                        'Ready to play today?',
                        style: TextStyle(fontSize: 11, color: AppColors.slate),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Pusat Olahraga\nSekolah',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, height: 1.25),
              ),
              const SizedBox(height: 22),
              _QuickActions(
                items: [
                  (icon: Icons.event_available_outlined, label: 'Pinjam', onTap: () => onOpenTab(1)),
                  (
                    icon: Icons.flag_outlined,
                    label: 'Lapor',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportPage()),
                    ),
                  ),
                  (
                    icon: Icons.history,
                    label: 'Riwayat',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MyLoansPage()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              ref.watch(facilitiesProvider).when(
                data: (items) => items.isEmpty
                    ? const Text('Belum ada fasilitas.')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Fasilitas', style: _section),
                          const SizedBox(height: 12),
                          _FeaturedCard(items.first, () => open(items.first)),
                          const SizedBox(height: 22),
                          const Text('Lainya', style: _section),
                          const SizedBox(height: 12),
                          for (final f in items.skip(1).take(3))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FacilityCard(f, onTap: () => open(f)),
                            ),
                        ],
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Text('Gagal memuat fasilitas.'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.items});
  final List<({IconData icon, String label, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      color: AppColors.white.withValues(alpha: .65),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final it in items)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: it.onTap,
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: AppColors.line, shape: BoxShape.circle),
                  child: Icon(it.icon, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(it.label, style: const TextStyle(fontSize: 11, color: AppColors.slate)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard(this.facility, this.onTap);
  final Facility facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            FacilityImage(facility, width: double.infinity, height: 170, iconSize: 72),
            Positioned(
              top: 10,
              right: 10,
              child: StatusChip(
                facility.available ? 'Tersedia' : 'Habis',
                tone: facility.available ? Tone.success : Tone.neutral,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('${facility.name} >', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
      ],
    ),
  );
}