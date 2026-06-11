import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5548E8);
  static const Color primaryLight = Color(0xFF9B96FF);

  // Secondary Colors
  static const Color secondary = Color(0xFF00D4AA);
  static const Color secondaryDark = Color(0xFF00B894);
  static const Color secondaryLight = Color(0xFF55EFC4);

  // Accent Colors
  static const Color accent = Color(0xFFFF6B6B);
  static const Color accentLight = Color(0xFFFF8787);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color background = Color(0xFFF8F9FE);
  static const Color surface = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textTertiary = Color(0xFFB2BEC3);
  static const Color textHint = Color(0xFFDFE6E9);

  // Status Colors
  static const Color success = Color(0xFF00B894);
  static const Color successLight = Color(0xFFE8F8F5);
  static const Color error = Color(0xFFD63031);
  static const Color errorLight = Color(0xFFFFE5E5);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color warningLight = Color(0xFFFFF9EC);
  static const Color info = Color(0xFF74B9FF);
  static const Color infoLight = Color(0xFFE8F4FF);

  // Border & Divider
  static const Color border = Color(0xFFE8EAED);
  static const Color divider = Color(0xFFF1F3F4);

  // Shadow
  static const Color shadow = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FE)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF6C63FF),
    Color(0xFF00D4AA),
    Color(0xFFFF6B6B),
    Color(0xFFFDCB6E),
    Color(0xFF74B9FF),
  ];

  // Wallet Colors
  static const Color walletBalance = Color(0xFF6C63FF);
  static const Color walletEarnings = Color(0xFF00D4AA);
  static const Color walletWithdrawal = Color(0xFFFF6B6B);

  // Task Colors
  static const Color taskPending = Color(0xFFFDCB6E);
  static const Color taskCompleted = Color(0xFF00B894);
  static const Color taskExpired = Color(0xFFB2BEC3);
}