import 'dart:math' as math;

import 'unix_timestamp_base.dart';

const int _secondsPerHourForRange = 3600;
const int _secondsPerDayForRange = 86400;

/// A closed Unix timestamp range from [start] through [end], inclusive.
final class UnixTimestampRange {
  /// The inclusive range start in Unix seconds.
  final int start;

  /// The inclusive range end in Unix seconds.
  final int end;

  /// Creates an inclusive timestamp range.
  ///
  /// Example:
  /// ```dart
  /// const range = UnixTimestampRange(1704067200, 1704153599);
  /// ```
  const UnixTimestampRange(this.start, this.end) : assert(start <= end, 'start must be <= end');

  /// Creates a range covering the current UTC day.
  ///
  /// Example:
  /// ```dart
  /// final today = UnixTimestampRange.today();
  /// ```
  factory UnixTimestampRange.today() {
    final current = UnixTimestamp.now();
    return UnixTimestampRange(UnixTimestamp.startOfDay(current), UnixTimestamp.endOfDay(current));
  }

  /// Creates a range covering the current UTC week.
  ///
  /// Example:
  /// ```dart
  /// final week = UnixTimestampRange.thisWeek();
  /// ```
  factory UnixTimestampRange.thisWeek() {
    final current = UnixTimestamp.now();
    return UnixTimestampRange(UnixTimestamp.startOfWeek(current), UnixTimestamp.endOfWeek(current));
  }

  /// Creates a range covering the current UTC month.
  ///
  /// Example:
  /// ```dart
  /// final month = UnixTimestampRange.thisMonth();
  /// ```
  factory UnixTimestampRange.thisMonth() {
    final current = UnixTimestamp.now();
    return UnixTimestampRange(
        UnixTimestamp.startOfMonth(current), UnixTimestamp.endOfMonth(current));
  }

  /// Creates a range covering the current UTC year.
  ///
  /// Example:
  /// ```dart
  /// final year = UnixTimestampRange.thisYear();
  /// ```
  factory UnixTimestampRange.thisYear() {
    final current = UnixTimestamp.now();
    return UnixTimestampRange(UnixTimestamp.startOfYear(current), UnixTimestamp.endOfYear(current));
  }

  /// Creates a range covering the current UTC quarter.
  ///
  /// Example:
  /// ```dart
  /// final quarter = UnixTimestampRange.thisQuarter();
  /// ```
  factory UnixTimestampRange.thisQuarter() {
    final current = UnixTimestamp.now();
    return UnixTimestampRange(
      UnixTimestamp.startOfQuarter(current),
      UnixTimestamp.endOfQuarter(current),
    );
  }

  /// Creates a range for the last [n] UTC calendar days, including today.
  ///
  /// Example:
  /// ```dart
  /// final range = UnixTimestampRange.lastNDays(7);
  /// ```
  factory UnixTimestampRange.lastNDays(int n) {
    _checkPositive(n, 'n');
    final current = UnixTimestamp.now();
    final start = UnixTimestamp.startOfDay(current) - (n - 1) * _secondsPerDayForRange;
    return UnixTimestampRange(start, UnixTimestamp.endOfDay(current));
  }

  /// Creates a range for the next [n] UTC calendar days, including today.
  ///
  /// Example:
  /// ```dart
  /// final range = UnixTimestampRange.nextNDays(3);
  /// ```
  factory UnixTimestampRange.nextNDays(int n) {
    _checkPositive(n, 'n');
    final current = UnixTimestamp.now();
    final start = UnixTimestamp.startOfDay(current);
    final end = UnixTimestamp.endOfDay(current) + (n - 1) * _secondsPerDayForRange;
    return UnixTimestampRange(start, end);
  }

  /// Creates a rolling range covering the last [n] hours.
  ///
  /// Example:
  /// ```dart
  /// final range = UnixTimestampRange.lastNHours(24);
  /// ```
  factory UnixTimestampRange.lastNHours(int n) {
    _checkPositive(n, 'n');
    final current = UnixTimestamp.now();
    return UnixTimestampRange(current - n * _secondsPerHourForRange, current);
  }

  /// Creates a range from two `DateTime` values.
  ///
  /// Example:
  /// ```dart
  /// final range = UnixTimestampRange.between(DateTime.utc(2024), DateTime.utc(2024, 2));
  /// ```
  factory UnixTimestampRange.between(DateTime start, DateTime end) {
    return UnixTimestampRange(
      UnixTimestamp.fromDateTime(start),
      UnixTimestamp.fromDateTime(end),
    );
  }

