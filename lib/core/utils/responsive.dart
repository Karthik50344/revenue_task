import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 650;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 650 &&
          MediaQuery.of(context).size.width < 1100;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1100;

  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double screenWidth(BuildContext context, double percentage) =>
      MediaQuery.of(context).size.width * percentage;

  static double screenHeight(BuildContext context, double percentage) =>
      MediaQuery.of(context).size.height * percentage;

  // Responsive padding
  static EdgeInsets padding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(32);
    }
  }

  // Responsive horizontal padding
  static EdgeInsets horizontalPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: 16);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24);
    } else {
      return const EdgeInsets.symmetric(horizontal: 32);
    }
  }

  // Responsive vertical padding
  static EdgeInsets verticalPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(vertical: 16);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(vertical: 24);
    } else {
      return const EdgeInsets.symmetric(vertical: 32);
    }
  }

  // Responsive font size
  static double fontSize(BuildContext context, double mobileSize) {
    if (isMobile(context)) {
      return mobileSize;
    } else if (isTablet(context)) {
      return mobileSize * 1.1;
    } else {
      return mobileSize * 1.2;
    }
  }

  // Responsive spacing
  static double spacing(BuildContext context, double mobileSpacing) {
    if (isMobile(context)) {
      return mobileSpacing;
    } else if (isTablet(context)) {
      return mobileSpacing * 1.2;
    } else {
      return mobileSpacing * 1.5;
    }
  }

  // Max width for content (useful for web)
  static double maxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 1200;
    } else if (isTablet(context)) {
      return 800;
    } else {
      return double.infinity;
    }
  }

  // Grid column count based on screen size
  static int gridColumnCount(BuildContext context) {
    if (isMobile(context)) {
      return 2;
    } else if (isTablet(context)) {
      return 3;
    } else {
      return 4;
    }
  }

  // Card width for grid items
  static double cardWidth(BuildContext context) {
    if (isMobile(context)) {
      return (width(context) - 48) / 2; // 2 columns with padding
    } else if (isTablet(context)) {
      return (width(context) - 72) / 3; // 3 columns with padding
    } else {
      return 280; // Fixed width for desktop
    }
  }

  // Responsive value - returns different values based on screen size
  static T responsiveValue<T>(
      BuildContext context, {
        required T mobile,
        T? tablet,
        T? desktop,
      }) {
    if (isDesktop(context) && desktop != null) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }
}