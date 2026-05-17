import 'unix_timestamp_utils.dart';

/// A fixed-offset timezone supported by the package.
///
/// The package is zero-dependency, so these zones do not include historical
/// timezone database or DST transition rules.
///
/// Example:
/// ```dart
/// const zone = UnixTimeZone(
///   id: 'Asia/Riyadh',
///   name: 'Arabian Standard Time',
///   offset: Duration(hours: 3),
/// );
/// ```
final class UnixTimeZone {
  /// Stable timezone identifier or fixed-offset identifier.
  final String id;

  /// Human-readable timezone name.
  final String name;

  /// Fixed offset from UTC.
  final Duration offset;

  /// Alternative names accepted when resolving this timezone.
  final List<String> aliases;

  /// Creates a fixed-offset timezone.
  ///
  /// Example:
  /// ```dart
  /// const zone = UnixTimeZone(id: 'UTC+03:00', name: 'UTC+03:00', offset: Duration(hours: 3));
  /// ```
  const UnixTimeZone({
    required this.id,
    required this.name,
    required this.offset,
    this.aliases = const <String>[],
  });

  /// Returns the offset in whole minutes.
  ///
  /// Example:
  /// ```dart
  /// const UnixTimeZone(id: 'UTC+03:00', name: 'UTC+03:00', offset: Duration(hours: 3)).offsetMinutes;
  /// ```
  int get offsetMinutes {
    return offset.inMinutes;
  }

  /// Returns the offset formatted as `+HH:mm`.
  ///
  /// Example:
  /// ```dart
  /// const UnixTimeZone(id: 'UTC+03:00', name: 'UTC+03:00', offset: Duration(hours: 3)).offsetString;
  /// ```
  String get offsetString {
    return UnixTimestampUtils.formatOffset(offset);
  }

  /// Returns `true` when [value] matches the id, offset, name, or aliases.
  ///
  /// Example:
  /// ```dart
  /// zone.matches('Asia/Riyadh');
  /// ```
  bool matches(String value) {
    final normalized = _normalizeZoneKey(value);
    return _normalizeZoneKey(id) == normalized ||
        _normalizeZoneKey(name) == normalized ||
        _normalizeZoneKey(offsetString) == normalized ||
        _normalizeZoneKey('UTC$offsetString') == normalized ||
        aliases.any((alias) => _normalizeZoneKey(alias) == normalized);
  }

  /// Converts this timezone to a JSON-friendly map.
  ///
  /// Example:
  /// ```dart
  /// zone.toMap();
  /// ```
  Map<String, Object> toMap() {
    return <String, Object>{
      'id': id,
      'name': name,
      'offset': offsetString,
      'offsetMinutes': offsetMinutes,
      'aliases': aliases,
      'isFixedOffset': true,
    };
  }

  @override
  String toString() {
    return 'UnixTimeZone(id: $id, offset: $offsetString)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UnixTimeZone &&
            other.id == id &&
            other.name == name &&
            other.offset == offset &&
            _listEquals(other.aliases, aliases);
  }

  @override
  int get hashCode {
    return Object.hash(id, name, offset, Object.hashAll(aliases));
  }
}

/// Built-in fixed-offset timezone registry.
final class UnixTimeZoneRegistry {
  const UnixTimeZoneRegistry._();

