import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum Priority {
  low('Low', AppColors.priorityLow),
  medium('Medium', AppColors.priorityMedium),
  high('High', AppColors.priorityHigh);

  final String label;
  final Color color;

  const Priority(this.label, this.color);
}
