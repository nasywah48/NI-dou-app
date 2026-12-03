import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/features/admin/admin_home_page.dart';
import 'package:ni_dou_app/features/admin/manage_facilities_page.dart';
import 'package:ni_dou_app/features/admin/manage_loans_page.dart';
import 'package:ni_dou_app/features/admin/manage_reports_page.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:ni_dou_app/features/shell/pill_nav.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: IndexedStack(
      index: index,
      children: [
        AdminHomePage(onOpenTab: (i) => setState(() => index = i)),
        const ManageLoansPage(),
        const ManageReportsPage(),
        const ManageFacilitiesPage(embedded: true),
        const _AdminProfile(),
      ],
    ),
    bottomNavigationBar: PillNav(
      index: index,
      items: adminNavItems,
      onChanged: (i) => setState(() => index = i),
    ),
  );
}

class _AdminProfile extends ConsumerWidget {
  const _AdminProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SkyBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
          children: [
            const Center(child: ProfileAvatar(radius: 48)),
            const SizedBox(height: 12),
            const Center(
              child: Text('Admin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            ),
            Center(
              child: Text(
                ref.watch(studentEmailProvider),
                style: const TextStyle(fontSize: 12, color: AppColors.slate),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.dangerSoft,
                foregroundColor: AppColors.primary,
              ),
              onPressed: () => ref.read(authActionsProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    ),
  );
}