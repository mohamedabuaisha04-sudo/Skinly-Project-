import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';

import '../../core/resources/AssetsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../l10n/app_localizations.dart';

class LoginOrRegister extends StatelessWidget {
  const LoginOrRegister({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AssetsManager.logo, height: 293.h),

                Text(
                  l10n.t('lets_get_started'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? const Color(0xFF333333),
                  ),
                ),

                const SizedBox(height: 10),

                // ── Description ────────────────────────
                Text(
                  l10n.t('login_desc'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFF777777),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 48),

                // ── Login Button ───────────────────────
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, RoutesManager.LoginScreen);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsManager.greenColor,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                    child: Text(
                    l10n.t('login'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: ColorsManager.whiteColor,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Sign Up Button ─────────────────────
                OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, RoutesManager.RegisterScreen);
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 55),
                    side: const BorderSide(
                      color: ColorsManager.greenColor,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.t('sign_up'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: ColorsManager.greenColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