  /// Returns `true` when [ts] is inside this range, inclusive.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(1, 3).contains(2); // true
  /// ```
  bool contains(int ts) {
    return ts >= start && ts <= end;
  }

  /// Returns `true` when the current Unix second is inside this range.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange.today().containsNow;
  /// ```
  bool get containsNow {
    return contains(UnixTimestamp.now());
  }

  /// Returns the range duration as `end - start`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 60).duration; // Duration(minutes: 1)
  /// ```
  Duration get duration {
    return Duration(seconds: totalSeconds);
  }

  /// Returns the total seconds between [start] and [end].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 60).totalSeconds; // 60
  /// ```
  int get totalSeconds {
    return end - start;
  }

  /// Returns the total whole minutes between [start] and [end].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 120).totalMinutes; // 2
  /// ```
  int get totalMinutes {
    return totalSeconds ~/ 60;
  }

  /// Returns the total whole hours between [start] and [end].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 7200).totalHours; // 2
  /// ```
  int get totalHours {
    return totalSeconds ~/ _secondsPerHourForRange;
  }

  /// Returns the total whole days between [start] and [end].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 172800).totalDays; // 2
  /// ```
  int get totalDays {
    return totalSeconds ~/ _secondsPerDayForRange;
  }

  /// Returns the overlapping range shared with [other], or `null`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(1, 5).overlap(const UnixTimestampRange(3, 8));
  /// ```
  UnixTimestampRange? overlap(UnixTimestampRange other) {
    final overlapStart = math.max(start, other.start);
    final overlapEnd = math.min(end, other.end);
    if (overlapStart > overlapEnd) {
      return null;
    }
    return UnixTimestampRange(overlapStart, overlapEnd);
  }

  /// Returns a range spanning both this range and [other].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(1, 5).merge(const UnixTimestampRange(8, 9));
  /// ```
  UnixTimestampRange merge(UnixTimestampRange other) {
    return UnixTimestampRange(math.min(start, other.start), math.max(end, other.end));
  }

  /// Splits the range into chunks of [n] days.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 200000).splitByDays(1);
  /// ```
  List<UnixTimestampRange> splitByDays(int n) {
    _checkPositive(n, 'n');
    return _splitByStep(n * _secondsPerDayForRange);
  }

  /// Splits the range into chunks of [n] hours.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 7200).splitByHours(1);
  /// ```
  List<UnixTimestampRange> splitByHours(int n) {
    _checkPositive(n, 'n');
    return _splitByStep(n * _secondsPerHourForRange);
  }

  /// Splits the range into [n] nearly equal chunks.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 9).splitInto(3);
  /// ```
  List<UnixTimestampRange> splitInto(int n) {
    _checkPositive(n, 'n');
    final inclusiveLength = end - start + 1;
    final chunkCount = math.min(n, inclusiveLength);
    final baseSize = inclusiveLength ~/ chunkCount;
    final remainder = inclusiveLength % chunkCount;
    final ranges = <UnixTimestampRange>[];
    var cursor = start;

    for (var i = 0; i < chunkCount; i += 1) {
      final size = baseSize + (i < remainder ? 1 : 0);
      final chunkEnd = cursor + size - 1;
      ranges.add(UnixTimestampRange(cursor, chunkEnd));
      cursor = chunkEnd + 1;
    }

    return ranges;
  }

  /// Returns every timestamp in the range separated by [stepSeconds].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(0, 10).toList(5); // [0, 5, 10]
  /// ```
  List<int> toList(int stepSeconds) {
    _checkPositive(stepSeconds, 'stepSeconds');
    final values = <int>[];
    for (var value = start; value <= end; value += stepSeconds) {
      values.add(value);
    }
    return values;
  }

  /// Converts the range to a JSON-friendly map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampRange(1, 2).toMap(); // {'start': 1, 'end': 2}
  /// ```
  Map<String, int> toMap() {
    return <String, int>{'start': start, 'end': end};
  }

  @override
  String toString() {
    return 'UnixTimestampRange(start: $start, end: $end)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UnixTimestampRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode {
    return Object.hash(start, end);
  }

  List<UnixTimestampRange> _splitByStep(int stepSeconds) {
    final ranges = <UnixTimestampRange>[];
    var cursor = start;

    while (cursor <= end) {
      final chunkEnd = math.min(end, cursor + stepSeconds - 1);
      ranges.add(UnixTimestampRange(cursor, chunkEnd));
      cursor = chunkEnd + 1;
    }

    return ranges;
  }
}

void _checkPositive(int value, String name) {
  if (value <= 0) {
    throw RangeError.value(value, name, 'must be greater than zero');
  }
}
