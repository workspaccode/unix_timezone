/// Internal and public utility helpers for Unix timestamp calculations.
final class UnixTimestampUtils {
  const UnixTimestampUtils._();

  static const List<String> _weekdaysShort = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _weekdaysFull = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _monthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsFull = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Returns `true` when [year] is a Gregorian leap year.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.isLeapYearValue(2024); // true
  /// ```
  static bool isLeapYearValue(int year) {
    return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
  }

  /// Returns the number of days in [month] for [year].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.daysInMonth(2024, 2); // 29
  /// ```
  static int daysInMonth(int year, int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// Clamps [day] so it exists in [month] for [year].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.clampDay(2023, 2, 31); // 28
  /// ```
  static int clampDay(int year, int month, int day) {
    final maxDay = daysInMonth(year, month);
    if (day < 1) {
      return 1;
    }
    if (day > maxDay) {
      return maxDay;
    }
    return day;
  }

  /// Returns a short English weekday name for a `DateTime.weekday` value.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.weekdayShort(DateTime.monday); // 'Mon'
  /// ```
  static String weekdayShort(int weekday) {
    RangeError.checkValueInInterval(weekday, DateTime.monday, DateTime.sunday, 'weekday');
    return _weekdaysShort[weekday - 1];
  }

  /// Returns a full English weekday name for a `DateTime.weekday` value.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.weekdayFull(DateTime.monday); // 'Monday'
  /// ```
  static String weekdayFull(int weekday) {
    RangeError.checkValueInInterval(weekday, DateTime.monday, DateTime.sunday, 'weekday');
    return _weekdaysFull[weekday - 1];
  }

  /// Returns a short English month name for a one-based [month].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.monthShort(1); // 'Jan'
  /// ```
  static String monthShort(int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    return _monthsShort[month - 1];
  }

  /// Returns a full English month name for a one-based [month].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.monthFull(1); // 'January'
  /// ```
  static String monthFull(int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    return _monthsFull[month - 1];
  }

  /// Parses a short English month name into a one-based month number.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.monthFromShort('Jan'); // 1
  /// ```
  static int monthFromShort(String value) {
    final normalized = value.trim().toLowerCase();
    for (var i = 0; i < _monthsShort.length; i += 1) {
      if (_monthsShort[i].toLowerCase() == normalized ||
          _monthsFull[i].toLowerCase() == normalized) {
        return i + 1;
      }
    }
    throw FormatException('Invalid month name', value);
  }

  /// Pads [value] to two digits.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.twoDigits(7); // '07'
  /// ```
  static String twoDigits(int value) {
    return value.abs().toString().padLeft(2, '0');
  }

  /// Pads [value] to three digits.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.threeDigits(7); // '007'
  /// ```
  static String threeDigits(int value) {
    return value.abs().toString().padLeft(3, '0');
  }

  /// Formats a UTC offset as `+HH:mm` or `-HH:mm`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.formatOffset(const Duration(hours: 3)); // '+03:00'
  /// ```
  static String formatOffset(Duration offset) {
    final sign = offset.isNegative ? '-' : '+';
    final totalMinutes = offset.inMinutes.abs();
    final hours = totalMinutes ~/ Duration.minutesPerHour;
    final minutes = totalMinutes % Duration.minutesPerHour;
    return '$sign${twoDigits(hours)}:${twoDigits(minutes)}';
  }

  /// Parses an offset such as `+03:00`, `-0500`, `GMT`, `UTC`, or `Z`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampUtils.parseOffset('+03:00'); // Duration(hours: 3)
  /// ```
  static Duration parseOffset(String value) {
    final upper = value.trim().toUpperCase();
    if (upper == 'GMT' || upper == 'UTC' || upper == 'UT' || upper == 'Z') {
      return Duration.zero;
    }

    final match = RegExp(r'^([+-])(\d{2}):?(\d{2})$').firstMatch(upper);
    if (match == null) {
      throw FormatException('Invalid UTC offset', value);
    }

    final sign = match.group(1) == '-' ? -1 : 1;
    final hours = int.parse(match.group(2)!);
    final minutes = int.parse(match.group(3)!);
    return Duration(minutes: sign * (hours * Duration.minutesPerHour + minutes));
  }
}
