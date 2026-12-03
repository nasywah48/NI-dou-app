import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/core/widgets/brand_images.dart';
import 'package:ni_dou_app/features/auth/presentation/login_page.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      height: 620,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    _bubble(Icons.sports_tennis, 76, const Alignment(-.85, -.8)),
                    _bubble(Icons.sports_baseball, 60, const Alignment(.9, -.9)),
                    _bubble(Icons.sports_basketball, 56, const Alignment(-.1, -.45)),
                    Align(
                      alignment: const Alignment(0, .1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Text(
                          'NI-dou.',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ),
                    _bubble(Icons.sports_soccer, 70, const Alignment(-.3, .55)),
                    _bubble(Icons.fitness_center, 48, const Alignment(-.95, .75)),
                    const Align(alignment: Alignment(.9, .65),child: LogoBubble(size: 64),),
                  ],
                ),
              ),
              const Text(
                'Hanya Sekali Ketuk.',
                style: TextStyle(fontSize: 12, color: AppColors.slate),
              ),
              const SizedBox(height: 6),
              const Text(
                'Perlengkapan\nOlahraga Anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500, height: 1.3),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: const Text('Mulai'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _bubble(IconData icon, double size, Alignment at) => Align(
  alignment: at,
  child: Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
    child: Icon(icon, size: size * .48, color: AppColors.primary),
  ),
);