import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/features/profile/presentation/profile_providers.dart';

class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key, required this.radius});
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(profileProvider).asData?.value.photo;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.line,
      backgroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? Icon(Icons.person, size: radius, color: AppColors.slate)
          : null,
    );
  }
}