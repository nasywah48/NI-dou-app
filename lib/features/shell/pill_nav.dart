import 'package:flutter/material.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';

typedef NavItem = ({IconData icon, String label});

const userNavItems = <NavItem>[
  (icon: Icons.home_outlined, label: 'Home'),
  (icon: Icons.event_available_outlined, label: 'Pinjam'),
  (icon: Icons.assessment_outlined, label: 'Laporan'),
  (icon: Icons.account_circle_outlined, label: 'Profil'),
];

const adminNavItems = <NavItem>[
  (icon: Icons.home_outlined, label: 'Beranda'),
  (icon: Icons.event_available_outlined, label: 'Pinjaman'),
  (icon: Icons.assessment_outlined, label: 'Laporan'),
  (icon: Icons.grid_view_rounded, label: 'Fasilitas'),
  (icon: Icons.account_circle_outlined, label: 'Profil'),
];

class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.items = userNavItems,
  });
  final int index;
  final ValueChanged<int> onChanged;
  final List<NavItem> items;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        height: 66,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(33),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                flex: index == i ? (items.length > 4 ? 4 : 3) : 2,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: index == i ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 22,
                          color: index == i ? AppColors.white : AppColors.slate,
                        ),
                        if (index == i) ...[
                          const SizedBox(width: 6),
                          Text(
                            items[i].label,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}