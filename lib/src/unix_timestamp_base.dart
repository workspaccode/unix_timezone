import 'unix_timestamp_timezone.dart';
import 'unix_timestamp_utils.dart';

const int _secondsPerMinute = 60;
const int _secondsPerHour = 60 * _secondsPerMinute;
const int _secondsPerDay = 24 * _secondsPerHour;
const int _secondsPerWeek = 7 * _secondsPerDay;
final int _maxValidSeconds = DateTime.utc(2100, 12, 31, 23, 59, 59).millisecondsSinceEpoch ~/ 1000;
final int _maxValidMs = _maxValidSeconds * 1000 + 999;
final int _maxValidUs = _maxValidSeconds * 1000000 + 999999;
final int _maxValidNs = _maxValidSeconds * 1000000000 + 999999999;

/// Timestamp units used by epoch conversion tools.
///
/// Example:
/// ```dart
/// UnixTimestamp.convertUnit(
///   1779000216,
///   from: UnixTimestampUnit.seconds,
///   to: UnixTimestampUnit.milliseconds,
/// ); // 1779000216000
/// ```
enum UnixTimestampUnit {
  /// Unix seconds.
  seconds,

  /// Unix milliseconds.
  milliseconds,

  /// Unix microseconds.
  microseconds,

  /// Simulated Unix nanoseconds.
  nanoseconds,
}

/// Preferred date order for flexible date-to-epoch parsing.
///
/// Example:
/// ```dart
/// UnixTimestamp.fromDateInput(
///   '17-05-2026 06:43:36',
///   format: UnixDateInputFormat.dmy,
/// ); // 1779000216
/// ```
enum UnixDateInputFormat {
  /// Infer the date order from the input shape.
  auto,

  /// Parse dates as year-month-day.
  ymd,

  /// Parse dates as month-day-year.
  mdy,

  /// Parse dates as day-month-year.
  dmy,
}

/// A static API for Unix timestamp creation, conversion, formatting, comparison, and periods.
final class UnixTimestamp {
  const UnixTimestamp._();

