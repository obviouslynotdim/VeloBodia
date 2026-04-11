import 'package:flutter/material.dart';

///
/// Definition of App colors.
///
class AppColors {
  static Color primary = const Color(0xFFFF5948);

  // Bellow colors never changes with theme :
  static Color neutralDark = const Color(0xFF054752);
  static Color neutralLight = const Color(0xFF708C91);
  static Color neutral = const Color(0xFF3D5C62);
  static Color neutralLighter = const Color(0xFF92A7AB);
  static Color greyLight = const Color(0xFFE2E2E2);

  static Color get text => neutralDark;
  static Color get textLight => neutralLight;
  static Color get iconNormal => neutral;
  static Color get iconLight => neutralLighter;
  static Color get disabled => greyLight;
}

///
/// Definition of App text styles.
///
class AppTextStyles {
  static TextStyle heading = const TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w500,
  );

  static TextStyle body = const TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w400,
  );

  static TextStyle label = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
  );
}

///
/// Definition of App Theme.
///
ThemeData appTheme = ThemeData(
  fontFamily: 'Eesti',
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: Colors.white,
);
