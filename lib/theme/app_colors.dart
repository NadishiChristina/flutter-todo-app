import 'package:flutter/material.dart';

/// Every color the app uses lives here.
/// To re-brand the app, you only change this file.
class AppColors {
  // Private constructor: this class is just a "container" for constants,
  // so nobody should ever create an AppColors() object.
  AppColors._();

  // Brand
  static const Color seed = Color(0xFF3D0F86); // generates the whole theme
  static const Color gradientStart = Color(0xFF3D0F86);
  static const Color gradientEnd = Color(0xFF7B42D1);

  // On top of the purple progress card
  static const Color onGradient = Colors.white;
  static const Color onGradientMuted = Colors.white70;
  static const Color progressRing = Colors.greenAccent;
  static const Color progressTrack = Colors.white24;

  // Actions
  static const Color deleteBackground = Colors.red;
  static const Color onDelete = Colors.white;

  // Completed task bg
  static const Color taskDoneTint = Color(0x8022C55E);

  // Task priorities
  static const Color priorityLow = Colors.teal;
  static const Color priorityMedium = Colors.orange;
  static const Color priorityHigh = Colors.redAccent;

  // Search box
  static const Color searchBorder = Colors.grey;
  static const Color searchBorderFocused = Color(0xFF7B42D1);

  // Greeting icon color
  static const Color wave = Colors.amber;
}