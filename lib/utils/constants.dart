import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'CurrenSee';
  static const String appTagline = 'Convert Currency Instantly';

  // Styling Rules (Rules.md)
  static const double minButtonHeight = 48.0;
  static const double borderRadius = 12.0;

  // Consistent Paddings
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  // Colors (Design.md)
  static const Color primaryColor = Color(0xff1E88E5);
  static const Color secondaryColor = Color(0xff43A047);
  
  // Backgrounds
  static const Color backgroundLight = Color(0xffFFFFFF);
  static const Color backgroundDark = Color(0xff121212);

  // Text Colors
  static const Color textLight = Color(0xff212121);
  static const Color textDark = Color(0xffFFFFFF);

  // States
  static const Color errorColor = Color(0xffE53935);
  static const Color successColor = Color(0xff4CAF50);
  
  // Helper for paddings as widgets
  static const SizedBox spaceSmall = SizedBox(height: paddingSmall, width: paddingSmall);
  static const SizedBox spaceMedium = SizedBox(height: paddingMedium, width: paddingMedium);
  static const SizedBox spaceLarge = SizedBox(height: paddingLarge, width: paddingLarge);
}
