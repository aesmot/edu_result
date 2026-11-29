import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand (একটাই primary পরিবার: Indigo) ──


  static const Color gradientStart = Color(0xFF08574E);
  static const Color gradientEnd = Color(0xFF10B981);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /////////////////

  // ── Brand (green family sampled from the approved header design) ──
  static const Color primary = Color(0xFF096C5D);
  static const Color primaryDark = Color(0xFF08574E);
  static const Color primaryLight = Color(0xFFE6F6F2);
  static const Color primarySoft = Color(0xFFB7E3D8);

  // ── Gradient (shared by buttons, table headings and icons) ──
  //static const Color gradientStart = Color(0xFF08574E);
  //static const Color gradientEnd = Color(0xFF0B9178);

  // ── Hero header (authentication screens) ──
  static const Color heroGradientStart = Color(0xFF08574E);
  static const Color heroGradientEnd = Color(0xFF12B08F);

  /// White at 8% opacity, used for the watermark pattern on the hero header.
  static const Color heroPattern = Color(0x14FFFFFF);

  //////

  // আগের নামগুলো এখন একই gradient-কে নির্দেশ করে (কোনো ফাইল না ভেঙে)
  static const Color primaryGradientStart = gradientStart;
  static const Color primaryGradientEnd = gradientEnd;
  static const Color authBtnStart = gradientStart;
  static const Color authBtnEnd = gradientEnd;
  static const Color tblHeadingStart = gradientStart;
  static const Color tblHeadingEnd = gradientEnd;
  static const Color iconGradientStart = gradientStart;
  static const Color iconGradientEnd = gradientEnd;

  // ── Auth ──
  static const Color authText = primary;

  // ── Accent (শুধু মূল action-এর জন্য) ──
  static const Color accent = Color(0xFF10B981);
  static const Color accentLight = Color(0xFFD1FAE5);

  // ── Backgrounds ──
  static const Color scaffoldBackground = Color(0xFFF8FAFC); // গোলাপি আভা নেই
  static const Color cardBackground = Colors.white;
  static const Color inputBackground = Color(0xFFF8FAFC);
  static const Color toggleBackground = Color(0xFFF1F5F9);

  // ── Text ──
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // ── Borders & Dividers ──
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // ── Navigation ──
  static const Color navBackground = Colors.white;
  static const Color navSelected = primary;
  static const Color navUnselected = Color(0xFF94A3B8);

  // ── Active / Selected state ──
  static const Color activeBorder = primary;       // আগে আলাদা নীল ছিল, এখন primary
  static const Color activeText = primaryDark;
  static const Color activeBackground = primaryLight;
  //static const Color cardShadow = Color(0x1A4F46E5);

  static const Color cardShadow = Color(0x1A096C5D);

  // ── Status card ──
  static const Color statusCard = primaryLight;
  static const Color StatusCard = statusCard; // পুরোনো নাম, পরে সরিয়ে দেবেন
  static const Color cardBorder = primarySoft;

  // ── Feedback ──
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}