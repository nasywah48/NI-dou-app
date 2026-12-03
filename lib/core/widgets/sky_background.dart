import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';

class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child, this.height = 380});
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: AppColors.background),
      Align(
        alignment: Alignment.topCenter,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.sky.withValues(alpha: .6),
                AppColors.background.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
      child,
    ],
  );
}