import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';

/// Swipeable 7-day calendar strip with a tear-off badge for the selected day.
class WeekCalendarStrip extends StatefulWidget {
  const WeekCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.datesWithTasks,
    required this.onDateSelected,
  });

  final DateTime? selectedDate;
  final Set<DateTime> datesWithTasks;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<WeekCalendarStrip> createState() => _WeekCalendarStripState();
}

class _WeekCalendarStripState extends State<WeekCalendarStrip> {
  // Large midpoint so the user can swipe both backwards and forwards.
  static const int _initialPage = 5000;

  late final PageController _pageController;
  late final DateTime _baseMonday;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _baseMonday = _startOfWeek(today);

    final initial = widget.selectedDate ?? today;
    final weekOffset =
        _startOfWeek(initial).difference(_baseMonday).inDays ~/ 7;
    _pageController = PageController(initialPage: _initialPage + weekOffset);
  }

  void _goToToday() {
    final today = DateUtils.dateOnly(DateTime.now());

    // Navigate back to the current week.
    _pageController.animateToPage(
      _initialPage,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );

    // Select today's date.
    widget.onDateSelected(today);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Monday of the week containing [date].
  DateTime _startOfWeek(DateTime date) {
    final d = DateUtils.dateOnly(date);
    return DateTime(d.year, d.month, d.day - (d.weekday - 1));
  }

  List<DateTime> _weekForPage(int page) {
    final weekOffset = page - _initialPage;
    return List.generate(7, (dayIndex) {
      return DateTime(
        _baseMonday.year,
        _baseMonday.month,
        _baseMonday.day + (weekOffset * 7) + dayIndex,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final stripColor = isDark
        ? theme.colorScheme.surfaceContainerLow
        : AppColors.calendarSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month and year
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(
                  _weekForPage(
                    _pageController.hasClients
                        ? (_pageController.page?.round() ??
                              _pageController.initialPage)
                        : _pageController.initialPage,
                  )[0],
                ),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _goToToday,
                icon: const Icon(Icons.today_rounded, size: 17),
                label: const Text('Today'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ],
          ),
        ),

        // Your existing calendar strip
        Container(
          height: 102,
          decoration: BoxDecoration(
            color: stripColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (_) {
              setState(() {});
            },
            itemBuilder: (context, page) {
              final days = _weekForPage(page);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    for (final day in days)
                      Expanded(
                        child: _DayCell(
                          date: day,
                          isSelected: DateUtils.isSameDay(
                            day,
                            widget.selectedDate,
                          ),
                          hasTasks: widget.datesWithTasks.contains(day),
                          onTap: () => widget.onDateSelected(day),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.hasTasks,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weekday = DateFormat('EEE').format(date).toUpperCase();
    final dayNumber = '${date.day}';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: isSelected
            ? _SelectedDayCard(
                weekday: weekday,
                dayNumber: dayNumber,
                hasTasks: hasTasks,
              )
            : _UnselectedDay(
                weekday: weekday,
                dayNumber: dayNumber,
                hasTasks: hasTasks,
              ),
      ),
    );
  }
}

class _UnselectedDay extends StatelessWidget {
  const _UnselectedDay({
    required this.weekday,
    required this.dayNumber,
    required this.hasTasks,
  });

  final String weekday;
  final String dayNumber;
  final bool hasTasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final weekdayColor = isDark
        ? theme.colorScheme.onSurfaceVariant
        : AppColors.calendarWeekdayMuted;
    final dayColor = isDark
        ? theme.colorScheme.onSurface
        : AppColors.calendarDayText;
    final dotColor = isDark ? theme.colorScheme.outline : AppColors.calendarDot;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 6), // matches tab space on selected card
        Text(
          weekday,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: weekdayColor,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          dayNumber,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            color: dayColor,
          ),
        ),
        const SizedBox(height: 6),
        _TaskDot(visible: hasTasks, color: dotColor),
      ],
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard({
    required this.weekday,
    required this.dayNumber,
    required this.hasTasks,
  });

  final String weekday;
  final String dayNumber;
  final bool hasTasks;

  static const double _tabSpace = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark
        ? theme.colorScheme.surfaceContainerHigh
        : AppColors.calendarCard;
    final dayColor = isDark
        ? theme.colorScheme.onSurface
        : AppColors.calendarDayText;

    return SizedBox(
      width: 50,
      height: 80,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Card body + soft drop shadow (starts below the binder tabs)
          Positioned(
            top: _tabSpace,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.calendarCardShadow,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          // Binder tabs + dark scalloped header
          Positioned.fill(
            child: CustomPaint(
              painter: _CalendarHeaderPainter(
                color: AppColors.calendarHeader,
                topOffset: _tabSpace,
                headerHeight: 24,
                cornerRadius: 14,
              ),
            ),
          ),
          // Labels + dot
          Positioned.fill(
            top: _tabSpace,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Text(
                  weekday,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.calendarHeaderText,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                Text(
                  dayNumber,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: dayColor,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 5),
                _TaskDot(
                  visible: hasTasks,
                  color: AppColors.calendarDotSelected,
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskDot extends StatelessWidget {
  const _TaskDot({required this.visible, required this.color});

  final bool visible;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: visible ? color : Colors.transparent,
      ),
    );
  }
}

class _CalendarHeaderPainter extends CustomPainter {
  const _CalendarHeaderPainter({
    required this.color,
    required this.topOffset,
    required this.headerHeight,
    required this.cornerRadius,
  });

  final Color color;
  final double topOffset;
  final double headerHeight;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    // 1. Two small binder tabs sticking out the top
    const tabWidth = 4.5;
    const tabHeight = 10.0;
    for (final xFraction in [0.30, 0.70]) {
      final tabRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * xFraction - tabWidth / 2,
          0,
          tabWidth,
          tabHeight,
        ),
        const Radius.circular(tabWidth / 2),
      );
      canvas.drawRRect(tabRect, paint);
    }

    // 2. Dark header with rounded top corners and scalloped bottom edge
    final w = size.width;
    final top = topOffset;
    final bottom = topOffset + headerHeight;
    final r = cornerRadius;
    const waveCount = 5;
    const waveDepth = 3.5;
    final segW = w / waveCount;

    final path = Path()
      ..moveTo(0, top + r)
      ..quadraticBezierTo(0, top, r, top)
      ..lineTo(w - r, top)
      ..quadraticBezierTo(w, top, w, top + r)
      ..lineTo(w, bottom);

    for (var i = waveCount - 1; i >= 0; i--) {
      final xStart = (i + 1) * segW;
      final xEnd = i * segW;
      final xMid = (xStart + xEnd) / 2;
      path.quadraticBezierTo(xMid, bottom + waveDepth, xEnd, bottom);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CalendarHeaderPainter oldDelegate) =>
      color != oldDelegate.color ||
      topOffset != oldDelegate.topOffset ||
      headerHeight != oldDelegate.headerHeight ||
      cornerRadius != oldDelegate.cornerRadius;
}
