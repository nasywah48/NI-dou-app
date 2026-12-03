import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/app_card.dart';
import 'package:ni_dou_app/core/widgets/status_chip.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_image.dart';

class FacilityCard extends StatelessWidget {
  const FacilityCard(this.facility, {super.key, required this.onTap});
  final Facility facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(10),
    child: Row(
      children: [
        FacilityImage(facility, width: 96, height: 96),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: StatusChip(
                    facility.available ? 'Tersedia' : 'Habis',
                    tone: facility.available ? Tone.success : Tone.neutral,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  facility.name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                Text(
                  facility.type,
                  style: const TextStyle(fontSize: 11, color: AppColors.slate),
                ),
                const Spacer(),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Lihat detail >',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}