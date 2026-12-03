import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';

class NiDouLogo extends StatelessWidget {
  const NiDouLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/ni_dou_logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
  );
}

/// Lingkaran putih berisi logo, dipakai di Splash dan Login.
class LogoBubble extends StatelessWidget {
  const LogoBubble({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .14),
    decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
    child: NiDouLogo(size: size * .72),
  );
}

class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/google_logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, size: size),
  );
}