import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_detail_page.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_card.dart';

class BorrowListPage extends ConsumerWidget {
  const BorrowListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SkyBackground(
      height: 300,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            const Text(
              'Pinjam Fasilitas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            ref.watch(facilitiesProvider).when(
              data: (items) => Column(
                children: [
                  for (final f in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FacilityCard(
                        f,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => FacilityDetailPage(facility: f)),
                        ),
                      ),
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