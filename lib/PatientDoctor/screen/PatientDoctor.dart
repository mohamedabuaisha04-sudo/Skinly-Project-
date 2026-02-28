import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:skinly_project/core/resources/AssetsManager.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';

import '../../core/resources/RoutesManager.dart';
import '../widget/RoleCard.dart';

class PatientDoctor extends StatelessWidget {
  const PatientDoctor({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ColorsManager.greenColor,
              ColorsManager.green],
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.only(top: 36.h,left: 157.w,right: 157.w),
              child: Image.asset(
                AssetsManager.image,
                height: 72.h,
                width: 80.w,
              ),
            ),
            SizedBox(height: 16.h,),
            const Text(
              "Skinly",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: ColorsManager.whiteColor,
              ),
            ),
            SizedBox(height: 16.h,),
            Text(
              "Choose your account type",
              style: TextStyle(
                fontSize: 16,
                color: ColorsManager.whiteColor,
              ),
            ),

            const SizedBox(height: 40),
            RoleCard(
              title: "I'm a Patient",
              subtitle: "Scan your skin, get diagnosis and recommendations",
              icon: SvgPicture.asset(
                AssetsManager.icon,
                height: 30,
                width: 30,
              ),
              onTap: () {
                Navigator.pushReplacementNamed(
                  context,
                  RoutesManager.LoginOrRegister,
                );
              },
            ),

            /// Doctor Card
            RoleCard(
              title: "I'm a Doctor",
              subtitle: "Check all customers, review their history and generate reports",
              icon: SvgPicture.asset(
                AssetsManager.icon2,
                height: 30,
                width: 30,
              ),
              onTap: () {
                Navigator.pushReplacementNamed(
                  context,
                  RoutesManager.LoginOrRegister,
                );
              },
            ),

            SizedBox(height: 48.h,),
            Text(
              "Professional skin analysis powered by AI",
              style: TextStyle(
                fontSize: 16,
                color: ColorsManager.whiteColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