  /// Returns the current Unix timestamp in UTC seconds.
  ///
  /// Example:
  /// ```dart
  /// final seconds = UnixTimestamp.now();
  /// ```
  static int now() {
    return DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  /// Returns the current Unix timestamp in UTC milliseconds.
  ///
  /// Example:
  /// ```dart
  /// final milliseconds = UnixTimestamp.nowMs();
  /// ```
  static int nowMs() {
    return DateTime.now().toUtc().millisecondsSinceEpoch;
  }

  /// Returns the current Unix timestamp in UTC microseconds.
  ///
  /// Example:
  /// ```dart
  /// final microseconds = UnixTimestamp.nowUs();
  /// ```
  static int nowUs() {
    return DateTime.now().toUtc().microsecondsSinceEpoch;
  }

  /// Returns the current Unix timestamp in simulated UTC nanoseconds.
  ///
  /// Example:
  /// ```dart
  /// final nanoseconds = UnixTimestamp.nowNano();
  /// ```
  static int nowNano() {
    return nowUs() * 1000;
  }

  /// Returns the Unix epoch value, always `0`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.epoch(); // 0
  /// ```
  static int epoch() {
    return 0;
  }

  /// Converts Unix [seconds] to a UTC `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeUtc(1704067200);
  /// ```
  static DateTime toDateTimeUtc(int seconds) {
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  /// Converts Unix [seconds] to a local `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeLocal(1704067200);
  /// ```
  static DateTime toDateTimeLocal(int seconds) {
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000).toLocal();
  }

  /// Converts Unix [seconds] to a wall-clock `DateTime` shifted by [offset].
  ///
  /// Dart has no arbitrary-offset `DateTime` type, so this returns a UTC `DateTime`
  /// whose fields represent the wall-clock time at the requested offset.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeOffset(1704067200, const Duration(hours: 3));
  /// ```
  static DateTime toDateTimeOffset(int seconds, Duration offset) {
    return toDateTimeUtc(seconds).add(offset);
  }

  /// Converts Unix [seconds] to the current device timezone.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeCurrentZone(1704067200);
  /// ```
  static DateTime toDateTimeCurrentZone(int seconds) {
    return toDateTimeUtc(seconds).toLocal();
  }

  /// Converts [dateTime] to Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateTime(DateTime.utc(2024, 1, 1)); // 1704067200
  /// ```
  static int fromDateTime(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  /// Converts [dateTime] to Unix milliseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateTimeMs(DateTime.utc(2024, 1, 1)); // 1704067200000
  /// ```
  static int fromDateTimeMs(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch;
  }

  /// Converts [dateTime] to Unix microseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateTimeUs(DateTime.utc(2024, 1, 1)); // 1704067200000000
  /// ```
  static int fromDateTimeUs(DateTime dateTime) {
    return dateTime.toUtc().microsecondsSinceEpoch;
  }

  /// Converts [dateTime] to simulated Unix nanoseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateTimeNano(DateTime.utc(2024, 1, 1)); // 1704067200000000000
  /// ```
  static int fromDateTimeNano(DateTime dateTime) {
    return fromDateTimeUs(dateTime) * 1000;
  }

  /// Converts Unix milliseconds [milliseconds] to a UTC `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.msToDateTimeUtc(1704067200000);
  /// ```
  static DateTime msToDateTimeUtc(int milliseconds) {
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  /// Converts Unix milliseconds [milliseconds] to a local `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.msToDateTimeLocal(1704067200000);
  /// ```
  static DateTime msToDateTimeLocal(int milliseconds) {
    return DateTime.fromMillisecondsSinceEpoch(milliseconds).toLocal();
  }

  /// Converts Unix microseconds [microseconds] to a UTC `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.usToDateTimeUtc(1704067200000000);
  /// ```
  static DateTime usToDateTimeUtc(int microseconds) {
    return DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
  }

  /// Converts Unix microseconds [microseconds] to a local `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.usToDateTimeLocal(1704067200000000);
  /// ```
  static DateTime usToDateTimeLocal(int microseconds) {
    return DateTime.fromMicrosecondsSinceEpoch(microseconds).toLocal();
  }

  /// Converts simulated Unix nanoseconds [nanoseconds] to a UTC `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.nanoToDateTimeUtc(1704067200000000000);
  /// ```
  static DateTime nanoToDateTimeUtc(int nanoseconds) {
    return DateTime.fromMicrosecondsSinceEpoch(nanoseconds ~/ 1000, isUtc: true);
  }

  /// Converts simulated Unix nanoseconds [nanoseconds] to a local `DateTime`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.nanoToDateTimeLocal(1704067200000000000);
  /// ```
  static DateTime nanoToDateTimeLocal(int nanoseconds) {
    return DateTime.fromMicrosecondsSinceEpoch(nanoseconds ~/ 1000).toLocal();
  }

  /// Converts an epoch [value] from one unit to another.
  ///
  /// If [from] is omitted, the unit is auto-detected from [value].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.convertUnit(
  ///   1779000216000,
  ///   to: UnixTimestampUnit.seconds,
  /// ); // 1779000216
  /// ```
  static int convertUnit(
    int value, {
    UnixTimestampUnit? from,
    required UnixTimestampUnit to,
  }) {
    final resolvedFrom = from ?? _requireDetectedUnit(value);
    if (resolvedFrom == to) {
      return value;
    }

    final nanoseconds = value * _nanosecondsPerUnit(resolvedFrom);
    return nanoseconds ~/ _nanosecondsPerUnit(to);
  }

  /// Converts [dateTime] to the requested epoch [unit].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateTimeUnit(DateTime.utc(2026, 5, 17), UnixTimestampUnit.milliseconds);
  /// ```
  static int fromDateTimeUnit(DateTime dateTime, UnixTimestampUnit unit) {
    return switch (unit) {
      UnixTimestampUnit.seconds => fromDateTime(dateTime),
      UnixTimestampUnit.milliseconds => fromDateTimeMs(dateTime),
      UnixTimestampUnit.microseconds => fromDateTimeUs(dateTime),
      UnixTimestampUnit.nanoseconds => fromDateTimeNano(dateTime),
    };
  }

  /// Converts an epoch [value] to a `DateTime`, auto-detecting the input unit when omitted.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeUnit(1779000216000); // UTC DateTime
  /// ```
  static DateTime toDateTimeUnit(
    int value, {
    UnixTimestampUnit? unit,
    bool local = false,
  }) {
    final resolvedUnit = unit ?? _requireDetectedUnit(value);
    final seconds = convertUnit(value, from: resolvedUnit, to: UnixTimestampUnit.seconds);
    return local ? toDateTimeLocal(seconds) : toDateTimeUtc(seconds);
  }

  /// Returns the current timestamp in the requested [unit].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.nowAs(UnixTimestampUnit.milliseconds);
  /// ```
  static int nowAs(UnixTimestampUnit unit) {
    return fromDateTimeUnit(DateTime.now().toUtc(), unit);
  }

  /// Returns the start of today's date in the requested [unit].
  ///
  /// Set [local] to `true` to use the device's local day instead of the UTC day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfTodayAs(UnixTimestampUnit.seconds);
  /// ```
  static int startOfTodayAs(UnixTimestampUnit unit, {bool local = false}) {
    final current = local ? DateTime.now() : DateTime.now().toUtc();
    final start = local
        ? DateTime(current.year, current.month, current.day)
        : DateTime.utc(current.year, current.month, current.day);
    return fromDateTimeUnit(start, unit);
  }

  /// Returns the end of today's date in the requested [unit].
  ///
  /// Set [local] to `true` to use the device's local day instead of the UTC day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfTodayAs(UnixTimestampUnit.milliseconds);
  /// ```
  static int endOfTodayAs(UnixTimestampUnit unit, {bool local = false}) {
    final startSeconds = convertUnit(
      startOfTodayAs(unit, local: local),
      from: unit,
      to: UnixTimestampUnit.seconds,
    );
    final endSeconds = endOfDay(startSeconds);
    return convertUnit(endSeconds, from: UnixTimestampUnit.seconds, to: unit);
  }

  /// Returns a conversion-tool summary for an epoch [value].
  ///
  /// When [unit] is omitted, the unit is auto-detected using [detectUnit].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.epochInfo(1779000216)['iso']; // '2026-05-17T06:43:36.000Z'
  /// ```
  static Map<String, Object> epochInfo(int value, {UnixTimestampUnit? unit}) {
    final resolvedUnit = unit ?? _unitFromName(detectUnit(value));
    if (resolvedUnit == null) {
      throw ArgumentError.value(value, 'value', 'Unknown timestamp unit');
    }

    final seconds = convertUnit(value, from: resolvedUnit, to: UnixTimestampUnit.seconds);
    final milliseconds = convertUnit(value, from: resolvedUnit, to: UnixTimestampUnit.milliseconds);
    final microseconds = convertUnit(value, from: resolvedUnit, to: UnixTimestampUnit.microseconds);
    final nanoseconds = convertUnit(value, from: resolvedUnit, to: UnixTimestampUnit.nanoseconds);
    final utc = toDateTimeUtc(seconds);
    final local = toDateTimeLocal(seconds);

    return <String, Object>{
      'input': value,
      'inputUnit': _unitName(resolvedUnit),
      'unit': _unitName(resolvedUnit),
      'seconds': seconds,
      'milliseconds': milliseconds,
      'microseconds': microseconds,
      'nanoseconds': nanoseconds,
      'utc': utc,
      'local': local,
      'iso': toIso8601(seconds),
      'httpDate': toHttpDate(seconds),
      'date': toDate(seconds),
      'time': toTime(seconds),
      'dateTime': toDateTimeString(seconds),
      'localDateTime': format(seconds, 'yyyy-MM-dd HH:mm:ss', local: true),
      'timezone': currentTimeZone(),
      'isValid': isValidSeconds(seconds),
    };
  }

  /// Returns conversion-tool summaries for multiple epoch [values].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.batchEpochInfo([1779000216, 1779000216000]);
  /// ```
  static List<Map<String, Object>> batchEpochInfo(
    Iterable<int> values, {
    UnixTimestampUnit? unit,
  }) {
    return values.map((value) => epochInfo(value, unit: unit)).toList(growable: false);
  }

  /// Normalizes multiple timestamp-like [values] to Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.batchNormalizeToSeconds([1779000216, 1779000216000]);
  /// ```
  static List<int> batchNormalizeToSeconds(Iterable<int> values) {
    return values.map(normalizeToSeconds).toList(growable: false);
  }

  /// Breaks a duration in [seconds] into approximate years/months plus exact smaller units.
  ///
  /// A year is treated as `365.25` days and a month as `30.437` days, matching
  /// common epoch-converter reference values.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.secondsToDurationBreakdown(90061);
  /// ```
  static Map<String, int> secondsToDurationBreakdown(int seconds) {
    assert(seconds >= 0, 'seconds must be non-negative');
    var remaining = seconds;
    const secondsPerApproxYear = 31557600;
    const secondsPerApproxMonth = 2629743;

    final years = remaining ~/ secondsPerApproxYear;
    remaining %= secondsPerApproxYear;
    final months = remaining ~/ secondsPerApproxMonth;
    remaining %= secondsPerApproxMonth;
    final weeks = remaining ~/ _secondsPerWeek;
    remaining %= _secondsPerWeek;
    final days = remaining ~/ _secondsPerDay;
    remaining %= _secondsPerDay;
    final hours = remaining ~/ _secondsPerHour;
    remaining %= _secondsPerHour;
    final minutes = remaining ~/ _secondsPerMinute;
    remaining %= _secondsPerMinute;

    return <String, int>{
      'years': years,
      'months': months,
      'weeks': weeks,
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': remaining,
    };
  }

  /// Converts Unix [seconds] to a hexadecimal timestamp.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toHex(1779000216); // '0x6a096398'
  /// ```
  static String toHex(int seconds, {bool prefix = true}) {
    final hex = seconds.toRadixString(16);
    return prefix ? '0x$hex' : hex;
  }

  /// Parses a hexadecimal Unix timestamp into seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromHex('0x6a096398'); // 1779000216
  /// ```
  static int fromHex(String hex) {
    final normalized = hex.trim().toLowerCase().replaceFirst(RegExp(r'^0x'), '');
    if (normalized.isEmpty) {
      throw FormatException('Hex timestamp must not be empty', hex);
    }
    return int.parse(normalized, radix: 16);
  }

  /// Returns the maximum signed 32-bit Unix timestamp.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.maxInt32Timestamp(); // 2147483647
  /// ```
  static int maxInt32Timestamp() {
    return 2147483647;
  }

  /// Returns the UTC `DateTime` for the signed 32-bit Unix timestamp limit.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.year2038LimitUtc();
  /// ```
  static DateTime year2038LimitUtc() {
    return toDateTimeUtc(maxInt32Timestamp());
  }

  /// Returns `true` when [value] fits in a signed 32-bit Unix seconds field.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isYear2038Safe(1779000216); // true
  /// ```
  static bool isYear2038Safe(int value) {
    final seconds = normalizeToSeconds(value);
    return seconds >= 0 && seconds <= maxInt32Timestamp();
  }

  /// Parses an ISO 8601 string into Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromIso8601('2024-01-01T00:00:00.000Z'); // 1704067200
  /// ```
  static int fromIso8601(String iso) {
    return fromDateTime(DateTime.parse(iso));
  }

  /// Converts Unix [seconds] to an ISO 8601 UTC string.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toIso8601(1704067200); // '2024-01-01T00:00:00.000Z'
  /// ```
  static String toIso8601(int seconds) {
    return toDateTimeUtc(seconds).toIso8601String();
  }

  /// Converts Unix [seconds] to an HTTP date string.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toHttpDate(1704067200); // 'Mon, 01 Jan 2024 00:00:00 GMT'
  /// ```
  static String toHttpDate(int seconds) {
    final dateTime = toDateTimeUtc(seconds);
    final weekday = UnixTimestampUtils.weekdayShort(dateTime.weekday);
    final month = UnixTimestampUtils.monthShort(dateTime.month);
    return '$weekday, ${UnixTimestampUtils.twoDigits(dateTime.day)} $month '
        '${dateTime.year} ${UnixTimestampUtils.twoDigits(dateTime.hour)}:'
        '${UnixTimestampUtils.twoDigits(dateTime.minute)}:'
        '${UnixTimestampUtils.twoDigits(dateTime.second)} GMT';
  }

  /// Parses an HTTP date string into Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromHttpDate('Mon, 01 Jan 2024 00:00:00 GMT'); // 1704067200
  /// ```
  static int fromHttpDate(String httpDate) {
    return fromDateTime(_parseHttpDate(httpDate));
  }

  /// Parses a `yyyy-MM-dd` UTC date string into Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateString('2024-01-01'); // 1704067200
  /// ```
  static int fromDateString(String date) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(date);
    if (match == null) {
      throw FormatException('Expected yyyy-MM-dd', date);
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final dateTime = DateTime.utc(year, month, day);
    if (dateTime.year != year || dateTime.month != month || dateTime.day != day) {
      throw FormatException('Invalid calendar date', date);
    }
    return fromDateTime(dateTime);
  }

  /// Parses a flexible date/time input into Unix seconds.
  ///
  /// Supports epoch values, ISO 8601, HTTP/RFC-style dates, `Y-M-D`, `M/D/Y`,
  /// and `D-M-Y` inputs. When the input has no timezone, [local] controls
  /// whether it is interpreted as local time or UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.fromDateInput('17-05-2026 06:43:36', format: UnixDateInputFormat.dmy);
  /// ```
  static int fromDateInput(
    String input, {
    UnixDateInputFormat format = UnixDateInputFormat.auto,
    bool local = false,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Date input must not be empty');
    }

    final numeric = int.tryParse(trimmed);
    if (numeric != null) {
      return normalizeToSeconds(numeric);
    }

    final httpLike = RegExp(
      r'([A-Za-z]{3,}|,\s*\d{1,2}\s+[A-Za-z]{3}|GMT|UTC|UT|[+-]\d{2}:?\d{2})',
      caseSensitive: false,
    ).hasMatch(trimmed);
    if (httpLike) {
      try {
        return fromHttpDate(trimmed);
      } on FormatException {
        // Continue to ISO/numeric parsing below.
      }
    }

    final hasExplicitZone =
        RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false).hasMatch(trimmed);
    if (hasExplicitZone) {
      return fromDateTime(DateTime.parse(trimmed));
    }

    final numericDate = _parseNumericDateInput(trimmed, format, local: local);
    if (numericDate != null) {
      return fromDateTime(numericDate);
    }

    return fromDateTime(DateTime.parse(trimmed));
  }

  /// Formats Unix [seconds] using simple tokens.
  ///
  /// Supported tokens are `yyyy`, `MMMM`, `MMM`, `MM`, `dd`, `HH`, `mm`, `ss`,
  /// `SSS`, `E`, and `EEEE`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.format(1779000216, 'EEEE, MMM dd yyyy'); // 'Sunday, May 17 2026'
  /// ```
  static String format(int seconds, String pattern, {bool local = false}) {
    final dateTime = local ? toDateTimeLocal(seconds) : toDateTimeUtc(seconds);
    return _formatDateTime(dateTime, pattern);
  }

  /// Formats Unix [seconds] as `yyyy-MM-dd`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDate(1704067200); // '2024-01-01'
  /// ```
  static String toDate(int seconds) {
    return format(seconds, 'yyyy-MM-dd');
  }

  /// Formats Unix [seconds] as `HH:mm:ss`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toTime(1704067200); // '00:00:00'
  /// ```
  static String toTime(int seconds) {
    return format(seconds, 'HH:mm:ss');
  }

  /// Formats Unix [seconds] as `yyyy-MM-dd HH:mm:ss`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeString(1704067200); // '2024-01-01 00:00:00'
  /// ```
  static String toDateTimeString(int seconds) {
    return format(seconds, 'yyyy-MM-dd HH:mm:ss');
  }

  /// Formats Unix [seconds] as `yyyy-MM-dd HH:mm:ss.SSS`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeMs(1704067200); // '2024-01-01 00:00:00.000'
  /// ```
  static String toDateTimeMs(int seconds) {
    return format(seconds, 'yyyy-MM-dd HH:mm:ss.SSS');
  }

  /// Formats Unix [seconds] as a filesystem-safe slug.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toSlug(1704067200); // '20240101-000000'
  /// ```
  static String toSlug(int seconds) {
    return format(seconds, 'yyyyMMdd-HHmmss');
  }

  /// Formats Unix [seconds] as a log timestamp.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toLogFormat(1704067200); // '[2024-01-01 00:00:00]'
  /// ```
  static String toLogFormat(int seconds) {
    return '[${toDateTimeString(seconds)}]';
  }

  /// Humanizes Unix [seconds] relative to now.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.humanize(UnixTimestamp.now() - 60); // '1 minute ago'
  /// ```
  static String humanize(int seconds) {
    return humanizeFrom(seconds, now());
  }

  /// Humanizes Unix [seconds] relative to [referenceTs].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.humanizeFrom(1704067140, 1704067200); // '1 minute ago'
  /// ```
  static String humanizeFrom(int seconds, int referenceTs) {
    final delta = seconds - referenceTs;
    final absolute = delta.abs();

    if (absolute <= 5) {
      return 'just now';
    }

    if (absolute >= _secondsPerDay) {
      final dayDelta = (startOfDay(seconds) - startOfDay(referenceTs)) ~/ _secondsPerDay;
      if (dayDelta == -1) {
        return 'yesterday';
      }
      if (dayDelta == 1) {
        return 'tomorrow';
      }
      if (dayDelta >= -13 && dayDelta <= -7) {
        return 'last week';
      }
      if (dayDelta >= 7 && dayDelta <= 13) {
        return 'next week';
      }
    }

    final unit = _humanUnit(absolute);
    final value = unit.$1;
    final label = unit.$2;
    final plural = value == 1 ? label : '${label}s';
    return delta < 0 ? '$value $plural ago' : 'in $value $plural';
  }

  /// Humanizes Unix [seconds] relative to now using compact units.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.humanizeShort(UnixTimestamp.now() - 180); // '3m'
  /// ```
  static String humanizeShort(int seconds) {
    final absolute = (seconds - now()).abs();
    if (absolute < _secondsPerMinute) {
      return '${absolute}s';
    }
    if (absolute < _secondsPerHour) {
      return '${absolute ~/ _secondsPerMinute}m';
    }
    if (absolute < _secondsPerDay) {
      return '${absolute ~/ _secondsPerHour}h';
    }
    if (absolute < _secondsPerWeek) {
      return '${absolute ~/ _secondsPerDay}d';
    }
    if (absolute < 365 * _secondsPerDay) {
      return '${absolute ~/ _secondsPerWeek}w';
    }
    return '${absolute ~/ (365 * _secondsPerDay)}y';
  }

  /// Adds [n] seconds to [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addSeconds(1704067200, 30); // 1704067230
  /// ```
  static int addSeconds(int ts, int n) {
    return ts + n;
  }

  /// Adds [n] minutes to [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addMinutes(1704067200, 1); // 1704067260
  /// ```
  static int addMinutes(int ts, int n) {
    return ts + n * _secondsPerMinute;
  }

  /// Adds [n] hours to [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addHours(1704067200, 1); // 1704070800
  /// ```
  static int addHours(int ts, int n) {
    return ts + n * _secondsPerHour;
  }

  /// Adds [n] days to [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addDays(1704067200, 1); // 1704153600
  /// ```
  static int addDays(int ts, int n) {
    return ts + n * _secondsPerDay;
  }

  /// Adds [n] weeks to [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addWeeks(1704067200, 1); // 1704672000
  /// ```
  static int addWeeks(int ts, int n) {
    return ts + n * _secondsPerWeek;
  }

  /// Adds [n] calendar months to [ts], clamping invalid month days.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addMonths(1706659200, 1); // Feb 29, 2024
  /// ```
  static int addMonths(int ts, int n) {
    final dateTime = toDateTimeUtc(ts);
    final totalMonths = dateTime.year * 12 + dateTime.month - 1 + n;
    final year = _floorDiv(totalMonths, 12);
    final month = _positiveModulo(totalMonths, 12) + 1;
    final day = UnixTimestampUtils.clampDay(year, month, dateTime.day);
    return fromDateTime(
      DateTime.utc(
        year,
        month,
        day,
        dateTime.hour,
        dateTime.minute,
        dateTime.second,
        dateTime.millisecond,
        dateTime.microsecond,
      ),
    );
  }

  /// Adds [n] calendar years to [ts], clamping leap-day dates when needed.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.addYears(1709164800, 1); // Feb 28, 2025
  /// ```
  static int addYears(int ts, int n) {
    final dateTime = toDateTimeUtc(ts);
    final year = dateTime.year + n;
    final day = UnixTimestampUtils.clampDay(year, dateTime.month, dateTime.day);
    return fromDateTime(
      DateTime.utc(
        year,
        dateTime.month,
        day,
        dateTime.hour,
        dateTime.minute,
        dateTime.second,
        dateTime.millisecond,
        dateTime.microsecond,
      ),
    );
  }

  /// Subtracts [n] seconds from [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.subtractSeconds(1704067200, 30); // 1704067170
  /// ```
  static int subtractSeconds(int ts, int n) {
    return addSeconds(ts, -n);
  }

  /// Subtracts [n] minutes from [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.subtractMinutes(1704067200, 1); // 1704067140
  /// ```
  static int subtractMinutes(int ts, int n) {
    return addMinutes(ts, -n);
  }

  /// Subtracts [n] hours from [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.subtractHours(1704067200, 1); // 1704063600
  /// ```
  static int subtractHours(int ts, int n) {
    return addHours(ts, -n);
  }

  /// Subtracts [n] days from [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.subtractDays(1704067200, 1); // 1703980800
  /// ```
  static int subtractDays(int ts, int n) {
    return addDays(ts, -n);
  }

  /// Rounds [ts] to the nearest minute.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.roundToMinute(1704067231); // 1704067260
  /// ```
  static int roundToMinute(int ts) {
    return _roundTo(ts, _secondsPerMinute);
  }

  /// Rounds [ts] to the nearest hour.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.roundToHour(1704069000); // 1704070800
  /// ```
  static int roundToHour(int ts) {
    return _roundTo(ts, _secondsPerHour);
  }

  /// Rounds [ts] to the nearest UTC day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.roundToDay(1704110400); // 1704153600
  /// ```
  static int roundToDay(int ts) {
    return _roundTo(ts, _secondsPerDay);
  }

  /// Floors [ts] to the start of its UTC hour.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.floorToHour(1704070861); // 1704070800
  /// ```
  static int floorToHour(int ts) {
    return ts - (ts % _secondsPerHour);
  }

  /// Ceils [ts] to the start of the next UTC hour unless already aligned.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.ceilToHour(1704070861); // 1704074400
  /// ```
  static int ceilToHour(int ts) {
    final floored = floorToHour(ts);
    return floored == ts ? ts : floored + _secondsPerHour;
  }

  /// Returns the absolute difference between [ts1] and [ts2] in seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffSeconds(1704067260, 1704067200); // 60
  /// ```
  static int diffSeconds(int ts1, int ts2) {
    return (ts1 - ts2).abs();
  }

  /// Returns the absolute difference between [ts1] and [ts2] in minutes.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffMinutes(1704067260, 1704067200); // 1
  /// ```
  static int diffMinutes(int ts1, int ts2) {
    return diffSeconds(ts1, ts2) ~/ _secondsPerMinute;
  }

  /// Returns the absolute difference between [ts1] and [ts2] in hours.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffHours(1704070800, 1704067200); // 1
  /// ```
  static int diffHours(int ts1, int ts2) {
    return diffSeconds(ts1, ts2) ~/ _secondsPerHour;
  }

  /// Returns the absolute difference between [ts1] and [ts2] in days.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffDays(1704153600, 1704067200); // 1
  /// ```
  static int diffDays(int ts1, int ts2) {
    return diffSeconds(ts1, ts2) ~/ _secondsPerDay;
  }

  /// Returns the absolute difference between [ts1] and [ts2] in weeks.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffWeeks(1704672000, 1704067200); // 1
  /// ```
  static int diffWeeks(int ts1, int ts2) {
    return diffSeconds(ts1, ts2) ~/ _secondsPerWeek;
  }

  /// Returns the approximate absolute difference between [ts1] and [ts2] in months.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffMonths(1706659200, 1704067200); // 1
  /// ```
  static int diffMonths(int ts1, int ts2) {
    return diffDays(ts1, ts2) ~/ 30;
  }

  /// Returns the approximate absolute difference between [ts1] and [ts2] in years.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffYears(1735689600, 1704067200); // 1
  /// ```
  static int diffYears(int ts1, int ts2) {
    return diffDays(ts1, ts2) ~/ 365;
  }

  /// Returns a day-hour-minute-second breakdown of the absolute difference.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.diffBreakdown(1704249910, 1704067200);
  /// ```
  static Map<String, int> diffBreakdown(int ts1, int ts2) {
    var remaining = diffSeconds(ts1, ts2);
    final days = remaining ~/ _secondsPerDay;
    remaining %= _secondsPerDay;
    final hours = remaining ~/ _secondsPerHour;
    remaining %= _secondsPerHour;
    final minutes = remaining ~/ _secondsPerMinute;
    remaining %= _secondsPerMinute;
    return <String, int>{
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': remaining,
    };
  }

  /// Returns `true` when [ts1] is before [ts2].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isBefore(1, 2); // true
  /// ```
  static bool isBefore(int ts1, int ts2) {
    return ts1 < ts2;
  }

  /// Returns `true` when [ts1] is after [ts2].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isAfter(2, 1); // true
  /// ```
  static bool isAfter(int ts1, int ts2) {
    return ts1 > ts2;
  }

  /// Returns `true` when [ts1] equals [ts2].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isSame(1, 1); // true
  /// ```
  static bool isSame(int ts1, int ts2) {
    return ts1 == ts2;
  }

  /// Returns `true` when [ts] is before the current second.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isPast(UnixTimestamp.now() - 1); // true
  /// ```
  static bool isPast(int ts) {
    return ts < now();
  }

  /// Returns `true` when [ts] is after the current second.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isFuture(UnixTimestamp.now() + 1); // true
  /// ```
  static bool isFuture(int ts) {
    return ts > now();
  }

  /// Returns `true` when [ts] falls on the current UTC day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isToday(UnixTimestamp.now()); // true
  /// ```
  static bool isToday(int ts) {
    return isSameDay(ts, now());
  }

  /// Returns `true` when [ts] falls on yesterday in UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isYesterday(UnixTimestamp.now() - 86400);
  /// ```
  static bool isYesterday(int ts) {
    return isSameDay(ts, subtractDays(now(), 1));
  }

  /// Returns `true` when [ts] falls on tomorrow in UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isTomorrow(UnixTimestamp.now() + 86400);
  /// ```
  static bool isTomorrow(int ts) {
    return isSameDay(ts, addDays(now(), 1));
  }

  /// Returns `true` when [ts] falls in the current UTC week.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isThisWeek(UnixTimestamp.now()); // true
  /// ```
  static bool isThisWeek(int ts) {
    final current = now();
    return isBetween(ts, startOfWeek(current), endOfWeek(current));
  }

  /// Returns `true` when [ts] falls in the current UTC month.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isThisMonth(UnixTimestamp.now()); // true
  /// ```
  static bool isThisMonth(int ts) {
    return isSameMonth(ts, now());
  }

  /// Returns `true` when [ts] falls in the current UTC year.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isThisYear(UnixTimestamp.now()); // true
  /// ```
  static bool isThisYear(int ts) {
    return isSameYear(ts, now());
  }

  /// Returns `true` when [ts] is Saturday or Sunday in UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isWeekend(1704499200); // Saturday
  /// ```
  static bool isWeekend(int ts) {
    final weekday = toDateTimeUtc(ts).weekday;
    return weekday == DateTime.saturday || weekday == DateTime.sunday;
  }

  /// Returns `true` when [ts] is Monday through Friday in UTC.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isWeekday(1704067200); // true
  /// ```
  static bool isWeekday(int ts) {
    return !isWeekend(ts);
  }

  /// Returns `true` when [ts] is within [withinSeconds] of now.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isRecent(UnixTimestamp.now(), withinSeconds: 5); // true
  /// ```
  static bool isRecent(int ts, {int withinSeconds = 60}) {
    assert(withinSeconds >= 0, 'withinSeconds must be non-negative');
    return diffSeconds(ts, now()) <= withinSeconds;
  }

  /// Returns `true` when [ts1] and [ts2] share the same UTC day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isSameDay(1704067200, 1704070800); // true
  /// ```
  static bool isSameDay(int ts1, int ts2) {
    final first = toDateTimeUtc(ts1);
    final second = toDateTimeUtc(ts2);
    return first.year == second.year && first.month == second.month && first.day == second.day;
  }

  /// Returns `true` when [ts1] and [ts2] share the same UTC month.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isSameMonth(1704067200, 1706659200); // true
  /// ```
  static bool isSameMonth(int ts1, int ts2) {
    final first = toDateTimeUtc(ts1);
    final second = toDateTimeUtc(ts2);
    return first.year == second.year && first.month == second.month;
  }

  /// Returns `true` when [ts1] and [ts2] share the same UTC year.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isSameYear(1704067200, 1735603200); // true
  /// ```
  static bool isSameYear(int ts1, int ts2) {
    return toDateTimeUtc(ts1).year == toDateTimeUtc(ts2).year;
  }

  /// Returns `true` when [ts] is between [start] and [end], inclusive.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isBetween(2, 1, 3); // true
  /// ```
  static bool isBetween(int ts, int start, int end) {
    final lower = start < end ? start : end;
    final upper = start < end ? end : start;
    return ts >= lower && ts <= upper;
  }

  /// Returns `true` when [value] is a second timestamp from epoch through year 2100.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isValidSeconds(1704067200); // true
  /// ```
  static bool isValidSeconds(int value) {
    return value >= 0 && value <= _maxValidSeconds;
  }

  /// Returns `true` when [value] is a millisecond timestamp from epoch through year 2100.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isValidMs(1704067200000); // true
  /// ```
  static bool isValidMs(int value) {
    return value >= 0 && value <= _maxValidMs;
  }

  /// Returns `true` when [value] is a microsecond timestamp from epoch through year 2100.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isValidUs(1704067200000000); // true
  /// ```
  static bool isValidUs(int value) {
    return value >= 0 && value <= _maxValidUs;
  }

  /// Returns `true` when [value] is a simulated nanosecond timestamp from epoch through year 2100.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isValidNs(1704067200000000000); // true
  /// ```
  static bool isValidNs(int value) {
    return value >= 0 && value <= _maxValidNs;
  }

  /// Detects the likely unit for [value].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.detectUnit(1704067200000000000); // 'nanoseconds'
  /// ```
  static String detectUnit(int value) {
    if (isValidSeconds(value)) {
      return 'seconds';
    }
    if (value >= 100000000000 && isValidMs(value)) {
      return 'milliseconds';
    }
    if (value >= 100000000000000 && isValidUs(value)) {
      return 'microseconds';
    }
    if (value >= 100000000000000000 && isValidNs(value)) {
      return 'nanoseconds';
    }
    return 'unknown';
  }

  /// Normalizes second, millisecond, microsecond, or nanosecond [value] to Unix seconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.normalizeToSeconds(1704067200000); // 1704067200
  /// ```
  static int normalizeToSeconds(int value) {
    return switch (detectUnit(value)) {
      'seconds' => value,
      'milliseconds' => value ~/ 1000,
      'microseconds' => value ~/ 1000000,
      'nanoseconds' => value ~/ 1000000000,
      _ => throw ArgumentError.value(value, 'value', 'Unknown timestamp unit'),
    };
  }

  /// Normalizes second, millisecond, microsecond, or nanosecond [value] to Unix milliseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.normalizeToMilliseconds(1704067200); // 1704067200000
  /// ```
  static int normalizeToMilliseconds(int value) {
    final unit = _unitFromName(detectUnit(value));
    if (unit == null) {
      throw ArgumentError.value(value, 'value', 'Unknown timestamp unit');
    }
    return convertUnit(value, from: unit, to: UnixTimestampUnit.milliseconds);
  }

  /// Normalizes second, millisecond, microsecond, or nanosecond [value] to Unix microseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.normalizeToMicroseconds(1704067200); // 1704067200000000
  /// ```
  static int normalizeToMicroseconds(int value) {
    final unit = _unitFromName(detectUnit(value));
    if (unit == null) {
      throw ArgumentError.value(value, 'value', 'Unknown timestamp unit');
    }
    return convertUnit(value, from: unit, to: UnixTimestampUnit.microseconds);
  }

  /// Normalizes second, millisecond, microsecond, or nanosecond [value] to Unix nanoseconds.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.normalizeToNanoseconds(1704067200); // 1704067200000000000
  /// ```
  static int normalizeToNanoseconds(int value) {
    final unit = _unitFromName(detectUnit(value));
    if (unit == null) {
      throw ArgumentError.value(value, 'value', 'Unknown timestamp unit');
    }
    return convertUnit(value, from: unit, to: UnixTimestampUnit.nanoseconds);
  }

  /// Returns `true` when the UTC year containing [ts] is a leap year.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isLeapYear(1704067200); // true
  /// ```
  static bool isLeapYear(int ts) {
    return UnixTimestampUtils.isLeapYearValue(toDateTimeUtc(ts).year);
  }

  /// Returns an approximate DST status for [ts] in the current local timezone.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isDST(UnixTimestamp.now());
  /// ```
  static bool isDST(int ts) {
    final local = toDateTimeUtc(ts).toLocal();
    final january = DateTime(local.year).timeZoneOffset;
    final july = DateTime(local.year, 7).timeZoneOffset;
    if (january == july) {
      return false;
    }
    final dstMinutes = january.inMinutes > july.inMinutes ? january.inMinutes : july.inMinutes;
    return local.timeZoneOffset.inMinutes == dstMinutes;
  }

  /// Returns the current device timezone name.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.currentTimeZoneName(); // 'GMT' or a platform-specific name
  /// ```
  static String currentTimeZoneName() {
    return DateTime.now().timeZoneName;
  }

  /// Returns the current device timezone offset.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.currentTimeZoneOffset(); // Duration(hours: 3)
  /// ```
  static Duration currentTimeZoneOffset() {
    return DateTime.now().timeZoneOffset;
  }

  /// Returns the current device timezone offset formatted as `+HH:mm`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.currentTimeZoneOffsetString(); // '+03:00'
  /// ```
  static String currentTimeZoneOffsetString() {
    return UnixTimestampUtils.formatOffset(currentTimeZoneOffset());
  }

  /// Returns current device timezone details.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.currentTimeZone(); // {'name': 'GMT', 'offset': '+00:00', ...}
  /// ```
  static Map<String, Object> currentTimeZone() {
    final offset = currentTimeZoneOffset();
    return <String, Object>{
      'name': currentTimeZoneName(),
      'offset': UnixTimestampUtils.formatOffset(offset),
      'offsetMinutes': offset.inMinutes,
    };
  }

  /// Returns the current device timezone as a fixed-offset `UnixTimeZone`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.currentUnixTimeZone().offsetMinutes;
  /// ```
  static UnixTimeZone currentUnixTimeZone() {
    final offset = currentTimeZoneOffset();
    final offsetString = UnixTimestampUtils.formatOffset(offset);
    return UnixTimeZone(
      id: currentTimeZoneName(),
      name: currentTimeZoneName(),
      offset: offset,
      aliases: <String>[offsetString],
    );
  }

  /// Returns current device timezone details or a supported [zone] by id, alias, or offset.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.getTimeZone('Asia/Riyadh'); // {'offset': '+03:00', ...}
  /// ```
  static Map<String, Object> getTimeZone([String? zone]) {
    if (zone == null) {
      return currentTimeZone();
    }
    return requireTimeZone(zone).toMap();
  }

  /// Returns all available fixed-offset zones and common aliases.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.availableTimeZones().first.id;
  /// ```
  static List<UnixTimeZone> availableTimeZones({
    bool includeFixedOffsets = true,
    bool includeCommonAliases = true,
    int fixedOffsetStepMinutes = 15,
  }) {
    final zones = <UnixTimeZone>[];
    if (includeFixedOffsets) {
      zones.addAll(UnixTimeZoneRegistry.fixedOffsetZones(stepMinutes: fixedOffsetStepMinutes));
    }
    if (includeCommonAliases) {
      zones.addAll(UnixTimeZoneRegistry.commonZones);
    }
    return List<UnixTimeZone>.unmodifiable(zones);
  }

  /// Returns available timezone ids.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.availableTimeZoneNames().contains('Asia/Riyadh');
  /// ```
  static List<String> availableTimeZoneNames({
    bool includeFixedOffsets = true,
    bool includeCommonAliases = true,
    int fixedOffsetStepMinutes = 15,
  }) {
    return availableTimeZones(
      includeFixedOffsets: includeFixedOffsets,
      includeCommonAliases: includeCommonAliases,
      fixedOffsetStepMinutes: fixedOffsetStepMinutes,
    ).map((zone) => zone.id).toList(growable: false);
  }

  /// Finds a supported timezone by id, alias, or offset string.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.findTimeZone('Asia/Riyadh')?.offset.inHours; // 3
  /// ```
  static UnixTimeZone? findTimeZone(String zone) {
    return UnixTimeZoneRegistry.find(zone);
  }

  /// Finds a supported timezone or throws when [zone] is unknown.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.requireTimeZone('+03:00').id; // 'UTC+03:00'
  /// ```
  static UnixTimeZone requireTimeZone(String zone) {
    final found = findTimeZone(zone);
    if (found == null) {
      throw ArgumentError.value(zone, 'zone', 'Unsupported timezone');
    }
    return found;
  }

  /// Returns `true` when [zone] is supported by the built-in fixed-offset registry.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.isTimeZoneAvailable('Asia/Riyadh'); // true
  /// ```
  static bool isTimeZoneAvailable(String zone) {
    return findTimeZone(zone) != null;
  }

  /// Returns the fixed UTC offset for [zone].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.timeZoneOffset('Asia/Riyadh'); // Duration(hours: 3)
  /// ```
  static Duration timeZoneOffset(String zone) {
    return requireTimeZone(zone).offset;
  }

  /// Returns the fixed UTC offset for [zone] formatted as `+HH:mm`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.timeZoneOffsetString('Asia/Riyadh'); // '+03:00'
  /// ```
  static String timeZoneOffsetString(String zone) {
    return requireTimeZone(zone).offsetString;
  }

  /// Converts Unix [seconds] to wall-clock time in a supported fixed-offset [zone].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.toDateTimeZone(1779000216, 'Asia/Riyadh');
  /// ```
  static DateTime toDateTimeZone(int seconds, String zone) {
    return toDateTimeUtc(seconds).add(requireTimeZone(zone).offset);
  }

  /// Formats Unix [seconds] in a supported fixed-offset [zone].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.formatInTimeZone(1779000216, 'HH:mm:ss', 'Asia/Riyadh'); // '09:43:36'
  /// ```
  static String formatInTimeZone(int seconds, String pattern, String zone) {
    final dateTime = toDateTimeZone(seconds, zone);
    return _formatDateTime(dateTime, pattern);
  }

  /// Returns the start of the UTC minute containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfMinute(1704067231); // 1704067200
  /// ```
  static int startOfMinute(int ts) {
    return ts - (ts % _secondsPerMinute);
  }

  /// Returns the end of the UTC minute containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfMinute(1704067200); // 1704067259
  /// ```
  static int endOfMinute(int ts) {
    return startOfMinute(ts) + _secondsPerMinute - 1;
  }

  /// Returns the start of the UTC hour containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfHour(1704067500); // 1704067200
  /// ```
  static int startOfHour(int ts) {
    return floorToHour(ts);
  }

  /// Returns the end of the UTC hour containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfHour(1704067200); // 1704070799
  /// ```
  static int endOfHour(int ts) {
    return startOfHour(ts) + _secondsPerHour - 1;
  }

  /// Returns the start of the UTC day containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfDay(1704110400); // 1704067200
  /// ```
  static int startOfDay(int ts) {
    final dateTime = toDateTimeUtc(ts);
    return fromDateTime(DateTime.utc(dateTime.year, dateTime.month, dateTime.day));
  }

  /// Returns the end of the UTC day containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfDay(1704067200); // 1704153599
  /// ```
  static int endOfDay(int ts) {
    return startOfDay(ts) + _secondsPerDay - 1;
  }

  /// Returns the start of the UTC week containing [ts], with Monday as the first day.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfWeek(1704067200); // Monday 2024-01-01
  /// ```
  static int startOfWeek(int ts) {
    final dateTime = toDateTimeUtc(ts);
    final start = DateTime.utc(dateTime.year, dateTime.month, dateTime.day)
        .subtract(Duration(days: dateTime.weekday - DateTime.monday));
    return fromDateTime(start);
  }

  /// Returns the end of the UTC week containing [ts], Sunday at 23:59:59.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfWeek(1704067200); // 1704671999
  /// ```
  static int endOfWeek(int ts) {
    return startOfWeek(ts) + _secondsPerWeek - 1;
  }

  /// Returns the start of the UTC month containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfMonth(1704153600); // 1704067200
  /// ```
  static int startOfMonth(int ts) {
    final dateTime = toDateTimeUtc(ts);
    return fromDateTime(DateTime.utc(dateTime.year, dateTime.month));
  }

  /// Returns the end of the UTC month containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfMonth(1704067200); // 1706745599
  /// ```
  static int endOfMonth(int ts) {
    final dateTime = toDateTimeUtc(ts);
    return fromDateTime(DateTime.utc(dateTime.year, dateTime.month + 1)) - 1;
  }

  /// Returns the start of the UTC year containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfYear(1704067200); // 1704067200
  /// ```
  static int startOfYear(int ts) {
    final dateTime = toDateTimeUtc(ts);
    return fromDateTime(DateTime.utc(dateTime.year));
  }

  /// Returns the end of the UTC year containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfYear(1704067200); // 1735689599
  /// ```
  static int endOfYear(int ts) {
    final dateTime = toDateTimeUtc(ts);
    return fromDateTime(DateTime.utc(dateTime.year + 1)) - 1;
  }

  /// Returns the start of the UTC quarter containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.startOfQuarter(1704067200); // 1704067200
  /// ```
  static int startOfQuarter(int ts) {
    final dateTime = toDateTimeUtc(ts);
    final month = ((dateTime.month - 1) ~/ 3) * 3 + 1;
    return fromDateTime(DateTime.utc(dateTime.year, month));
  }

  /// Returns the end of the UTC quarter containing [ts].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestamp.endOfQuarter(1704067200); // 1711929599
  /// ```
  static int endOfQuarter(int ts) {
    final start = toDateTimeUtc(startOfQuarter(ts));
    return fromDateTime(DateTime.utc(start.year, start.month + 3)) - 1;
  }
}

(int, String) _humanUnit(int absoluteSeconds) {
  if (absoluteSeconds < _secondsPerMinute) {
    return (absoluteSeconds, 'second');
  }
  if (absoluteSeconds < _secondsPerHour) {
    return (absoluteSeconds ~/ _secondsPerMinute, 'minute');
  }
  if (absoluteSeconds < _secondsPerDay) {
    return (absoluteSeconds ~/ _secondsPerHour, 'hour');
  }
  if (absoluteSeconds < _secondsPerWeek) {
    return (absoluteSeconds ~/ _secondsPerDay, 'day');
  }
  if (absoluteSeconds < 30 * _secondsPerDay) {
    return (absoluteSeconds ~/ _secondsPerWeek, 'week');
  }
  if (absoluteSeconds < 365 * _secondsPerDay) {
    return (absoluteSeconds ~/ (30 * _secondsPerDay), 'month');
  }
  return (absoluteSeconds ~/ (365 * _secondsPerDay), 'year');
}

int _roundTo(int value, int unit) {
  return (value / unit).round() * unit;
}

int _floorDiv(int value, int divisor) {
  final remainder = value % divisor;
  return (value - remainder) ~/ divisor;
}

int _positiveModulo(int value, int divisor) {
  return ((value % divisor) + divisor) % divisor;
}

int _nanosecondsPerUnit(UnixTimestampUnit unit) {
  return switch (unit) {
    UnixTimestampUnit.seconds => 1000000000,
    UnixTimestampUnit.milliseconds => 1000000,
    UnixTimestampUnit.microseconds => 1000,
    UnixTimestampUnit.nanoseconds => 1,
  };
}

String _unitName(UnixTimestampUnit unit) {
  return switch (unit) {
    UnixTimestampUnit.seconds => 'seconds',
    UnixTimestampUnit.milliseconds => 'milliseconds',
    UnixTimestampUnit.microseconds => 'microseconds',
    UnixTimestampUnit.nanoseconds => 'nanoseconds',
  };
}

String _formatDateTime(DateTime dateTime, String pattern) {
  final replacements = <String, String>{
    'EEEE': UnixTimestampUtils.weekdayFull(dateTime.weekday),
    'MMMM': UnixTimestampUtils.monthFull(dateTime.month),
    'yyyy': dateTime.year.toString().padLeft(4, '0'),
    'SSS': UnixTimestampUtils.threeDigits(dateTime.millisecond),
    'MMM': UnixTimestampUtils.monthShort(dateTime.month),
    'MM': UnixTimestampUtils.twoDigits(dateTime.month),
    'dd': UnixTimestampUtils.twoDigits(dateTime.day),
    'HH': UnixTimestampUtils.twoDigits(dateTime.hour),
    'mm': UnixTimestampUtils.twoDigits(dateTime.minute),
    'ss': UnixTimestampUtils.twoDigits(dateTime.second),
    'E': UnixTimestampUtils.weekdayShort(dateTime.weekday),
  };

  var output = pattern;
  for (final entry in replacements.entries) {
    output = output.replaceAll(entry.key, entry.value);
  }
  return output;
}

UnixTimestampUnit? _unitFromName(String name) {
  return switch (name) {
    'seconds' => UnixTimestampUnit.seconds,
    'milliseconds' => UnixTimestampUnit.milliseconds,
    'microseconds' => UnixTimestampUnit.microseconds,
    'nanoseconds' => UnixTimestampUnit.nanoseconds,
    _ => null,
  };
}

UnixTimestampUnit _requireDetectedUnit(int value) {
  final unit = _unitFromName(UnixTimestamp.detectUnit(value));
  if (unit == null) {
    throw ArgumentError.value(value, 'value', 'Unknown timestamp unit');
  }
  return unit;
}

DateTime _parseHttpDate(String value) {
  final trimmed = value.trim();
  final rfc1123 = RegExp(
    r'^(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+'
    r'(\d{2}):(\d{2}):(\d{2})\s+([A-Za-z]{1,3}|[+-]\d{2}:?\d{2})$',
  ).firstMatch(trimmed);

  if (rfc1123 != null) {
    final day = int.parse(rfc1123.group(1)!);
    final month = UnixTimestampUtils.monthFromShort(rfc1123.group(2)!);
    final year = int.parse(rfc1123.group(3)!);
    final hour = int.parse(rfc1123.group(4)!);
    final minute = int.parse(rfc1123.group(5)!);
    final second = int.parse(rfc1123.group(6)!);
    final offset = UnixTimestampUtils.parseOffset(rfc1123.group(7)!);
    return _validUtcDate(year, month, day, hour, minute, second).subtract(offset);
  }

  final rfc850 = RegExp(
    r'^(?:[A-Za-z]+,\s*)?(\d{1,2})-([A-Za-z]{3})-(\d{2,4})\s+'
    r'(\d{2}):(\d{2}):(\d{2})\s+([A-Za-z]{1,3}|[+-]\d{2}:?\d{2})$',
  ).firstMatch(trimmed);

  if (rfc850 != null) {
    final day = int.parse(rfc850.group(1)!);
    final month = UnixTimestampUtils.monthFromShort(rfc850.group(2)!);
    var year = int.parse(rfc850.group(3)!);
    if (year < 100) {
      year += year >= 70 ? 1900 : 2000;
    }
    final hour = int.parse(rfc850.group(4)!);
    final minute = int.parse(rfc850.group(5)!);
    final second = int.parse(rfc850.group(6)!);
    final offset = UnixTimestampUtils.parseOffset(rfc850.group(7)!);
    return _validUtcDate(year, month, day, hour, minute, second).subtract(offset);
  }

  final asctime = RegExp(
    r'^[A-Za-z]{3}\s+([A-Za-z]{3})\s+(\d{1,2})\s+'
    r'(\d{2}):(\d{2}):(\d{2})\s+(\d{4})$',
  ).firstMatch(trimmed);

  if (asctime != null) {
    final month = UnixTimestampUtils.monthFromShort(asctime.group(1)!);
    final day = int.parse(asctime.group(2)!);
    final hour = int.parse(asctime.group(3)!);
    final minute = int.parse(asctime.group(4)!);
    final second = int.parse(asctime.group(5)!);
    final year = int.parse(asctime.group(6)!);
    return _validUtcDate(year, month, day, hour, minute, second);
  }

  throw FormatException('Invalid HTTP date', value);
}

DateTime _validUtcDate(int year, int month, int day, int hour, int minute, int second) {
  final dateTime = DateTime.utc(year, month, day, hour, minute, second);
  if (dateTime.year != year ||
      dateTime.month != month ||
      dateTime.day != day ||
      dateTime.hour != hour ||
      dateTime.minute != minute ||
      dateTime.second != second) {
    throw FormatException('Invalid calendar date');
  }
  return dateTime;
}

DateTime? _parseNumericDateInput(
  String input,
  UnixDateInputFormat format, {
  required bool local,
}) {
  final match = RegExp(
    r'^(\d{1,4})([-/])(\d{1,2})\2(\d{1,4})'
    r'(?:[T\s]+(\d{1,2})(?::(\d{1,2})(?::(\d{1,2})(?:\.\d{1,6})?)?)?)?'
    r'(?:\s*(AM|PM))?$',
    caseSensitive: false,
  ).firstMatch(input);
  if (match == null) {
    return null;
  }

  final first = match.group(1)!;
  final separator = match.group(2)!;
  final secondPart = match.group(3)!;
  final third = match.group(4)!;
  final resolvedFormat = _resolveDateInputFormat(format, separator, first);

  late final int year;
  late final int month;
  late final int day;

  switch (resolvedFormat) {
    case UnixDateInputFormat.ymd:
      year = _normalizeFlexibleYear(int.parse(first));
      month = int.parse(secondPart);
      day = int.parse(third);
    case UnixDateInputFormat.mdy:
      month = int.parse(first);
      day = int.parse(secondPart);
      year = _normalizeFlexibleYear(int.parse(third));
    case UnixDateInputFormat.dmy:
      day = int.parse(first);
      month = int.parse(secondPart);
      year = _normalizeFlexibleYear(int.parse(third));
    case UnixDateInputFormat.auto:
      throw StateError('auto should be resolved before parsing');
  }

  var hour = match.group(5) == null ? 0 : int.parse(match.group(5)!);
  final minute = match.group(6) == null ? 0 : int.parse(match.group(6)!);
  final second = match.group(7) == null ? 0 : int.parse(match.group(7)!);
  final meridiem = match.group(8)?.toUpperCase();

  if (meridiem != null) {
    if (hour < 1 || hour > 12) {
      throw FormatException('12-hour clock hour must be 1 through 12', input);
    }
    if (meridiem == 'PM' && hour != 12) {
      hour += 12;
    }
    if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }
  }

  if (!local) {
    return _validUtcDate(year, month, day, hour, minute, second);
  }

  final dateTime = DateTime(year, month, day, hour, minute, second);
  if (dateTime.year != year ||
      dateTime.month != month ||
      dateTime.day != day ||
      dateTime.hour != hour ||
      dateTime.minute != minute ||
      dateTime.second != second) {
    throw FormatException('Invalid calendar date', input);
  }
  return dateTime;
}

UnixDateInputFormat _resolveDateInputFormat(
  UnixDateInputFormat format,
  String separator,
  String firstPart,
) {
  if (format != UnixDateInputFormat.auto) {
    return format;
  }
  if (firstPart.length == 4) {
    return UnixDateInputFormat.ymd;
  }
  if (separator == '/') {
    return UnixDateInputFormat.mdy;
  }
  return UnixDateInputFormat.dmy;
}

int _normalizeFlexibleYear(int year) {
  if (year < 100) {
    return year >= 70 ? 1900 + year : 2000 + year;
  }
  return year;
}
