import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';
import 'package:skinly_project/model/onboarding_model.dart';

class OnboardindWidget extends StatelessWidget {
  final Onboarding onboard;

  const OnboardindWidget({required this.onboard, super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(top: 27.h),
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.only(left: 27.w, right: 27.w),
            child: Image.asset(onboard.image),
          ),

          Container(
            margin: EdgeInsets.only(top: 484.h, left: 27.w, right: 27.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(24.r)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  isDark ? const Color(0xFF121212) : ColorsManager.white.withValues(alpha: 1.0),
                  isDark ? const Color(0x00121212) : ColorsManager.white.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),

          Positioned(
            top: 520.h,
            left: 44.w,
            right: 82.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  onboard.title,
                  style: TextStyle(
                    color: isDark ? ColorsManager.whiteColor : ColorsManager.darkcolor,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
