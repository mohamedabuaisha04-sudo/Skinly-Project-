import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';
import 'package:skinly_project/model/onboarding_model.dart';

class OnboardindWidget extends StatelessWidget {
  final onboarding onboard;

  const OnboardindWidget({required this.onboard, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 27.h),
      child: Stack(
        children: [


          Container(
            padding: EdgeInsets.only( left: 27.w, right: 27.w),
            child: Image.asset(
              onboard.image,
            ),
          ),

          Container(

            margin: EdgeInsets.only(top: 484.h, left: 27.w, right: 27.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(24.r)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ColorsManager.white.withOpacity(1.0),
                  ColorsManager.white.withOpacity(0.0),
                ],
              ),
            ),
          ),


          Positioned(top: 520.h,
            left: 44.w,
            right: 82.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  onboard.title,
                  style: TextStyle(
                    color: ColorsManager.darkcolor,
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