import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/core/theme/app_colors.dart';
import 'package:ni_dou_app/core/widgets/brand_images.dart';
import 'package:ni_dou_app/core/widgets/sky_background.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';

const _label = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref.read(authActionsProvider).signIn(email.text, password.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loginGoogle() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref.read(authActionsProvider).signInWithGoogle();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void soon() =>
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Segera hadir.')));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      height: 420,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 16),
            const LogoBubble(size: 150),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          'NI-dou.',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text('Email', style: _label),
                      const SizedBox(height: 8),
                      TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      const Text('Kata sandi', style: _label),
                      const SizedBox(height: 8),
                      TextField(
                        controller: password,
                        obscureText: true,
                        onSubmitted: (_) {
                          if (!busy) login();
                        },
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: soon,
                          child: const Text('Lupa sandi?'),
                        ),
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            error!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      FilledButton(
                        onPressed: busy ? null : login,
                        child: Text(busy ? 'Memproses…' : 'Login'),
                      ),
                      const SizedBox(height: 28),
                      OutlinedButton.icon(
                        onPressed: busy ? null : loginGoogle,
                        icon: const GoogleLogo(),
                        label: const Text('Login with Google'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: soon,
                        icon: const Icon(Icons.apple),
                        label: const Text('Login with Apple ID'),
                      ),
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
