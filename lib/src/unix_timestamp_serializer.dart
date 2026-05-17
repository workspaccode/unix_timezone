import 'unix_timestamp_base.dart';

/// JSON, Firestore-like, Hive-like, and Protobuf-like timestamp serializers.
final class UnixTimestampSerializer {
  const UnixTimestampSerializer._();

  /// Converts [ts] to a JSON-friendly map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.toJson(1704067200);
  /// ```
  static Map<String, dynamic> toJson(int ts) {
    return <String, dynamic>{
      'timestamp': ts,
      'iso': UnixTimestamp.toIso8601(ts),
      'ms': ts * 1000,
    };
  }

  /// Reads a Unix timestamp from a JSON-like [json] map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.fromJson({'timestamp': 1704067200});
  /// ```
  static int fromJson(Map<dynamic, dynamic> json) {
    final timestamp = json['timestamp'];
    if (timestamp != null) {
      return UnixTimestamp.normalizeToSeconds(_readInt(timestamp, 'timestamp'));
    }

    final seconds = json['seconds'];
    if (seconds != null) {
      return UnixTimestamp.normalizeToSeconds(_readInt(seconds, 'seconds'));
    }

    final milliseconds = json['ms'] ?? json['milliseconds'];
    if (milliseconds != null) {
      return UnixTimestamp.normalizeToSeconds(_readInt(milliseconds, 'ms'));
    }

    final iso = json['iso'];
    if (iso is String) {
      return UnixTimestamp.fromIso8601(iso);
    }

    throw FormatException(
      'JSON timestamp map must contain timestamp, seconds, ms, milliseconds, or iso',
      json,
    );
  }

  /// Converts [ts] to a Firestore `Timestamp`-shaped map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.toFirestoreTs(1704067200);
  /// ```
  static Map<String, int> toFirestoreTs(int ts) {
    return <String, int>{
      'seconds': ts,
      'nanoseconds': 0,
    };
  }

  /// Reads a Unix timestamp from a Firestore `Timestamp`-shaped [timestamp] map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.fromFirestoreTs({'seconds': 1704067200});
  /// ```
  static int fromFirestoreTs(Map<dynamic, dynamic> timestamp) {
    return _readInt(timestamp['seconds'], 'seconds');
  }

  /// Converts [ts] to the integer value typically stored by Hive.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.toHive(1704067200);
  /// ```
  static int toHive(int ts) {
    return ts;
  }

  /// Reads a Unix timestamp from a Hive-like [value].
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.fromHive(1704067200000); // 1704067200
  /// ```
  static int fromHive(dynamic value) {
    if (value is int) {
      return UnixTimestamp.normalizeToSeconds(value);
    }
    if (value is DateTime) {
      return UnixTimestamp.fromDateTime(value);
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return UnixTimestamp.normalizeToSeconds(parsed);
      }
      return UnixTimestamp.fromIso8601(value);
    }
    throw FormatException('Unsupported Hive timestamp value', value);
  }

  /// Converts [ts] to a Protobuf `Timestamp`-shaped map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.toProto(1704067200);
  /// ```
  static Map<String, int> toProto(int ts) {
    return <String, int>{
      'seconds': ts,
      'nanos': 0,
    };
  }

  /// Reads a Unix timestamp from a Protobuf `Timestamp`-shaped [timestamp] map.
  ///
  /// Example:
  /// ```dart
  /// UnixTimestampSerializer.fromProto({'seconds': 1704067200});
  /// ```
  static int fromProto(Map<dynamic, dynamic> timestamp) {
    return _readInt(timestamp['seconds'], 'seconds');
  }

  static int _readInt(dynamic value, String name) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Expected integer $name', value);
  }
}
