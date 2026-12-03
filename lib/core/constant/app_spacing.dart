/// Centralised layout tokens. Never hardcode padding, gaps or radii in widgets.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radius tokens.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Icon size tokens.
class AppIconSize {
  AppIconSize._();

  static const double sm = 18;
  static const double md = 24;
}

/// Responsive layout thresholds and content width limits.
class AppBreakpoints {
  AppBreakpoints._();

  static const double compact = 600;
  static const double contentMaxWidth = 1000;
}
