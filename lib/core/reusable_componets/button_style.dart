import 'package:flutter/material.dart';
import '../resources/ColorsManager.dart';

class AppButtonStyles {

  static final ButtonStyle filledButtonStyle =
  ElevatedButton.styleFrom(
    backgroundColor: ColorsManager.greenColor,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 55),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    elevation: 0,
    textStyle: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );

  static final ButtonStyle outlinedButtonStyle =
  OutlinedButton.styleFrom(
    foregroundColor: ColorsManager.greenColor,
    backgroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 55),
    side: const BorderSide(
      color: ColorsManager.greenColor,
      width: 1.8,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    textStyle: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );
}