import 'unix_timestamp_base.dart';
import 'unix_timestamp_scheduler.dart';
import 'unix_timestamp_serializer.dart';

/// Fluent Unix timestamp helpers on `int`.
extension UnixTimestampIntExtensions on int {
  /// Converts this Unix second value to a UTC `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toDateTimeUtc();
  /// ```
  DateTime toDateTimeUtc() {
    return UnixTimestamp.toDateTimeUtc(this);
  }

  /// Converts this Unix second value to a local `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toDateTimeLocal();
  /// ```
  DateTime toDateTimeLocal() {
    return UnixTimestamp.toDateTimeLocal(this);
  }

  /// Converts this Unix second value to a wall-clock `DateTime` shifted by [offset].
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toDateTimeOffset(const Duration(hours: 3));
  /// ```
  DateTime toDateTimeOffset(Duration offset) {
    return UnixTimestamp.toDateTimeOffset(this, offset);
  }

  /// Converts this Unix second value to wall-clock time in a supported fixed-offset [zone].
  ///
  /// Example:
  /// ```dart
  /// 1779000216.toDateTimeZone('Asia/Riyadh');
  /// ```
  DateTime toDateTimeZone(String zone) {
    return UnixTimestamp.toDateTimeZone(this, zone);
  }

  /// Formats this Unix second value in a supported fixed-offset [zone].
  ///
  /// Example:
  /// ```dart
  /// 1779000216.formatInTimeZone('HH:mm:ss', 'Asia/Riyadh'); // '09:43:36'
  /// ```
  String formatInTimeZone(String pattern, String zone) {
    return UnixTimestamp.formatInTimeZone(this, pattern, zone);
  }

  /// Formats this timestamp as `yyyy-MM-dd`.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toDate(); // '2024-01-01'
  /// ```
  String toDate({bool local = false}) {
    return UnixTimestamp.format(this, 'yyyy-MM-dd', local: local);
  }

  /// Formats this timestamp as `HH:mm:ss`.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toTime(); // '00:00:00'
  /// ```
  String toTime({bool local = false}) {
    return UnixTimestamp.format(this, 'HH:mm:ss', local: local);
  }

  /// Formats this timestamp as `yyyy-MM-dd HH:mm:ss`.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toDateTimeString();
  /// ```
  String toDateTimeString({bool local = false}) {
    return UnixTimestamp.format(this, 'yyyy-MM-dd HH:mm:ss', local: local);
  }

  /// Formats this timestamp as an ISO 8601 UTC string.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toIso8601();
  /// ```
  String toIso8601() {
    return UnixTimestamp.toIso8601(this);
  }

  /// Formats this timestamp as a filesystem-safe slug.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toSlug(); // '20240101-000000'
  /// ```
  String toSlug() {
    return UnixTimestamp.toSlug(this);
  }

  /// Formats this timestamp for logs.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toLogFormat();
  /// ```
  String toLogFormat() {
    return UnixTimestamp.toLogFormat(this);
  }

  /// Formats this timestamp as an HTTP date.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toHttpDate();
  /// ```
  String toHttpDate() {
    return UnixTimestamp.toHttpDate(this);
  }

  /// Humanizes this timestamp relative to now.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() - 60).humanize();
  /// ```
  String humanize() {
    return UnixTimestamp.humanize(this);
  }

  /// Humanizes this timestamp relative to now using compact units.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() - 180).humanizeShort(); // '3m'
  /// ```
  String humanizeShort() {
    return UnixTimestamp.humanizeShort(this);
  }

  /// Humanizes this timestamp relative to [referenceTs].
  ///
  /// Example:
  /// ```dart
  /// 1704067140.humanizeFrom(1704067200); // '1 minute ago'
  /// ```
  String humanizeFrom(int referenceTs) {
    return UnixTimestamp.humanizeFrom(this, referenceTs);
  }

  /// Returns `true` when this timestamp is in the past.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() - 1).isPast;
  /// ```
  bool get isPast {
    return UnixTimestamp.isPast(this);
  }

