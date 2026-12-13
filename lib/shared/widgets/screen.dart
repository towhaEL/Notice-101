import 'package:flutter/material.dart';

/// The layout a [Screen] resolved to for the current window.
enum ScreenLayout { mobilePortrait, mobileLandscape, tablet }

/// Material 3 window size classes, keyed off the window's width.
enum WindowSize {
  compact, // < 600: phones, or any window narrowed to phone width
  medium, // 600 – 839: small tablets, half-screen tablet windows
  expanded, // 840 – 1199: tablets
  large; // >= 1200: large tablets, desktop, web

  bool get isAtLeastMedium => index >= WindowSize.medium.index;
}

/// Thresholds for [WindowSize], in raw logical pixels.
abstract final class WindowSizeBreakpoint {
  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;

  /// Below this height a window is phone-in-landscape shaped, whatever its width.
  static const double compactHeight = 480;
}

/// Base class for a screen with per-form-factor layouts (from the starter
/// template). Subclasses implement [buildMobilePortraitView] and may override
/// [buildMobileLandscapeView] and [buildTabletView]. Tablet falls back to
/// landscape, then portrait; landscape falls back to portrait.
///
/// Layout comes from the window's width and height, never the aspect ratio,
/// so split-screen and resized windows resolve by the size they actually have.
abstract class Screen extends StatelessWidget {
  const Screen({super.key});

  @override
  Widget build(BuildContext context) =>
      buildViewWrapper(child: _getProperWidget(context));

  static WindowSize windowSizeOf(double width) {
    if (width < WindowSizeBreakpoint.medium) return WindowSize.compact;
    if (width < WindowSizeBreakpoint.expanded) return WindowSize.medium;
    if (width < WindowSizeBreakpoint.large) return WindowSize.expanded;
    return WindowSize.large;
  }

  static ScreenLayout layoutOf(Size size) {
    if (size.height < WindowSizeBreakpoint.compactHeight) {
      return ScreenLayout.mobileLandscape;
    }
    if (windowSizeOf(size.width).isAtLeastMedium) return ScreenLayout.tablet;
    return size.width > size.height
        ? ScreenLayout.mobileLandscape
        : ScreenLayout.mobilePortrait;
  }

  // sizeOf, not of: keyboard insets and other media changes don't rebuild.
  static ScreenLayout layout(BuildContext context) =>
      layoutOf(MediaQuery.sizeOf(context));

  static bool isMobilePortrait(BuildContext context) =>
      layout(context) == ScreenLayout.mobilePortrait;

  static bool isMobileLandscape(BuildContext context) =>
      layout(context) == ScreenLayout.mobileLandscape;

  static bool isTablet(BuildContext context) =>
      layout(context) == ScreenLayout.tablet;

  Widget _getProperWidget(BuildContext context) {
    return switch (layout(context)) {
      ScreenLayout.tablet =>
        buildTabletView(context) ??
            buildMobileLandscapeView(context) ??
            buildMobilePortraitView(context),
      ScreenLayout.mobileLandscape =>
        buildMobileLandscapeView(context) ?? buildMobilePortraitView(context),
      ScreenLayout.mobilePortrait => buildMobilePortraitView(context),
    };
  }

  Widget buildViewWrapper({required Widget child}) => child;

  Widget buildMobilePortraitView(BuildContext context);

  Widget? buildMobileLandscapeView(BuildContext context) => null;

  Widget? buildTabletView(BuildContext context) => null;
}
