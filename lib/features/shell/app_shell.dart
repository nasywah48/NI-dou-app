import 'package:flutter/material.dart';
import 'package:ni_dou_app/features/facilities/presentation/borrow_list_page.dart';
import 'package:ni_dou_app/features/facilities/presentation/home_page.dart';
import 'package:ni_dou_app/features/profile/presentation/profile_page.dart';
import 'package:ni_dou_app/features/reports/presentation/reports_page.dart';
import 'package:ni_dou_app/features/shell/pill_nav.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: IndexedStack(
      index: index,
      children: [
        HomePage(onOpenTab: (i) => setState(() => index = i)),
        const BorrowListPage(),
        const ReportsPage(embedded: true),
        const ProfilePage(),
      ],
    ),
    bottomNavigationBar: PillNav(index: index, onChanged: (i) => setState(() => index = i)),
  );
}