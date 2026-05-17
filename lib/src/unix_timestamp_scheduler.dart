import 'dart:math' as math;

import 'unix_timestamp_base.dart';

/// Countdown, expiry, progress, and TTL helpers for Unix timestamps.
final class UnixTimestampScheduler {
  const UnixTimestampScheduler._();

  /// Returns a countdown from now to [targetTs].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.countdown(UnixTimestamp.now() + 90);
  /// ```
  static Map<String, int> countdown(int targetTs) {
    var remaining = math.max(0, targetTs - UnixTimestamp.now());
    final days = remaining ~/ 86400;
    remaining %= 86400;
    final hours = remaining ~/ 3600;
    remaining %= 3600;
    final minutes = remaining ~/ 60;
    remaining %= 60;
    return <String, int>{
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': remaining,
    };
  }

  /// Returns `true` when [ts] is at or before the current Unix second.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.isExpired(UnixTimestamp.now() - 1); // true
  /// ```
  static bool isExpired(int ts) {
    return ts <= UnixTimestamp.now();
  }

  /// Returns the duration until [ts], or `null` if already expired.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.expiresIn(UnixTimestamp.now() + 60);
  /// ```
  static Duration? expiresIn(int ts) {
    if (isExpired(ts)) {
      return null;
    }
    return Duration(seconds: ts - UnixTimestamp.now());
  }

  /// Returns the duration since [ts] expired, or `null` if not expired.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.expiredAgo(UnixTimestamp.now() - 60);
  /// ```
  static Duration? expiredAgo(int ts) {
    if (!isExpired(ts)) {
      return null;
    }
    return Duration(seconds: UnixTimestamp.now() - ts);
  }

  /// Returns how much of `[start, end]` has elapsed as a value from `0.0` to `1.0`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.percentElapsed(UnixTimestamp.now() - 5, UnixTimestamp.now() + 5);
  /// ```
  static double percentElapsed(int start, int end) {
    if (end <= start) {
      return 1;
    }
    final current = UnixTimestamp.now();
    final raw = (current - start) / (end - start);
    return raw.clamp(0, 1).toDouble();
  }

  /// Returns a Unix timestamp [seconds] from now.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.ttlFromNow(3600);
  /// ```
  static int ttlFromNow(int seconds) {
    return UnixTimestamp.now() + seconds;
  }

  /// Returns a Unix timestamp [minutes] from now.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.ttl(15);
  /// ```
  static int ttl(int minutes) {
    return ttlFromNow(minutes * 60);
  }

  /// Returns `true` when a session issued at [issuedAt] is valid for [ttlSeconds].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampScheduler.isSessionValid(UnixTimestamp.now(), 3600); // true
  /// ```
  static bool isSessionValid(int issuedAt, int ttlSeconds) {
    assert(ttlSeconds >= 0, 'ttlSeconds must be non-negative');
    return UnixTimestamp.now() < issuedAt + ttlSeconds;
  }
}
