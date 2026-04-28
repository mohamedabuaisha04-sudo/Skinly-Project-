import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skinly_project/core/resources/AssetsManager.dart';
import 'package:skinly_project/core/resources/ColorsManager.dart';
import 'package:skinly_project/model/onboarding_model.dart';
import '../../core/resources/RoutesManager.dart';
import '../../l10n/app_localizations.dart';
import '../widget/onboarding_widget.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController pagecontroller = PageController();
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<Onboarding> onboards = [
      Onboarding(title: l10n.t('onboarding.title1'), image: AssetsManager.screen1),
      Onboarding(title: l10n.t('onboarding.title2'), image: AssetsManager.screen2),
      Onboarding(title: l10n.t('onboarding.title3'), image: AssetsManager.screen3),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: pagecontroller,
              itemCount: onboards.length,
              onPageChanged: (index) {
                setState(() {
                  currentPageIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return OnboardindWidget(onboard: onboards[index]);
              },
            ),
            Positioned(
              top: 20.h,
              right: 20.w,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size(50.w, 30.h),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    RoutesManager.PatientDoctor,
                  );
                },
                child: Text(
                  l10n.t('skip'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            //indicator
            Positioned(
              top: 714.h,
              left: 45.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  onboards.length,
                  (index) => AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 5.w),
                    width: currentPageIndex == index ? 20.w : 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              top: 682.h,
              right: 45.w,
              child: GestureDetector(
                onTap: () {
                  if (currentPageIndex < onboards.length - 1) {
                    pagecontroller.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  } else {
                    Navigator.pushReplacementNamed(
                      context,
                      RoutesManager.PatientDoctor,
                    );
                  }
                },
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.black54
                            : ColorsManager.darkcolor,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 30.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
