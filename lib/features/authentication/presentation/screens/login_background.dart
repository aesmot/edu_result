
import '../widgets/islamic_pattern_painter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_spacing.dart';
import '../../../../core/constant/app_text_styles.dart';

/// Layout limits that only apply to the authentication screens.
///
/// Kept private to this file so the shared tokens in `app_spacing.dart`
/// are not polluted with screen-specific values.
class _AuthLayout {
  _AuthLayout._();

  /// Maximum width of the form card on tablets, web and desktop.
  static const double cardMaxWidth = 440;

  /// Header height as a fraction of the screen height.
  static const double headerHeightRatio = 0.35;

  /// Lower bound that keeps the title readable in landscape.
  static const double headerMinHeight = 200;

  /// Upper bound that stops the header from dominating tall screens.
  static const double headerMaxHeight = 320;

  /// How far the form card overlaps the curved header.
  static const double cardOverlap = AppSpacing.xxl;


  /// Title font size as a fraction of the available header width.
  static const double titleWidthRatio = 0.045;

  /// Smallest title size, used on narrow phones.
  static const double titleMinFontSize = 20;

  /// Largest title size, so the title never dominates wide screens.
  static const double titleMaxFontSize = 36;

  /// Extra line height that keeps Bengali conjunct characters from clipping.
  static const double titleLineHeight = 1.35;

  /// Maximum title width, so long names wrap evenly on desktop and web.
  static const double titleMaxWidth = 720;
}

/// Shared responsive scaffold for the login and sign-up screens.
///
/// A curved gradient header sits behind a floating form card. The whole
/// page scrolls, so tall forms (such as sign-up) stay reachable on small
/// screens, in landscape and while the keyboard is open. On wide screens
/// the card stays centered and is capped at [_AuthLayout.cardMaxWidth].
class LoginBackground extends StatelessWidget {
  const LoginBackground({
    super.key,
    required this.title,
    required this.child,
  });

  /// Title displayed inside the gradient header.
  final String title;

  /// Form widget rendered inside the floating card area.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The full screen height is used instead of the body constraints so the
    // header keeps its size when the keyboard opens and shrinks the body.
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight = (screenHeight * _AuthLayout.headerHeightRatio)
        .clamp(_AuthLayout.headerMinHeight, _AuthLayout.headerMaxHeight)
        .toDouble();

    return Scaffold(
      backgroundColor: AppColors.cardBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth >= AppBreakpoints.compact
              ? AppSpacing.lg
              : AppSpacing.md;

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              // Keeps the page at least as tall as the viewport so short
              // forms do not leave an empty strip at the bottom.
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Stack(
                children: [
                  // --- Curved gradient header ---
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: headerHeight,
                    child: _CurvedHeader(title: title),
                  ),

                  // --- Form card ---
                  // This is the only non-positioned child, so it defines the
                  // Stack height. A Positioned card would not extend the
                  // scrollable area and tall forms would be clipped.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      headerHeight - _AuthLayout.cardOverlap,
                      horizontalPadding,
                      AppSpacing.lg,
                    ),
                    child: SafeArea(
                      // The header already handles the top inset.
                      top: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _AuthLayout.cardMaxWidth,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Gradient header with a curved bottom edge and a centered title.
/// Gradient header with a curved bottom edge and a centered title.
///
/// The title font size scales with the available width, within the limits
/// defined in [_AuthLayout], so long institution names stay readable on
/// phones and grow on tablets, web and desktop.
/// Gradient header with a curved bottom edge, a watermark pattern and a
/// centered title.
///
/// The title font size scales with the available width, within the limits
/// defined in [_AuthLayout], so long institution names stay readable on
/// phones and grow on tablets, web and desktop.
class _CurvedHeader extends StatelessWidget {
  const _CurvedHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const BackgroundClipper(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          // Diagonal gradient, darkest at the bottom-left corner.
          gradient: LinearGradient(
            colors: [
              AppColors.heroGradientStart,
              AppColors.heroGradientEnd,
            ],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
        child: Stack(
          children: [
            // --- Watermark pattern ---
            // RepaintBoundary caches the pattern so it is not repainted
            // when only the title or the keyboard state changes.
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: IslamicPatternPainter(
                    color: AppColors.heroPattern,
                  ),
                ),
              ),
            ),

            // --- Title ---
            // SafeArea keeps the title clear of the status bar and cutouts.
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fontSize =
                  (constraints.maxWidth * _AuthLayout.titleWidthRatio)
                      .clamp(
                    _AuthLayout.titleMinFontSize,
                    _AuthLayout.titleMaxFontSize,
                  )
                      .toDouble();

                  return Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xl,
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _AuthLayout.titleMaxWidth,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: AppTypography.h1.copyWith(
                              fontSize: fontSize,
                              height: _AuthLayout.titleLineHeight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clips the bottom edge of the header into a smooth curve.
///
/// [curveDepth] defaults to [AppSpacing.xxl], so existing callers that use
/// `BackgroundClipper()` without arguments keep compiling.
class BackgroundClipper extends CustomClipper<Path> {
  const BackgroundClipper({this.curveDepth = AppSpacing.xxl});

  /// Vertical depth of the curve in logical pixels.
  final double curveDepth;

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - curveDepth)
    // The control point sits at the bottom center for a symmetric curve.
      ..quadraticBezierTo(
        size.width / 2,
        size.height,
        size.width,
        size.height - curveDepth,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant BackgroundClipper oldClipper) {
    return oldClipper.curveDepth != curveDepth;
  }
}