  /// Returns `true` when this timestamp is in the future.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() + 1).isFuture;
  /// ```
  bool get isFuture {
    return UnixTimestamp.isFuture(this);
  }

  /// Returns `true` when this timestamp is today in UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.now().isToday;
  /// ```
  bool get isToday {
    return UnixTimestamp.isToday(this);
  }

  /// Returns `true` when this timestamp is yesterday in UTC.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() - 86400).isYesterday;
  /// ```
  bool get isYesterday {
    return UnixTimestamp.isYesterday(this);
  }

  /// Returns `true` when this timestamp is tomorrow in UTC.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() + 86400).isTomorrow;
  /// ```
  bool get isTomorrow {
    return UnixTimestamp.isTomorrow(this);
  }

  /// Returns `true` when this timestamp is Saturday or Sunday in UTC.
  ///
  /// Example:
  /// ```dart
  /// 1704499200.isWeekend;
  /// ```
  bool get isWeekend {
    return UnixTimestamp.isWeekend(this);
  }

  /// Returns `true` when this timestamp is Monday through Friday in UTC.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.isWeekday;
  /// ```
  bool get isWeekday {
    return UnixTimestamp.isWeekday(this);
  }

  /// Returns `true` when this timestamp falls in the current UTC week.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.now().isThisWeek;
  /// ```
  bool get isThisWeek {
    return UnixTimestamp.isThisWeek(this);
  }

  /// Returns `true` when this timestamp falls in the current UTC month.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.now().isThisMonth;
  /// ```
  bool get isThisMonth {
    return UnixTimestamp.isThisMonth(this);
  }

  /// Returns `true` when this timestamp falls in the current UTC year.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.now().isThisYear;
  /// ```
  bool get isThisYear {
    return UnixTimestamp.isThisYear(this);
  }

  /// Returns `true` when this timestamp is within [withinSeconds] of now.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.now().isRecent(withinSeconds: 5);
  /// ```
  bool isRecent({int withinSeconds = 60}) {
    return UnixTimestamp.isRecent(this, withinSeconds: withinSeconds);
  }

  /// Returns `true` when this timestamp is before [other].
  ///
  /// Example:
  /// ```dart
  /// 1.isBefore(2); // true
  /// ```
  bool isBefore(int other) {
    return UnixTimestamp.isBefore(this, other);
  }

  /// Returns `true` when this timestamp is after [other].
  ///
  /// Example:
  /// ```dart
  /// 2.isAfter(1); // true
  /// ```
  bool isAfter(int other) {
    return UnixTimestamp.isAfter(this, other);
  }

  /// Returns `true` when this timestamp is between [start] and [end], inclusive.
  ///
  /// Example:
  /// ```dart
  /// 2.isBetween(1, 3); // true
  /// ```
  bool isBetween(int start, int end) {
    return UnixTimestamp.isBetween(this, start, end);
  }

  /// Returns `true` when this timestamp shares a UTC day with [other].
  ///
  /// Example:
  /// ```dart
  /// 1704067200.isSameDay(1704070800);
  /// ```
  bool isSameDay(int other) {
    return UnixTimestamp.isSameDay(this, other);
  }

  /// Adds [n] seconds to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addSeconds(30);
  /// ```
  int addSeconds(int n) {
    return UnixTimestamp.addSeconds(this, n);
  }

  /// Adds [n] minutes to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addMinutes(1);
  /// ```
  int addMinutes(int n) {
    return UnixTimestamp.addMinutes(this, n);
  }

  /// Adds [n] hours to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addHours(1);
  /// ```
  int addHours(int n) {
    return UnixTimestamp.addHours(this, n);
  }

  /// Adds [n] days to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addDays(1);
  /// ```
  int addDays(int n) {
    return UnixTimestamp.addDays(this, n);
  }

  /// Adds [n] weeks to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addWeeks(1);
  /// ```
  int addWeeks(int n) {
    return UnixTimestamp.addWeeks(this, n);
  }

