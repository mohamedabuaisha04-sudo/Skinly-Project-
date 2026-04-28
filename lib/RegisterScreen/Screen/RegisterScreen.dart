import 'package:flutter/material.dart';

import '../../auth/services/auth_repository.dart';
import '../../core/resources/AssetsManager.dart';
import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../core/reusable_componets/CustomTextField.dart';
import '../../l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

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

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthRepository.instance.register(
        name: nameController.text,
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
          l10n.t('register'),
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
              children: [
                const SizedBox(height: 28),
                CustomField(
                  hint: l10n.t('enter_name'),
                  keyboard: TextInputType.name,
                  controller: nameController,
                  validation: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.t('name_empty');
                    }
                    return null;
                  },
                  prefix: AssetsManager.sms,
                ),
                const SizedBox(height: 16),
                CustomField(
                  hint: l10n.t('enter_email'),
                  keyboard: TextInputType.emailAddress,
                  controller: emailController,
                  validation: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.t('email_empty');
                    }
                    if (!_isValidEmail(value.trim())) {
                      return l10n.t('valid_email');
                    }
                    return null;
                  },
                  prefix: AssetsManager.sms,
                ),
                const SizedBox(height: 16),
                CustomField(
                  hint: l10n.t('enter_password'),
                  keyboard: TextInputType.visiblePassword,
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
                  prefix: AssetsManager.lock,
                ),
                const SizedBox(height: 16),
                CustomField(
                  hint: l10n.t('confirm_password'),
                  keyboard: TextInputType.visiblePassword,
                  controller: confirmPasswordController,
                  isPassword: true,
                  validation: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.t('confirm_password_empty');
                    }
                    if (value != passwordController.text) {
                      return l10n.t('passwords_no_match');
                    }
                    return null;
                  },
                  prefix: AssetsManager.lock,
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isLoading ? null : _register,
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
                          l10n.t('create_account'),
                          style: const TextStyle(
                            fontSize: 16,
                            color: ColorsManager.whiteColor,
                          ),
                        ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.t('already_have_account'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey.shade600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, RoutesManager.LoginScreen);
                      },
                      child: Text(
                        l10n.t('login'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2A9D8F),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
