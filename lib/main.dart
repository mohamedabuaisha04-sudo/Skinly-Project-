import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'LoginOrRegister/screen/LoginOrRegister.dart';
import 'LoginScreen/Screen/LoginScreen.dart';
import 'PatientDoctor/screen/PatientDoctor.dart';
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
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
            ),
          ),
          initialRoute: RoutesManager.OnboardingScreen,
          routes: {
            RoutesManager.OnboardingScreen: (_) => OnboardingScreen(),
            RoutesManager.PatientDoctor: (_) => PatientDoctor(),
            RoutesManager.LoginOrRegister: (_) => LoginOrRegister(),

            RoutesManager.LoginScreen: (_) => LoginScreen(),

          },
        );
      },
    );
  }
}