  /// Adds [n] calendar months to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addMonths(1);
  /// ```
  int addMonths(int n) {
    return UnixTimestamp.addMonths(this, n);
  }

  /// Adds [n] calendar years to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.addYears(1);
  /// ```
  int addYears(int n) {
    return UnixTimestamp.addYears(this, n);
  }

  /// Subtracts [n] days from this timestamp.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.subtractDays(1);
  /// ```
  int subtractDays(int n) {
    return UnixTimestamp.subtractDays(this, n);
  }

  /// Returns the absolute difference from [other] in days.
  ///
  /// Example:
  /// ```dart
  /// 1704153600.diffDays(1704067200); // 1
  /// ```
  int diffDays(int other) {
    return UnixTimestamp.diffDays(this, other);
  }

  /// Returns the absolute difference from [other] in hours.
  ///
  /// Example:
  /// ```dart
  /// 1704070800.diffHours(1704067200); // 1
  /// ```
  int diffHours(int other) {
    return UnixTimestamp.diffHours(this, other);
  }

  /// Returns the absolute difference from [other] in minutes.
  ///
  /// Example:
  /// ```dart
  /// 1704067260.diffMinutes(1704067200); // 1
  /// ```
  int diffMinutes(int other) {
    return UnixTimestamp.diffMinutes(this, other);
  }

  /// Returns a day-hour-minute-second difference from [other].
  ///
  /// Example:
  /// ```dart
  /// 1704067260.diffBreakdown(1704067200);
  /// ```
  Map<String, int> diffBreakdown(int other) {
    return UnixTimestamp.diffBreakdown(this, other);
  }

  /// Returns a countdown from now to this timestamp.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() + 60).countdown();
  /// ```
  Map<String, int> countdown() {
    return UnixTimestampScheduler.countdown(this);
  }

  /// Returns `true` when this timestamp has expired.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() - 1).isExpired;
  /// ```
  bool get isExpired {
    return UnixTimestampScheduler.isExpired(this);
  }

  /// Returns the duration until this timestamp, or `null` when expired.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() + 60).expiresIn;
  /// ```
  Duration? get expiresIn {
    return UnixTimestampScheduler.expiresIn(this);
  }

  /// Returns elapsed progress from [start] to this timestamp as `0.0` to `1.0`.
  ///
  /// Example:
  /// ```dart
  /// (UnixTimestamp.now() + 60).percentElapsed(UnixTimestamp.now());
  /// ```
  double percentElapsed(int start) {
    return UnixTimestampScheduler.percentElapsed(start, this);
  }

  /// Returns the start of this timestamp's UTC day.
  ///
  /// Example:
  /// ```dart
  /// 1704110400.startOfDay;
  /// ```
  int get startOfDay {
    return UnixTimestamp.startOfDay(this);
  }

  /// Returns the end of this timestamp's UTC day.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.endOfDay;
  /// ```
  int get endOfDay {
    return UnixTimestamp.endOfDay(this);
  }

  /// Returns the start of this timestamp's UTC week.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.startOfWeek;
  /// ```
  int get startOfWeek {
    return UnixTimestamp.startOfWeek(this);
  }

  /// Returns the end of this timestamp's UTC week.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.endOfWeek;
  /// ```
  int get endOfWeek {
    return UnixTimestamp.endOfWeek(this);
  }

  /// Returns the start of this timestamp's UTC month.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.startOfMonth;
  /// ```
  int get startOfMonth {
    return UnixTimestamp.startOfMonth(this);
  }

  /// Returns the end of this timestamp's UTC month.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.endOfMonth;
  /// ```
  int get endOfMonth {
    return UnixTimestamp.endOfMonth(this);
  }

  /// Returns the start of this timestamp's UTC year.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.startOfYear;
  /// ```
  int get startOfYear {
    return UnixTimestamp.startOfYear(this);
  }

  /// Returns the end of this timestamp's UTC year.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.endOfYear;
  /// ```
  int get endOfYear {
    return UnixTimestamp.endOfYear(this);
  }

