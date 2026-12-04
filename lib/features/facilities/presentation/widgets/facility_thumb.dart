import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';
import 'package:ni_dou_app/features/facilities/presentation/widgets/facility_image.dart';

class FacilityThumb extends ConsumerWidget {
  const FacilityThumb(this.name, {super.key, this.size = 78, this.radius = 18});
  final String name;
  final double size, radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(facilitiesProvider).asData?.value ?? const <Facility>[];
    final f = all.where((f) => f.name == name).firstOrNull;
    if (f == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(radius)),
        child: const Icon(Icons.sports, color: AppColors.slate),
      );
    }
    return FacilityImage(f, width: size, height: size, radius: radius, iconSize: size * .45);
  }
}