
import 'package:material_ui/material_ui.dart';

/// Centralized color definitions for consistent application branding and UI styling.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Primary Brand Gradient
  // ---------------------------------------------------------------------------

  /// Starting color of the primary horizontal gradient.
  static const Color gradientStart = Color(0xFF08574E);

  /// Ending color of the primary horizontal gradient.
  static const Color gradientEnd = Color(0xFF10B981);

  /// Shared gradient used across primary UI elements.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ---------------------------------------------------------------------------
  // Brand Colors
  // ---------------------------------------------------------------------------

  /// Main brand color used for primary actions and selected UI elements.
  static const Color primary = Color(0xFF096C5D);

  /// Dark variation of the primary brand color.
  static const Color primaryDark = Color(0xFF08574E);

  /// Light background variation of the primary brand color.
  static const Color primaryLight = Color(0xFFE6F6F2);

  /// Soft brand color used for subtle borders and decorative elements.
  static const Color primarySoft = Color(0xFFB7E3D8);

  // ---------------------------------------------------------------------------
  // Authentication Header Gradient
  // ---------------------------------------------------------------------------

  /// Starting color of the authentication screen header gradient.
  static const Color heroGradientStart = Color(0xFF08574E);

  /// Ending color of the authentication screen header gradient.
  static const Color heroGradientEnd = Color(0xFF12B08F);

  /// Semi-transparent white overlay used for decorative header patterns.
  static const Color heroPattern = Color(0x14FFFFFF);

  // ---------------------------------------------------------------------------
  // Backward-Compatible Gradient Aliases
  // ---------------------------------------------------------------------------

  /// Legacy alias for the primary gradient starting color.
  static const Color primaryGradientStart = gradientStart;

  /// Legacy alias for the primary gradient ending color.
  static const Color primaryGradientEnd = gradientEnd;

  /// Gradient starting color used by authentication buttons.
  static const Color authBtnStart = gradientStart;

  /// Gradient ending color used by authentication buttons.
  static const Color authBtnEnd = gradientEnd;

  /// Gradient starting color used by table headings.
  static const Color tblHeadingStart = gradientStart;

  /// Gradient ending color used by table headings.
  static const Color tblHeadingEnd = gradientEnd;

  /// Gradient starting color used by gradient icons.
  static const Color iconGradientStart = gradientStart;

  /// Gradient ending color used by gradient icons.
  static const Color iconGradientEnd = gradientEnd;

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------

  /// Text color used in authentication-related interfaces.
  static const Color authText = primary;

  // ---------------------------------------------------------------------------
  // Accent Colors
  // ---------------------------------------------------------------------------

  /// Accent color reserved for important actions and highlights.
  static const Color accent = Color(0xFF10B981);

  /// Light accent background used for subtle highlights.
  static const Color accentLight = Color(0xFFD1FAE5);

  // ---------------------------------------------------------------------------
  // Background Colors
  // ---------------------------------------------------------------------------

  /// Default background color for application screens.
  static const Color scaffoldBackground = Color(0xFFF8FAFC);

  /// Background color for cards and elevated content surfaces.
  static const Color cardBackground = Colors.white;

  /// Background color for text input fields.
  static const Color inputBackground = Color(0xFFF8FAFC);

  /// Background color for toggle and selection controls.
  static const Color toggleBackground = Color(0xFFF1F5F9);

  // ---------------------------------------------------------------------------
  // Text Colors
  // ---------------------------------------------------------------------------

  /// Primary text color for headings and important content.
  static const Color textPrimary = Color(0xFF0F172A);

  /// Secondary text color for supporting information.
  static const Color textSecondary = Color(0xFF64748B);

  /// Muted text color for hints, captions, and less prominent content.
  static const Color textMuted = Color(0xFF94A3B8);

  // ---------------------------------------------------------------------------
  // Borders and Dividers
  // ---------------------------------------------------------------------------

  /// Standard border color for cards, fields, and containers.
  static const Color border = Color(0xFFE2E8F0);

  /// Divider color used to separate related UI sections.
  static const Color divider = Color(0xFFF1F5F9);

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------

  /// Background color of navigation components.
  static const Color navBackground = Colors.white;

  /// Color of the currently selected navigation item.
  static const Color navSelected = primary;

  /// Color of inactive navigation items.
  static const Color navUnselected = Color(0xFF94A3B8);

  // ---------------------------------------------------------------------------
  // Active and Selected States
  // ---------------------------------------------------------------------------

  /// Border color indicating an active or selected element.
  static const Color activeBorder = primary;

  /// Text color for active or selected elements.
  static const Color activeText = primaryDark;

  /// Background color for active or selected elements.
  static const Color activeBackground = primaryLight;

  /// Subtle shadow color used for card elevation.
  static const Color cardShadow = Color(0x1A096C5D);

  // ---------------------------------------------------------------------------
  // Status Cards
  // ---------------------------------------------------------------------------

  /// Background color used by status summary cards.
  static const Color statusCard = primaryLight;

  /// Border color used by status cards.
  static const Color cardBorder = primarySoft;

  // ---------------------------------------------------------------------------
  // Feedback and Status Colors
  // ---------------------------------------------------------------------------

  /// Color indicating successful operations and positive states.
  static const Color success = Color(0xFF10B981);

  /// Color indicating warnings and attention-required states.
  static const Color warning = Color(0xFFF59E0B);

  /// Color indicating errors and failed operations.
  static const Color error = Color(0xFFEF4444);
}