  /// Returns the start of this timestamp's UTC quarter.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.startOfQuarter;
  /// ```
  int get startOfQuarter {
    return UnixTimestamp.startOfQuarter(this);
  }

  /// Returns the end of this timestamp's UTC quarter.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.endOfQuarter;
  /// ```
  int get endOfQuarter {
    return UnixTimestamp.endOfQuarter(this);
  }

  /// Rounds this timestamp to the nearest UTC hour.
  ///
  /// Example:
  /// ```dart
  /// 1704069000.roundToHour;
  /// ```
  int get roundToHour {
    return UnixTimestamp.roundToHour(this);
  }

  /// Floors this timestamp to the start of its UTC hour.
  ///
  /// Example:
  /// ```dart
  /// 1704070861.floorToHour;
  /// ```
  int get floorToHour {
    return UnixTimestamp.floorToHour(this);
  }

  /// Ceils this timestamp to the next UTC hour.
  ///
  /// Example:
  /// ```dart
  /// 1704070861.ceilToHour;
  /// ```
  int get ceilToHour {
    return UnixTimestamp.ceilToHour(this);
  }

  /// Detects this integer's likely timestamp unit.
  ///
  /// Example:
  /// ```dart
  /// 1704067200000.unit; // 'milliseconds'
  /// ```
  String get unit {
    return UnixTimestamp.detectUnit(this);
  }

  /// Normalizes this timestamp-like integer to Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// 1704067200000.normalizedSeconds; // 1704067200
  /// ```
  int get normalizedSeconds {
    return UnixTimestamp.normalizeToSeconds(this);
  }

  /// Normalizes this timestamp-like integer to Unix milliseconds.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.normalizedMilliseconds; // 1704067200000
  /// ```
  int get normalizedMilliseconds {
    return UnixTimestamp.normalizeToMilliseconds(this);
  }

  /// Normalizes this timestamp-like integer to Unix microseconds.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.normalizedMicroseconds; // 1704067200000000
  /// ```
  int get normalizedMicroseconds {
    return UnixTimestamp.normalizeToMicroseconds(this);
  }

  /// Normalizes this timestamp-like integer to Unix nanoseconds.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.normalizedNanoseconds; // 1704067200000000000
  /// ```
  int get normalizedNanoseconds {
    return UnixTimestamp.normalizeToNanoseconds(this);
  }

  /// Converts this integer between epoch timestamp units.
  ///
  /// Example:
  /// ```dart
  /// 1779000216000.convertUnixUnit(
  ///   from: UnixTimestampUnit.milliseconds,
  ///   to: UnixTimestampUnit.seconds,
  /// ); // 1779000216
  /// ```
  int convertUnixUnit({
    UnixTimestampUnit? from,
    required UnixTimestampUnit to,
  }) {
    return UnixTimestamp.convertUnit(this, from: from, to: to);
  }

  /// Converts this epoch value to a `DateTime`, auto-detecting its unit when omitted.
  ///
  /// Example:
  /// ```dart
  /// 1779000216000.toDateTimeUnit(); // UTC DateTime
  /// ```
  DateTime toDateTimeUnit({UnixTimestampUnit? unit, bool local = false}) {
    return UnixTimestamp.toDateTimeUnit(this, unit: unit, local: local);
  }

  /// Returns a conversion-tool summary for this epoch value.
  ///
  /// Example:
  /// ```dart
  /// 1779000216.epochInfo()['iso']; // '2026-05-17T06:43:36.000Z'
  /// ```
  Map<String, Object> epochInfo({UnixTimestampUnit? unit}) {
    return UnixTimestamp.epochInfo(this, unit: unit);
  }

  /// Treats this integer as duration seconds and breaks it into units.
  ///
  /// Example:
  /// ```dart
  /// 90061.secondsDurationBreakdown; // {'hours': 1, 'minutes': 1, ...}
  /// ```
  Map<String, int> get secondsDurationBreakdown {
    return UnixTimestamp.secondsToDurationBreakdown(this);
  }

