/// Picks a greeting for an hour of the day (0 to 23).
/// A plain function with no widgets, so it is easy to test.
String greetingForHour(int hour) {
  return switch (hour) {
    >= 5 && < 12 => 'Good morning',
    >= 12 && < 17 => 'Good afternoon',
    >= 17 && < 21 => 'Good evening',
    _ => 'Good night', // 9pm to 4:59am
  };
}
