import 'package:flutter/material.dart';
import 'package:skinly_project/core/resources/AssetsManager.dart';

import '../../auth/services/auth_repository.dart';
import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../core/reusable_componets/CustomTextField.dart';
import '../../l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ── Controllers ─────────────────────────────
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  bool _isValidEmail(String value) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
      return;
    }

    Navigator.pushReplacementNamed(context, RoutesManager.LoginOrRegister);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthRepository.instance.login(
        email: emailController.text,
        password: passwordController.text,
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesManager.HomeScreen,
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).t('something_went_wrong')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: ColorsManager.grayColor,
            size: 20,
          ),
          onPressed: _goBack,
        ),
        centerTitle: true,
        title: Text(
          l10n.t('login'),
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color ?? Colors.black87,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // ── Email Field ────────────────────────
                CustomField(
                  hint: l10n.t('enter_email'),
                  keyboard: TextInputType.emailAddress,
                  controller: emailController,
                  validation: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.t('email_empty');
                    }
                    if (!_isValidEmail(value.trim())) {
                      return l10n.t('valid_email');
                    }
                    return null;
                  },
                  prefix: AssetsManager.sms, // عدلي المسار لو عندك
                ),

                const SizedBox(height: 16),

                // ── Password Field ─────────────────────
                CustomField(
                  hint: l10n.t('enter_password'),
                  keyboard: TextInputType.text,
                  controller: passwordController,
                  isPassword: true,
                  validation: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.t('password_empty');
                    }
                    if (value.length < 6) {
                      return l10n.t('password_length');
                    }
                    return null;
                  },
                  prefix: AssetsManager.lock, // عدلي المسار لو عندك
                ),

                const SizedBox(height: 8),

                // ── Forgot Password ────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        RoutesManager.ForgotPasswordScreen,
                        arguments: emailController.text.trim(),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF2A9D8F),
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.t('forgot_password'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Login Button ──────────────────────
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsManager.greenColor,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          l10n.t('login'),
                          style: const TextStyle(
                            fontSize: 16,
                            color: ColorsManager.whiteColor,
                          ),
                        ),
                ),

                const SizedBox(height: 24),

                // ── Sign Up Row ──────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.t('dont_have_account'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey.shade600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RoutesManager.RegisterScreen,
                        );
                      },
                      child: Text(
                        l10n.t('sign_up'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2A9D8F),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── OR Divider ───────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: Colors.grey.shade300, thickness: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        l10n.t('or'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Colors.grey.shade300, thickness: 1),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── Google Sign-In Button ─────────────
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
