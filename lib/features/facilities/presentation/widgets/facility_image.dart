import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';
import 'package:ni_dou_app/features/facilities/presentation/facility_providers.dart';

class FacilityImage extends StatelessWidget {
  const FacilityImage(
    this.facility, {
    super.key,
    this.width,
    this.height,
    this.radius = 16,
    this.iconSize = 44,
  });
  final Facility facility;
  final double? width, height;
  final double radius, iconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(facility.icon, size: iconSize, color: AppColors.primary.withValues(alpha: .75)),
    );
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.infoSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: facility.image.isEmpty
          ? fallback
          : Image.asset(
              facilityImagePath(facility.image),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}