import 'package:flutter/material.dart';
import 'package:whatsapp_bloc/app_const/app_colors.dart';

class AppThemeData {
  static ThemeData themeData() {
    final colorScheme = ColorScheme.fromSeed(
      background: AppColors.whiteColor,
      seedColor: AppColors.whiteColor,
      onPrimary: AppColors.greenColor,
      tertiary: AppColors.blackColor
    );
    return ThemeData(

      // scaffoldBackgroundColor: AppColors.greyColor.withValues(alpha: 0.1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.transparentColor,
        indicatorColor: AppColors.transparentColor,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: AppColors.blueColor,
              fontWeight: FontWeight.bold,
            );
          }
          return TextStyle(color: AppColors.greyColor);
        }),
        overlayColor: WidgetStatePropertyAll(AppColors.transparentColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.greenColor,
          elevation: 5,
        ),
      ),
      appBarTheme: AppBarTheme(),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory),
      ),
      textTheme: TextTheme(
        bodyMedium: TextStyle(
          color: colorScheme.tertiary,
          fontSize: 14
        ),
        displayMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: colorScheme.background,
        ),
        displaySmall: TextStyle(fontSize: 20, color: Colors.black),
        labelLarge: TextStyle(
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 4.0,
              color: Colors.black26,
            ),
          ],
          color: colorScheme.onPrimary,
          fontSize: 25,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
