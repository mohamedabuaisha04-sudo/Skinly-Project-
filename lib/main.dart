import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'ChatBot/screen/ChatBotScreen.dart';
import 'DoctorChat/screen/DoctorChatScreen.dart';
import 'History/screen/HistoryScreen.dart';
import 'Home/screen/HomeScreen.dart';
import 'ResetPassword/screen/CreateNewPasswordScreen.dart';
import 'ResetPassword/screen/ForgotPasswordScreen.dart';
import 'ResetPassword/screen/ResetPasswordSuccessScreen.dart';
import 'ResetPassword/screen/VerifyResetCodeScreen.dart';
import 'Premium/screen/PremiumPaymentDetailsScreen.dart';
import 'Premium/screen/PremiumSuccessScreen.dart';
import 'Premium/screen/PremiumSubscriptionScreen.dart';
import 'Premium/screen/PremiumWalletScreen.dart';
import 'LoginOrRegister/screen/LoginOrRegister.dart';
import 'LoginScreen/Screen/LoginScreen.dart';
import 'PatientDoctor/screen/PatientDoctor.dart';
import 'RegisterScreen/Screen/RegisterScreen.dart';
import 'ScanSkin/screen/ScanSkinScreen.dart';
import 'Settings/screen/SettingsScreen.dart';
import 'auth/screen/AuthLoadingScreen.dart';
import 'core/config/app_settings_controller.dart';
import 'core/resources/ColorsManager.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/resources/RoutesManager.dart';
import 'onboarding/screen/onboarding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettingsController.instance.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return AnimatedBuilder(
          animation: AppSettingsController.instance,
          builder: (context, _) => MaterialApp(
            title: 'Flutter Demo',
            debugShowCheckedModeBanner: false,
            locale: AppSettingsController.instance.locale,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: AppSettingsController.instance.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(seedColor: ColorsManager.greenColor),
              scaffoldBackgroundColor: const Color(0xFFF4F6FA),
              cardColor: Colors.white,
              dividerColor: const Color(0xFFE5E7EB),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                elevation: 0,
              ),
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: ColorsManager.greenColor,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: const Color(0xFF000000),
              cardColor: const Color(0xFF111111),
              dividerColor: const Color(0xFF2A2A2A),
              appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF000000), elevation: 0),
              textTheme: const TextTheme(
                bodyLarge: TextStyle(color: Colors.white),
                bodyMedium: TextStyle(color: Colors.white),
                bodySmall: TextStyle(color: Colors.white70),
                titleLarge: TextStyle(color: Colors.white),
                titleMedium: TextStyle(color: Colors.white),
                titleSmall: TextStyle(color: Colors.white),
              ),
            ),
            initialRoute: RoutesManager.AuthLoadingScreen,
            routes: {
              RoutesManager.AuthLoadingScreen: (_) => const AuthLoadingScreen(),
              RoutesManager.OnboardingScreen: (_) => OnboardingScreen(),
              RoutesManager.PatientDoctor: (_) => PatientDoctor(),
              RoutesManager.LoginOrRegister: (_) => LoginOrRegister(),
              RoutesManager.LoginScreen: (_) => LoginScreen(),
              RoutesManager.RegisterScreen: (_) => const RegisterScreen(),
              RoutesManager.ForgotPasswordScreen: (context) {
                final email = ModalRoute.of(context)?.settings.arguments?.toString();
                return ForgotPasswordScreen(initialEmail: email);
              },
              RoutesManager.VerifyResetCodeScreen: (context) {
                final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
                return VerifyResetCodeScreen(
                  email: args?['email']?.toString() ?? '',
                  demoCode: args?['code']?.toString(),
                );
              },
              RoutesManager.CreateNewPasswordScreen: (context) {
                final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
                return CreateNewPasswordScreen(
                  email: args?['email']?.toString() ?? '',
                  code: args?['code']?.toString() ?? '',
                );
              },
              RoutesManager.ResetPasswordSuccessScreen: (_) => const ResetPasswordSuccessScreen(),
              RoutesManager.HomeScreen: (_) => const HomeScreen(),
              RoutesManager.ChatBotScreen: (_) => const ChatBotScreen(),
              RoutesManager.SkinScanScreen: (_) => const ScanSkinScreen(),
              RoutesManager.HistoryScreen: (_) => const HistoryScreen(),
              RoutesManager.PremiumSubscriptionScreen: (_) => const PremiumSubscriptionScreen(),
              RoutesManager.PremiumPaymentDetailsScreen: (_) => const PremiumPaymentDetailsScreen(),
              RoutesManager.PremiumWalletScreen: (_) => const PremiumWalletScreen(),
              RoutesManager.PremiumSuccessScreen: (context) {
                final method = ModalRoute.of(context)?.settings.arguments?.toString() ?? 'Card';
                return PremiumSuccessScreen(method: method);
              },
              RoutesManager.DoctorChatScreen: (_) => const DoctorChatScreen(),
              RoutesManager.SettingsScreen: (_) => const SettingsScreen(),
            },
          ),
        );
      },
    );
  }
}
