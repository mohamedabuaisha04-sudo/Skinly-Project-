import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'ChatBot/screen/ChatBotScreen.dart';
import 'Home/screen/HomeScreen.dart';
import 'LoginOrRegister/screen/LoginOrRegister.dart';
import 'LoginScreen/Screen/LoginScreen.dart';
import 'PatientDoctor/screen/PatientDoctor.dart';
import 'RegisterScreen/Screen/RegisterScreen.dart';
import 'auth/screen/AuthLoadingScreen.dart';
import 'core/resources/RoutesManager.dart';
import 'onboarding/screen/onboarding.dart';

void main() {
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
        return MaterialApp(
          title: 'Flutter Demo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          initialRoute: RoutesManager.AuthLoadingScreen,
          routes: {
            RoutesManager.AuthLoadingScreen: (_) => const AuthLoadingScreen(),
            RoutesManager.OnboardingScreen: (_) => OnboardingScreen(),
            RoutesManager.PatientDoctor: (_) => PatientDoctor(),
            RoutesManager.LoginOrRegister: (_) => LoginOrRegister(),
            RoutesManager.LoginScreen: (_) => LoginScreen(),
            RoutesManager.RegisterScreen: (_) => const RegisterScreen(),
            RoutesManager.HomeScreen: (_) => const HomeScreen(),
            RoutesManager.ChatBotScreen: (_) => const ChatBotScreen(),
          },
        );
      },
    );
  }
}