  /// Converts this Unix seconds value to hexadecimal.
  ///
  /// Example:
  /// ```dart
  /// 1779000216.toUnixHex(); // '0x6a096398'
  /// ```
  String toUnixHex({bool prefix = true}) {
    return UnixTimestamp.toHex(this, prefix: prefix);
  }

  /// Returns `true` when this value fits in a signed 32-bit Unix seconds field.
  ///
  /// Example:
  /// ```dart
  /// 1779000216.isYear2038Safe; // true
  /// ```
  bool get isYear2038Safe {
    return UnixTimestamp.isYear2038Safe(this);
  }

  /// Returns `true` when this timestamp's UTC year is a leap year.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.isLeapYear;
  /// ```
  bool get isLeapYear {
    return UnixTimestamp.isLeapYear(this);
  }

  /// Converts this timestamp to a JSON-friendly map.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toJson();
  /// ```
  Map<String, dynamic> toJson() {
    return UnixTimestampSerializer.toJson(this);
  }

  /// Converts this timestamp to a Firestore `Timestamp`-shaped map.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toFirestoreTs();
  /// ```
  Map<String, int> toFirestoreTs() {
    return UnixTimestampSerializer.toFirestoreTs(this);
  }

  /// Converts this timestamp to a Protobuf `Timestamp`-shaped map.
  ///
  /// Example:
  /// ```dart
  /// 1704067200.toProto();
  /// ```
  Map<String, int> toProto() {
    return UnixTimestampSerializer.toProto(this);
  }
}

/// Fluent Unix timestamp helpers on `DateTime`.
extension UnixTimestampDateTimeExtensions on DateTime {
  /// Converts this `DateTime` to Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toUnixSeconds(); // 1704067200
  /// ```
  int toUnixSeconds() {
    return UnixTimestamp.fromDateTime(this);
  }

  /// Converts this `DateTime` to Unix milliseconds.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toUnixMs(); // 1704067200000
  /// ```
  int toUnixMs() {
    return UnixTimestamp.fromDateTimeMs(this);
  }

  /// Converts this `DateTime` to Unix microseconds.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toUnixUs(); // 1704067200000000
  /// ```
  int toUnixUs() {
    return UnixTimestamp.fromDateTimeUs(this);
  }

  /// Converts this `DateTime` to simulated Unix nanoseconds.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toUnixNano(); // 1704067200000000000
  /// ```
  int toUnixNano() {
    return UnixTimestamp.fromDateTimeNano(this);
  }

  /// Converts this `DateTime` to the requested epoch [unit].
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2026, 5, 17).toUnixUnit(UnixTimestampUnit.milliseconds);
  /// ```
  int toUnixUnit(UnixTimestampUnit unit) {
    return UnixTimestamp.fromDateTimeUnit(this, unit);
  }

  /// Humanizes this `DateTime` relative to now.
  ///
  /// Example:
  /// ```dart
  /// DateTime.now().humanize();
  /// ```
  String humanize() {
    return UnixTimestamp.humanize(toUnixSeconds());
  }

  /// Humanizes this `DateTime` relative to now using compact units.
  ///
  /// Example:
  /// ```dart
  /// DateTime.now().humanizeShort();
  /// ```
  String humanizeShort() {
    return UnixTimestamp.humanizeShort(toUnixSeconds());
  }

  /// Converts this `DateTime` to a Unix JSON map.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toUnixJson();
  /// ```
  Map<String, dynamic> toUnixJson() {
    return UnixTimestampSerializer.toJson(toUnixSeconds());
  }

  /// Converts this `DateTime` to a Firestore `Timestamp`-shaped map.
  ///
  /// Example:
  /// ```dart
  /// DateTime.utc(2024, 1, 1).toFirestoreTs();
  /// ```
  Map<String, int> toFirestoreTs() {
    return UnixTimestampSerializer.toFirestoreTs(toUnixSeconds());
  }
}
