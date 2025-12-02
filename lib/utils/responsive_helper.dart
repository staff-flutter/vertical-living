// import 'package:flutter/material.dart';

// class ResponsiveHelper {
//   final BuildContext context;
//   late final double screenWidth;
//   late final double screenHeight;
//   late final bool isSmallScreen;
//   late final bool isMediumScreen;
//   late final bool isLargeScreen;
//   late final bool isTinyScreen;
  
//   ResponsiveHelper(this.context) {
//     screenWidth = MediaQuery.of(context).size.width;
//     screenHeight = MediaQuery.of(context).size.height;
//     isTinyScreen = screenWidth < 360;
//     isSmallScreen = screenWidth >= 360 && screenWidth < 600;
//     isMediumScreen = screenWidth >= 600 && screenWidth < 900;
//     isLargeScreen = screenWidth >= 900;
//   }
  
//   // Responsive font sizes
//   double getFontSize(double baseSize) {
//     if (isTinyScreen) return baseSize * 0.85;
//     if (isSmallScreen) return baseSize * 0.95;
//     if (isMediumScreen) return baseSize * 1.1;
//     return baseSize * 1.2;
//   }
  
//   // Responsive spacing
//   double getSpacing(double baseSpacing) {
//     if (isTinyScreen) return baseSpacing * 0.7;
//     if (isSmallScreen) return baseSpacing * 0.85;
//     if (isMediumScreen) return baseSpacing * 1.0;
//     return baseSpacing * 1.1;
//   }
  
//   // Responsive padding
//   EdgeInsets getHorizontalPadding() {
//     if (isTinyScreen) return const EdgeInsets.symmetric(horizontal: 16);
//     if (isSmallScreen) return const EdgeInsets.symmetric(horizontal: 24);
//     if (isMediumScreen) return const EdgeInsets.symmetric(horizontal: 60);
//     return const EdgeInsets.symmetric(horizontal: 80);
//   }
  
//   // Responsive vertical padding
//   EdgeInsets getVerticalPadding() {
//     final basePadding = screenHeight * 0.02;
//     return EdgeInsets.symmetric(vertical: basePadding.clamp(16.0, 40.0));
//   }
  
//   // Responsive card padding
//   EdgeInsets getCardPadding() {
//     if (isTinyScreen) return const EdgeInsets.all(20);
//     if (isSmallScreen) return const EdgeInsets.all(28);
//     if (isMediumScreen) return const EdgeInsets.all(40);
//     return const EdgeInsets.all(50);
//   }
  
//   // Responsive icon size
//   double getIconSize(double baseSize) {
//     if (isTinyScreen) return baseSize * 0.75;
//     if (isSmallScreen) return baseSize * 0.9;
//     if (isMediumScreen) return baseSize * 1.1;
//     return baseSize * 1.2;
//   }
  
//   // Responsive container size
//   double getIconContainerSize(double baseSize) {
//     if (isTinyScreen) return baseSize * 0.75;
//     if (isSmallScreen) return baseSize * 0.9;
//     return baseSize;
//   }
  
//   // Responsive button height
//   double getButtonHeight() {
//     if (isTinyScreen) return 48;
//     if (isSmallScreen) return 52;
//     return 56;
//   }
  
//   // Responsive max width for card
//   double getMaxCardWidth() {
//     final baseWidth = screenWidth * 0.9;
//     if (isTinyScreen) return baseWidth.clamp(280.0, 340.0);
//     if (isSmallScreen) return baseWidth.clamp(320.0, 500.0);
//     if (isMediumScreen) return baseWidth.clamp(400.0, 600.0);
//     return baseWidth.clamp(500.0, 700.0);
//   }
// }

import 'package:flutter/material.dart';

class ResponsiveHelper {
  final BuildContext context;
  late final double screenWidth;
  late final double screenHeight;
  late final double safeWidth;
  late final double safeHeight;
  late final bool isPortrait;
  late final bool isLandscape;
  late final bool isSmallScreen;
  late final bool isMediumScreen;
  late final bool isLargeScreen;
  late final bool isTinyScreen;
  late final bool isTablet;
  late final bool isMobile;
  late final EdgeInsets safeAreaPadding;
  
  ResponsiveHelper(this.context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final padding = mediaQuery.padding;
    
    screenWidth = size.width;
    screenHeight = size.height;
    safeWidth = screenWidth - padding.left - padding.right;
    safeHeight = screenHeight - padding.top - padding.bottom;
    safeAreaPadding = padding;
    
    isPortrait = screenHeight > screenWidth;
    isLandscape = screenWidth > screenHeight;
    
    // Adaptive breakpoints based on both width and height
    final minDimension = screenWidth < screenHeight ? screenWidth : screenHeight;
    final maxDimension = screenWidth > screenHeight ? screenWidth : screenHeight;
    
    isTinyScreen = minDimension < 360 || maxDimension < 640;
    isSmallScreen = minDimension >= 360 && minDimension < 600 && maxDimension < 960;
    isMediumScreen = minDimension >= 600 && minDimension < 900;
    isLargeScreen = minDimension >= 900;
    
    isTablet = minDimension >= 600;
    isMobile = minDimension < 600;
  }
  
  double getFontSize(double baseSize) {
    // Scale based on screen density and size
    final scaleFactor = MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3);
    
