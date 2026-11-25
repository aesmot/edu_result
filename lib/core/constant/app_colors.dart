import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand (একটাই primary পরিবার: Indigo) ──
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF4338CA);
  static const Color primaryLight = Color(0xFFEEF2FF); // হালকা tint (selected bg, chip, dropdown fill)
  static const Color primarySoft = Color(0xFFC7D2FE);  // হালকা border

  // ── Gradient (একবারই সংজ্ঞা, সবখানে এটাই) ──
  static const Color gradientStart = Color(0xFF4F46E5);
  static const Color gradientEnd = Color(0xFF6366F1);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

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
  static const Color cardShadow = Color(0x1A4F46E5);

  // ── Status card ──
  static const Color statusCard = primaryLight;
  static const Color StatusCard = statusCard; // পুরোনো নাম, পরে সরিয়ে দেবেন
  static const Color cardBorder = primarySoft;

  // ── Feedback ──
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}