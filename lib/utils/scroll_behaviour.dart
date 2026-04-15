import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// High-performance scroll behavior optimized for 120Hz+ displays
class HighPerformanceScrollBehavior extends ScrollBehavior {
  const HighPerformanceScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // Use BouncingScrollPhysics for smooth, responsive scrolling at high refresh rates
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildViewportChrome(
    BuildContext context,
    Widget child,
    AxisDirection axisDirection,
  ) {
    // Remove glow effect for iOS/macOS
    if (defaultTargetPlatform == TargetPlatform.iOS || 
        defaultTargetPlatform == TargetPlatform.macOS) {
      return child;
    }
    
    // Add subtle glow for Android and other platforms
    return GlowingOverscrollIndicator(
      axisDirection: axisDirection,
      color: Colors.blue.shade300.withOpacity(0.5),
      child: child,
    );
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}
