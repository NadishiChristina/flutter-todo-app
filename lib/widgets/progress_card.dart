import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/app_styles.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.doneCount,
    required this.totalCount,
  });

  final int doneCount;
  final int totalCount;

  double get _progress => totalCount == 0 ? 0 : doneCount / totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppDecorations.progressCard,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(DateTime.now()),
                  style: AppTextStyles.cardDate,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  "Let's get productive!",
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  '$doneCount of $totalCount tasks completed',
                  style: AppTextStyles.cardSubtitle,
                ),
              ],
            ),
          ),

          // Animates smoothly from the old value to the new one.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, value, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    color: AppColors.progressRing,
                    backgroundColor: AppColors.progressTrack,
                  ),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: AppTextStyles.progressPercent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