  /// Common timezone aliases mapped to fixed offsets.
  ///
  /// Example:
  /// ```dart
  /// UnixTimeZoneRegistry.commonZones.any((zone) => zone.id == 'Asia/Riyadh');
  /// ```
  static const List<UnixTimeZone> commonZones = <UnixTimeZone>[
    UnixTimeZone(
      id: 'UTC',
      name: 'Coordinated Universal Time',
      offset: Duration.zero,
      aliases: <String>['GMT', 'Z', 'Etc/UTC', 'Etc/GMT'],
    ),
    UnixTimeZone(
      id: 'Asia/Riyadh',
      name: 'Arabian Standard Time',
      offset: Duration(hours: 3),
      aliases: <String>['KSA', 'Saudi Arabia', 'Riyadh', 'Jeddah', 'Arabia Standard Time', 'AST'],
    ),
    UnixTimeZone(
      id: 'Asia/Kuwait',
      name: 'Arabian Standard Time',
      offset: Duration(hours: 3),
      aliases: <String>['Kuwait'],
    ),
    UnixTimeZone(
      id: 'Asia/Qatar',
      name: 'Arabian Standard Time',
      offset: Duration(hours: 3),
      aliases: <String>['Qatar', 'Doha'],
    ),
    UnixTimeZone(
      id: 'Asia/Bahrain',
      name: 'Arabian Standard Time',
      offset: Duration(hours: 3),
      aliases: <String>['Bahrain', 'Manama'],
    ),
    UnixTimeZone(
      id: 'Asia/Dubai',
      name: 'Gulf Standard Time',
      offset: Duration(hours: 4),
      aliases: <String>['Dubai', 'UAE', 'United Arab Emirates', 'GST'],
    ),
    UnixTimeZone(
      id: 'Asia/Muscat',
      name: 'Gulf Standard Time',
      offset: Duration(hours: 4),
      aliases: <String>['Muscat', 'Oman'],
    ),
    UnixTimeZone(
      id: 'Asia/Baghdad',
      name: 'Arabia Standard Time',
      offset: Duration(hours: 3),
      aliases: <String>['Baghdad', 'Iraq'],
    ),
    UnixTimeZone(
      id: 'Asia/Tehran',
      name: 'Iran Standard Time',
      offset: Duration(hours: 3, minutes: 30),
      aliases: <String>['Tehran', 'Iran'],
    ),
    UnixTimeZone(
      id: 'Asia/Kolkata',
      name: 'India Standard Time',
      offset: Duration(hours: 5, minutes: 30),
      aliases: <String>['India', 'IST', 'Asia/Calcutta'],
    ),
    UnixTimeZone(
      id: 'Asia/Kathmandu',
      name: 'Nepal Time',
      offset: Duration(hours: 5, minutes: 45),
      aliases: <String>['Nepal', 'NPT'],
    ),
    UnixTimeZone(
      id: 'Asia/Singapore',
      name: 'Singapore Time',
      offset: Duration(hours: 8),
      aliases: <String>['Singapore', 'SGT'],
    ),
    UnixTimeZone(
      id: 'Asia/Tokyo',
      name: 'Japan Standard Time',
      offset: Duration(hours: 9),
      aliases: <String>['Tokyo', 'Japan', 'JST'],
    ),
    UnixTimeZone(
      id: 'Australia/Sydney',
      name: 'Australian Eastern Standard Time',
      offset: Duration(hours: 10),
      aliases: <String>['Sydney', 'AEST'],
    ),
    UnixTimeZone(
      id: 'Pacific/Auckland',
      name: 'New Zealand Standard Time',
      offset: Duration(hours: 12),
      aliases: <String>['Auckland', 'NZST'],
    ),
    UnixTimeZone(
      id: 'Europe/London',
      name: 'Greenwich Mean Time',
      offset: Duration.zero,
      aliases: <String>['London', 'GMT'],
    ),
    UnixTimeZone(
      id: 'Europe/Paris',
      name: 'Central European Time',
      offset: Duration(hours: 1),
      aliases: <String>['Paris', 'CET'],
    ),
    UnixTimeZone(
      id: 'Europe/Berlin',
      name: 'Central European Time',
      offset: Duration(hours: 1),
      aliases: <String>['Berlin', 'CET'],
    ),
    UnixTimeZone(
      id: 'Africa/Cairo',
      name: 'Eastern European Time',
      offset: Duration(hours: 2),
      aliases: <String>['Cairo', 'Egypt', 'EET'],
    ),
    UnixTimeZone(
      id: 'Africa/Johannesburg',
      name: 'South Africa Standard Time',
      offset: Duration(hours: 2),
      aliases: <String>['Johannesburg', 'South Africa', 'SAST'],
    ),
    UnixTimeZone(
      id: 'America/New_York',
      name: 'Eastern Standard Time',
      offset: Duration(hours: -5),
      aliases: <String>['New York', 'EST'],
    ),
    UnixTimeZone(
      id: 'America/Chicago',
      name: 'Central Standard Time',
      offset: Duration(hours: -6),
      aliases: <String>['Chicago', 'CST'],
    ),
    UnixTimeZone(
      id: 'America/Denver',
      name: 'Mountain Standard Time',
      offset: Duration(hours: -7),
      aliases: <String>['Denver', 'MST'],
    ),
    UnixTimeZone(
      id: 'America/Los_Angeles',
      name: 'Pacific Standard Time',
      offset: Duration(hours: -8),
      aliases: <String>['Los Angeles', 'PST'],
    ),
    UnixTimeZone(
      id: 'America/Sao_Paulo',
      name: 'Brasilia Time',
      offset: Duration(hours: -3),
      aliases: <String>['Sao Paulo', 'São Paulo', 'Brazil', 'BRT'],
    ),
  ];

