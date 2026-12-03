import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';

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

  Widget _fallback() => Center(
    child: Icon(
      facility.icon,
      size: iconSize,
      color: AppColors.primary.withValues(alpha: .75),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.infoSoft,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: facility.imagePath.isEmpty
        ? _fallback()
        : Image.asset(
            facility.imagePath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(),
          ),
  );
}
