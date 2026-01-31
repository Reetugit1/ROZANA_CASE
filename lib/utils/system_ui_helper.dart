import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/casino_widgets.dart';

class SystemUIHelper {
  /// Configure system navigation bar for light theme (main app theme)
  static void setLightSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: CasinoTheme.primaryBlue,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: CasinoTheme.darkBlue,
      ),
    );
  }

  /// Configure system navigation bar for dark backgrounds
  static void setDarkSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CasinoTheme.textDark,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.black,
      ),
    );
  }

  /// Configure system navigation bar for game screen (gradient background)
  static void setGameSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CasinoTheme.primaryBlue.withValues(alpha: 0.9),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: CasinoTheme.darkBlue,
      ),
    );
  }

  /// Configure system navigation bar for success screens (green theme)
  static void setSuccessSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CasinoTheme.successGreen,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: CasinoTheme.successGreen.withValues(alpha: 0.8),
      ),
    );
  }

  /// Configure system navigation bar for error screens (red theme)
  static void setErrorSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CasinoTheme.errorRed,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: CasinoTheme.errorRed.withValues(alpha: 0.8),
      ),
    );
  }

  /// Reset to default system UI (matches app theme)
  static void resetSystemUI() {
    setLightSystemUI();
  }
}
