import 'dart:developer' as dev;

import '../../../core/exports/core.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/pending_navigation_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_field.dart';
import '../../../modules/profile/controllers/profile_controller.dart';
import '../../../routes/app_router.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  final String? redirectTo;

  const LoginPage({super.key, this.redirectTo});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = ref.read(authProvider);
      if (auth.isLoggedIn) {
        final pendingExtra = ref.read(pendingNavigationExtraProvider);
        final target = widget.redirectTo;
        if (target != null && target.isNotEmpty) {
          if (pendingExtra != null && pendingExtra.isNotEmpty) {
            context.go(target, extra: pendingExtra);
          } else {
            context.go(target);
          }
        } else {
          context.go(AppRoutes.home);
        }
        ref.read(pendingNavigationExtraProvider.notifier).set(null);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(_emailController.text.trim(), _passwordController.text);

      if (!mounted) return;

      final authState = ref.read(authControllerProvider);
      authState.whenOrNull(
        error: (error, _) {
          final raw = error.toString().replaceFirst('Exception: ', '');
          final message = raw.contains('DioException')
              ? 'Terjadi kesalahan jaringan, coba lagi'
              : raw;
          if (message.contains('belum verifikasi') ||
              message.contains('unverified') ||
              message.contains('verifikasi')) {
            final email = _emailController.text.trim();
            context.go(
              '${AppRoutes.verify}?email=$email',
              extra: {'email': email, 'password': _passwordController.text},
            );
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              duration: const Duration(seconds: 4),
            ),
          );
        },
        data: (authData) {
          dev.log('✅ Login success, invalidating profile...');
          ref.invalidate(profileControllerProvider);
          final pendingExtra = ref.read(pendingNavigationExtraProvider);
          final target = widget.redirectTo;
          dev.log('🎯 Redirect target: $target, pendingExtra: $pendingExtra');

          // untuk kirim fcm_token setelah OTP berhasil.
          if (authData != null && authData.isVerified != 1) {
            final email = authData.email ?? _emailController.text.trim();
            dev.log('🔑 Belum terverifikasi, ke /verify');
            context.go(
              '${AppRoutes.verify}?email=$email',
              extra: {'email': email, 'password': _passwordController.text},
            );
            return;
          }

          if (target != null && target.isNotEmpty) {
            if (pendingExtra != null && pendingExtra.isNotEmpty) {
              dev.log('🚀 Navigating to $target with extra: $pendingExtra');
              context.go(target, extra: pendingExtra);
            } else {
              dev.log('🚀 Navigating to $target without extra');
              context.go(target);
            }
            ref.read(pendingNavigationExtraProvider.notifier).set(null);
          } else {
            dev.log('🏠 Navigating to home');
            context.go(AppRoutes.home);
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString().replaceFirst('Exception: ', '');
      final message = raw.contains('DioException')
          ? 'Terjadi kesalahan jaringan, coba lagi'
          : raw;
      if (message.contains('belum verifikasi') ||
          message.contains('unverified') ||
          message.contains('verifikasi')) {
        final email = _emailController.text.trim();
        context.go(
          '${AppRoutes.verify}?email=$email',
          extra: {'email': email, 'password': _passwordController.text},
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: (widget.redirectTo != null || context.canPop())
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (widget.redirectTo != null &&
                      !AuthGuard.requiresLogin(widget.redirectTo!)) {
                    context.go(widget.redirectTo!);
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              )
            : null,
        title: const Text(
          'Login',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildFormCard(isDark),
                      const SizedBox(height: 24),
                      // _buildRegisterSection(isDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 64),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,
            Color.lerp(AppColors.primary, Colors.black, 0.25)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: const Icon(
              Icons.lock_person_rounded,
              size: 38,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Selamat Datang',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Masuk untuk melanjutkan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(bool isDark) {
    final iconColor = isDark ? AppColors.muted : AppColors.grey;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomField(
              variant: CustomFieldVariant.filled,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              label: 'No Whatsapp / Email',
              prefixIcon: Icon(Icons.person_outline_rounded, color: iconColor),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email atau nomor telepon wajib diisi';
                }
                final trimmed = value.trim();
                // Email
                if (trimmed.contains('@')) return null;
                // Phone: terima +, spasi, - serta digit (8-15 digit)
                final digits = trimmed.replaceAll(RegExp(r'[\D]'), '');
                if (digits.length >= 8 && digits.length <= 15) {
                  return null;
                }
                return 'Masukkan email atau nomor telepon yang valid';
              },
            ),
            const SizedBox(height: 16),
            CustomField(
              variant: CustomFieldVariant.filled,
              controller: _passwordController,
              // Tombol lihat/sembunyikan password sudah ada di CustomField.
              obscureText: true,
              label: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded, color: iconColor),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (value.length < 6) {
                  return 'Minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: CustomButton(
                text: 'Lupa Password?',
                variant: CustomButtonVariant.ghost,
                foregroundColor: isDark ? AppColors.white : AppColors.primary,
                isExpanded: false,
                onPressed: () => context.push(AppRoutes.forgotPassword),
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Masuk',
              variant: CustomButtonVariant.primary,
              suffixIcon: Icons.arrow_forward_rounded,
              height: 52,
              borderRadius: 14,
              isLoading: _isLoading,
              onPressed: _handleLogin,
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.divider)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Belum punya akun?',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.muted : AppColors.grey,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: AppColors.divider)),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Daftar',
                  variant: CustomButtonVariant.outline,
                  height: 52,
                  borderRadius: 14,
                  onPressed: () => context.push(AppRoutes.register),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildRegisterSection(bool isDark) {
  //   final lineColor = isDark
  //       ? AppColors.muted.withValues(alpha: 0.3)
  //       : AppColors.divider;

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.stretch,
  //     children: [
  //       Row(
  //         children: [
  //           Expanded(child: Divider(color: lineColor)),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 12),
  //             child: Text(
  //               'Belum punya akun?',
  //               style: TextStyle(
  //                 fontSize: 13,
  //                 color: isDark ? AppColors.muted : AppColors.grey,
  //               ),
  //             ),
  //           ),
  //           Expanded(child: Divider(color: lineColor)),
  //         ],
  //       ),
  //       const SizedBox(height: 16),
  //       CustomButton(
  //         text: 'Daftar',
  //         variant: CustomButtonVariant.success,
  //         height: 52,
  //         borderRadius: 14,
  //         onPressed: () => context.push(AppRoutes.register),
  //       ),
  //     ],
  //   );
  // }
}
