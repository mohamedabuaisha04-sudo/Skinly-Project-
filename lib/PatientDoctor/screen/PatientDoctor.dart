import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:skinly_project/core/resources/AssetsManager.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';

import '../../core/resources/RoutesManager.dart';
import '../../l10n/app_localizations.dart';
import '../widget/RoleCard.dart';

class PatientDoctor extends StatelessWidget {
  const PatientDoctor({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: Theme.of(context).brightness == Brightness.dark
                ? [const Color(0xFF121212), const Color(0xFF1E1E1E)]
                : [ColorsManager.greenColor, ColorsManager.green],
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
              l10n.t('choose_account_type'),
              style: const TextStyle(
                fontSize: 16,
                color: ColorsManager.whiteColor,
              ),
            ),

            const SizedBox(height: 40),
            RoleCard(
              title: l10n.t('im_patient'),
              subtitle: l10n.t('patient_desc'),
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
              title: l10n.t('im_doctor'),
              subtitle: l10n.t('doctor_desc'),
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
              l10n.t('ai_powered'),
              style: const TextStyle(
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
