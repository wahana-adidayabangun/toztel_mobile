import '../../../core/exceptions/validation_exception.dart';
import '../../../core/exports/core.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_field.dart';
import '../../../modules/auth/controllers/auth_controller.dart';
import '../../../routes/app_router.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isTermsChecked = false;

  // API field name -> form field key. Backend menggunakan key:
  //   - email
  //   - phone
  //   - name
  //   - password
  //   - password_confirmation
  String? _serverError(String apiKey) => _serverErrors[apiKey];
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() => _serverErrors = {});

    if (!_formKey.currentState!.validate()) return;

    if (!_isTermsChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda harus menyetujui Syarat & Ketentuan'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            terms: _isTermsChecked ? '1' : '0',
          );

      final authState = ref.read(authControllerProvider);
      authState.whenOrNull(
        data: (_) {
          if (!mounted) return;
          final authData = ref.read(authControllerProvider).asData?.value;
          final isVerified = authData?.isVerified ?? 0;
          if (!mounted) return;
          if (isVerified == 0) {
            // print('DEBUG: [REGISTER_PAGE] Navigating to /verify');
            context.go(
              '${AppRoutes.verify}?email=${_emailController.text.trim()}',
              extra: {'password': _passwordController.text},
            );
          } else {
            // print('DEBUG: [REGISTER_PAGE] Navigating to /home');
            context.go(AppRoutes.home);
          }
        },
      );
    } on ValidationException catch (e) {
      if (!mounted) return;
      // Map setiap error API -> field di form. Simpan hanya error pertama
      // per-field agar Flutter menampilkan satu pesan (errorText tidak
      // mendukung list). Warna border akan otomatis merah karena errorText
      // tidak null.
      final mapped = <String, String>{};
      e.fieldErrors.forEach((key, msgs) {
        if (msgs.isNotEmpty) mapped[key] = msgs.first;
      });
      setState(() => _serverErrors = mapped);
      _formKey.currentState?.validate();
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register',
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
                      const SizedBox(height: 16),
                      _buildLoginSection(isDark),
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
              Icons.person_add_alt_1_rounded,
              size: 38,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Buat Akun',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Isi data di bawah untuk mendaftar',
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
              controller: _nameController,
              label: 'Nama Lengkap',
              prefixIcon: Icon(Icons.person_outline_rounded, color: iconColor),
              validator: (value) {
                final server = _serverError('name');
                if (server != null) return server;
                if (value == null || value.isEmpty) {
                  return 'Nama wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              label: 'Email',
              prefixIcon: Icon(Icons.email_outlined, color: iconColor),
              validator: (value) {
                final server = _serverError('email');
                if (server != null) return server;
                if (value == null || value.isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!value.contains('@')) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              label: 'Nomor Whatsapp',
              prefixIcon: Icon(Icons.phone_outlined, color: iconColor),
              validator: (value) {
                final server = _serverError('phone');
                if (server != null) return server;
                if (value == null || value.trim().isEmpty) {
                  return 'Nomor telepon wajib diisi';
                }
                final digits = value.trim().replaceAll(RegExp(r'[\D]'), '');
                if (digits.length < 8 || digits.length > 15) {
                  return 'Masukkan nomor telepon yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomField(
              controller: _passwordController,
              obscured: _obscurePassword,
              label: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded, color: iconColor),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: iconColor,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
              validator: (value) {
                final server = _serverError('password');
                if (server != null) return server;
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (value.length < 6) return 'Minimal 6 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomField(
              controller: _confirmPasswordController,
              obscured: _obscurePassword,
              label: 'Konfirmasi Password',
              prefixIcon: Icon(Icons.lock_outline_rounded, color: iconColor),
              validator: (value) {
                final server = _serverError('password_confirmation');
                if (server != null) return server;
                if (value != _passwordController.text) {
                  return 'Password tidak sama';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTerms(isDark),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Daftar',
              variant: CustomButtonVariant.primary,
              suffixIcon: Icons.arrow_forward_rounded,
              height: 52,
              borderRadius: 14,
              isLoading: _isLoading,
              onPressed: _handleRegister,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTerms(bool isDark) {
    const linkStyle = TextStyle(
      fontWeight: FontWeight.bold,
      decoration: TextDecoration.underline,
    );

    return Row(
      children: [
        Checkbox(
          value: _isTermsChecked,
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          onChanged: (val) => setState(() => _isTermsChecked = val ?? false),
        ),
        Expanded(
          child: Text.rich(
            const TextSpan(
              text: 'Saya menyetujui ',
              children: [
                TextSpan(text: 'Syarat & Ketentuan ', style: linkStyle),
                TextSpan(text: 'serta '),
                TextSpan(text: 'Kebijakan Privasi ', style: linkStyle),
                TextSpan(text: 'yang berlaku.'),
              ],
            ),
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? AppColors.muted : AppColors.grey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginSection(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun?',
          style: TextStyle(color: isDark ? AppColors.muted : AppColors.grey),
        ),
        CustomButton(
          text: 'Masuk',
          variant: CustomButtonVariant.ghost,
          foregroundColor: isDark ? AppColors.white : AppColors.primary,
          isExpanded: false,
          onPressed: () => context.push(AppRoutes.login),
        ),
      ],
    );
  }
}
