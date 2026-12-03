import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_theme.dart';
import 'package:ni_dou_app/features/admin/admin_shell.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/auth/presentation/splash_page.dart';
import 'package:ni_dou_app/features/auth/role_providers.dart';
import 'package:ni_dou_app/features/shell/app_shell.dart';

class NiDouApp extends ConsumerWidget {
  const NiDouApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'NI-dou',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: ref.watch(authStateProvider).when(
      data: (user) => user == null ? const SplashPage() : const _RoleGate(),
      loading: () => const _Loading(),
      error: (_, _) => const SplashPage(),
    ),
  );
}

/// Memilih layar sesuai peran. Gagal membaca peran dianggap user biasa.
class _RoleGate extends ConsumerWidget {
  const _RoleGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(isAdminProvider).when(
    data: (admin) => admin ? const AdminShell() : const AppShell(),
    loading: () => const _Loading(),
    error: (_, _) => const AppShell(),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}