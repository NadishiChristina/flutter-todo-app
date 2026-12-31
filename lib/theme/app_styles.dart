import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;

  // Extra room at the end of the list so the + button never hides a task
  static const double listBottom = 90;

  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: l);
  static const EdgeInsets tileMargin = EdgeInsets.only(bottom: 10);
}

/// Corner roundness
class AppRadius {
  AppRadius._();

  static const double card = 10;
  static const double tile = 12;
  static const double pill = 30;
}

/// Text styles that stay the same in light and dark mode.
/// (Styles that depend on the theme still use Theme.of(context).)
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle cardDate = TextStyle(color: AppColors.onGradientMuted);

  static const TextStyle cardTitle = TextStyle(
    color: AppColors.onGradient,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle cardSubtitle = TextStyle(color: AppColors.onGradient);

  static const TextStyle progressPercent = TextStyle(
    color: AppColors.onGradient,
    fontWeight: FontWeight.bold,
  );

  // A function, because the color changes with the priority.
  static TextStyle priorityChip(Color color) =>
      TextStyle(color: color, fontSize: 12);

  // Splash screen
  static const TextStyle splashTitle = TextStyle(
    color: Color(0xFF7B42D1),
    fontSize: 30,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.8,
  );

  static const TextStyle splashSubtitle = TextStyle(
    color: AppColors.onGradientMuted,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
  );
}

/// Reusable boxes: gradients, borders, input fields.
/// These are "static final" (not const) because BorderRadius.circular()
/// is calculated, not a compile-time constant.
class AppDecorations {
  AppDecorations._();

  static final BoxDecoration progressCard = BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadius.card),
    gradient: const LinearGradient(
      colors: [AppColors.gradientStart, AppColors.gradientEnd],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static final BoxDecoration swipeDelete = BoxDecoration(
    color: AppColors.deleteBackground,
    borderRadius: BorderRadius.circular(AppRadius.tile),
  );

  static InputDecoration searchField(String hint) {
  // One helper so all three borders share the same shape.
  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hint,
    prefixIcon: const Icon(Icons.search),
    filled: true,
    border: border(AppColors.searchBorder),
    enabledBorder: border(AppColors.searchBorder),
    focusedBorder: border(AppColors.searchBorderFocused, width: 2),
  );
}

  // Splash screen
  static const BoxDecoration splashBackground = BoxDecoration(
    gradient: LinearGradient(
      colors: [Colors.white, Color.fromARGB(255, 229, 197, 250)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  static final BoxDecoration splashBadge = BoxDecoration(
    color: const Color.fromARGB(255, 43, 0, 99),
    borderRadius: BorderRadius.circular(44),
    boxShadow: const [
      BoxShadow(
        color: Color.fromARGB(255, 30, 5, 72),
        blurRadius: 32,
        offset: Offset(0, 14),
      ),
    ],
  );
}