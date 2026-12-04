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
    final placeholder = ColoredBox(
      color: AppColors.line,
      child: Center(child: Icon(Icons.image_outlined, size: iconSize, color: AppColors.slate)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: facility.image.isEmpty
            ? placeholder
            : Image.asset( 
                facilityImagePath(facility.image),
                fit: BoxFit.cover,
                cacheWidth: 700,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}