    if (isTinyScreen) return (baseSize * 0.85 * scaleFactor).clamp(10.0, 24.0);
    if (isSmallScreen) return (baseSize * 0.95 * scaleFactor).clamp(12.0, 28.0);
    if (isMediumScreen) return (baseSize * 1.1 * scaleFactor).clamp(14.0, 32.0);
    return (baseSize * 1.2 * scaleFactor).clamp(16.0, 36.0);
  }
  
  double getSpacing(double baseSpacing) {
    if (isTinyScreen) return baseSpacing * 0.7;
    if (isSmallScreen) return baseSpacing * 0.85;
    if (isMediumScreen) return baseSpacing * 1.0;
    return baseSpacing * 1.1;
  }
  
  EdgeInsets getHorizontalPadding() {
    final basePadding = isMobile ? 16.0 : 24.0;
    return EdgeInsets.symmetric(
      horizontal: basePadding + (isLandscape && isMobile ? safeAreaPadding.left : 0),
    );
  }
  double fs(double x) {
    final width = MediaQuery.of(context).size.width;
    // Responsive font size
    return width >= 800 ? x + 2 : width >= 480 ? x + 0.5 : x;
  }

  double space(double x) {
    final width = MediaQuery.of(context).size.width;
    return width >= 800 ? x * 1.2 : x;
  }
  double sp(double x) => isMobile ? x - 2 : x;
  double gap(double x) => isMobile ? x * 0.8 : x;
  
  EdgeInsets getVerticalPadding() {
    final basePadding = screenHeight * 0.02;
    return EdgeInsets.symmetric(vertical: basePadding.clamp(16.0, 40.0));
  }
  
  EdgeInsets getCardPadding() {
    if (isTinyScreen) return const EdgeInsets.all(20);
    if (isSmallScreen) return const EdgeInsets.all(28);
    if (isMediumScreen) return const EdgeInsets.all(40);
    return const EdgeInsets.all(50);
  }
  
  double getIconSize(double baseSize) {
    if (isTinyScreen) return baseSize * 0.75;
    if (isSmallScreen) return baseSize * 0.9;
    if (isMediumScreen) return baseSize * 1.1;
    return baseSize * 1.2;
  }
  
  double getIconContainerSize(double baseSize) {
    if (isTinyScreen) return baseSize * 0.75;
    if (isSmallScreen) return baseSize * 0.9;
    return baseSize;
  }

  double getButtonHeight({bool compact = false}) {
    if (isTinyScreen) return 48;
    if (isSmallScreen) return 52;
    return 56;
  }
  
  double getMaxCardWidth() {
    final baseWidth = screenWidth * 0.9;
    if (isTinyScreen) return baseWidth.clamp(280.0, 340.0);
    if (isSmallScreen) return baseWidth.clamp(320.0, 500.0);
    if (isMediumScreen) return baseWidth.clamp(400.0, 600.0);
    return baseWidth.clamp(500.0, 700.0);
  }
  
  double getDialogWidth() {
    if (isTinyScreen) return screenWidth * 0.95;
    if (isSmallScreen) return screenWidth * 0.9;
    if (isMediumScreen) return 500;
    return 600;
  }
  
  double getWidth(double baseWidth) {
    return baseWidth;
  }
  
  double getHeight(double baseHeight) {
    return baseHeight;
  }
  
  // Additional responsive utilities
  EdgeInsets getPagePadding() {
    if (isTinyScreen) return const EdgeInsets.all(12);
    if (isSmallScreen) return const EdgeInsets.all(16);
    if (isMediumScreen) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }
  
  EdgeInsets getCardMargin() {
    if (isTinyScreen) return const EdgeInsets.all(8);
    if (isSmallScreen) return const EdgeInsets.all(12);
    return const EdgeInsets.all(16);
  }
  
  double getAppBarHeight() {
    if (isTinyScreen) return 48;
    if (isSmallScreen) return 52;
    return 56;
  }
  
  int getGridCrossAxisCount() {
    if (isTinyScreen) return 1;
    if (isSmallScreen) return 1;
    if (isMediumScreen) return 2;
    return 3;
  }
  
  double getListTileHeight() {
    if (isTinyScreen) return 60;
    if (isSmallScreen) return 68;
    return 72;
  }
  
  EdgeInsets getSafeAreaPadding() => safeAreaPadding;
  
  // Adaptive padding that considers orientation and safe areas
  EdgeInsets getAdaptivePadding() {
    final basePadding = isMobile ? 16.0 : 24.0;
    return EdgeInsets.only(
      left: basePadding + safeAreaPadding.left,
      right: basePadding + safeAreaPadding.right,
      top: basePadding + safeAreaPadding.top,
      bottom: basePadding + safeAreaPadding.bottom,
    );
  }
  
  // Safe content area dimensions
  double get safeContentWidth => safeWidth - (isMobile ? 32 : 48);
  double get safeContentHeight => safeHeight - (isMobile ? 32 : 48);
  
  // Orientation-aware spacing
  double getOrientationSpacing(double baseSpacing) {
    final multiplier = isLandscape && isMobile ? 0.7 : 1.0;
    return getSpacing(baseSpacing) * multiplier;
  }
  
  // Adaptive column count for grids
  int getAdaptiveColumns({int mobileColumns = 1, int tabletColumns = 2, int desktopColumns = 3}) {
    if (isTinyScreen) return 1;
    if (isMobile) return mobileColumns;
    if (isMediumScreen) return tabletColumns;
    return desktopColumns;
  }
  
  // Adaptive dialog constraints
  BoxConstraints getDialogConstraints() {
    return BoxConstraints(
      maxWidth: isTablet ? 600 : safeWidth * 0.9,
      maxHeight: safeHeight * 0.8,
      minWidth: isMobile ? safeWidth * 0.8 : 400,
    );
  }
}