  /// Returns fixed UTC offset zones from `UTC-12:00` through `UTC+14:00`.
  ///
  /// Example:
  /// ```dart
  /// UnixTimeZoneRegistry.fixedOffsetZones().first.id; // 'UTC-12:00'
  /// ```
  static List<UnixTimeZone> fixedOffsetZones({int stepMinutes = 15}) {
    if (stepMinutes <= 0) {
      throw RangeError.value(stepMinutes, 'stepMinutes', 'must be greater than zero');
    }
    final zones = <UnixTimeZone>[];
    for (var minutes = -12 * 60; minutes <= 14 * 60; minutes += stepMinutes) {
      final offset = Duration(minutes: minutes);
      final offsetString = UnixTimestampUtils.formatOffset(offset);
      final id = minutes == 0 ? 'UTC' : 'UTC$offsetString';
      zones.add(
        UnixTimeZone(
          id: id,
          name: id,
          offset: offset,
          aliases: minutes == 0 ? const <String>['GMT', 'Z'] : <String>[offsetString],
        ),
      );
    }
    return List<UnixTimeZone>.unmodifiable(zones);
  }

  /// Finds a supported timezone by id, alias, or offset string.
  ///
  /// Example:
  /// ```dart
  /// UnixTimeZoneRegistry.find('Asia/Riyadh')?.offset.inHours; // 3
  /// ```
  static UnixTimeZone? find(String value) {
    final fixed = _fixedOffsetFromInput(value);
    if (fixed != null) {
      return fixed;
    }
    for (final zone in commonZones) {
      if (zone.matches(value)) {
        return zone;
      }
    }
    return null;
  }
}

UnixTimeZone? _fixedOffsetFromInput(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final upper = trimmed.toUpperCase().replaceAll(' ', '');
  if (upper == 'UTC' || upper == 'GMT' || upper == 'Z') {
    return const UnixTimeZone(
      id: 'UTC',
      name: 'Coordinated Universal Time',
      offset: Duration.zero,
      aliases: <String>['GMT', 'Z', 'Etc/UTC', 'Etc/GMT'],
    );
  }

  var offsetInput = trimmed;
  final prefixed = RegExp(r'^(?:UTC|GMT)([+-]\d{1,2}:?\d{0,2})$').firstMatch(upper);
  if (prefixed != null) {
    offsetInput = prefixed.group(1)!;
  }

  final normalizedOffset = _normalizeOffsetInput(offsetInput);
  if (normalizedOffset == null) {
    return null;
  }

  final offset = UnixTimestampUtils.parseOffset(normalizedOffset);
  if (offset.inMinutes < -12 * 60 || offset.inMinutes > 14 * 60) {
    throw ArgumentError.value(value, 'value', 'UTC offset must be between -12:00 and +14:00');
  }
  final offsetString = UnixTimestampUtils.formatOffset(offset);
  final id = offset == Duration.zero ? 'UTC' : 'UTC$offsetString';
  return UnixTimeZone(
    id: id,
    name: id,
    offset: offset,
    aliases: <String>[offsetString],
  );
}

String? _normalizeOffsetInput(String value) {
  final compact = value.trim().toUpperCase().replaceAll(' ', '');
  final match = RegExp(r'^([+-])(\d{1,2})(?::?(\d{2}))?$').firstMatch(compact);
  if (match == null) {
    return null;
  }
  final sign = match.group(1)!;
  final hours = int.parse(match.group(2)!);
  final minutes = match.group(3) == null ? 0 : int.parse(match.group(3)!);
  if (hours > 14 || minutes >= 60) {
    throw FormatException('Invalid UTC offset', value);
  }
  return '$sign${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
}

String _normalizeZoneKey(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '').replaceAll('etc/', '');
}

bool _listEquals(List<String> first, List<String> second) {
  if (first.length != second.length) {
    return false;
  }
  for (var i = 0; i < first.length; i += 1) {
    if (first[i] != second[i]) {
      return false;
    }
  }
  return true;
}
