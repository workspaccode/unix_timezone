import 'package:test/test.dart';
import 'package:unix_timestamp/unix_timestamp.dart';

const knownTs = 1704067200; // 2024-01-01 00:00:00 UTC
const sampleTs = 1779000216; // 2026-05-17 06:43:36 UTC

void main() {
  group('GET', () {
    test('returns current timestamps in expected units', () {
      final before = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      final now = UnixTimestamp.now();
      final after = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

      expect(now, inInclusiveRange(before, after));
      expect(UnixTimestamp.nowMs(), greaterThan(now * 1000 - 1000));
      expect(UnixTimestamp.nowUs(), greaterThan(now * 1000000 - 1000000));
      expect(UnixTimestamp.nowNano(), greaterThan(now * 1000000000 - 1000000000));
      expect(UnixTimestamp.epoch(), 0);
    });

    test('returns current timezone details', () {
      final zone = UnixTimestamp.currentTimeZone();
      final currentZone = UnixTimestamp.currentUnixTimeZone();
      final availableZones = UnixTimestamp.availableTimeZones();
      final availableNames = UnixTimestamp.availableTimeZoneNames();
      final riyadh = UnixTimestamp.requireTimeZone('Asia/Riyadh');

      expect(UnixTimestamp.currentTimeZoneName(), isNotEmpty);
      expect(UnixTimestamp.currentTimeZoneOffset(), isA<Duration>());
      expect(UnixTimestamp.currentTimeZoneOffsetString(), matches(RegExp(r'^[+-]\d{2}:\d{2}$')));
      expect(zone['name'], isA<String>());
      expect(zone['offsetMinutes'], isA<int>());
      expect(currentZone.offset, UnixTimestamp.currentTimeZoneOffset());
      expect(availableZones, isNotEmpty);
      expect(availableNames, contains('Asia/Riyadh'));
      expect(UnixTimestamp.findTimeZone('Jeddah'), riyadh);
      expect(UnixTimestamp.findTimeZone('+03:00')!.id, 'UTC+03:00');
      expect(UnixTimestamp.isTimeZoneAvailable('Asia/Riyadh'), isTrue);
      expect(UnixTimestamp.timeZoneOffset('Asia/Riyadh'), const Duration(hours: 3));
      expect(UnixTimestamp.timeZoneOffsetString('Asia/Riyadh'), '+03:00');
      expect(UnixTimestamp.getTimeZone('Asia/Riyadh'), containsPair('offset', '+03:00'));
      expect(riyadh.toMap(), containsPair('offsetMinutes', 180));
    });
  });

  group('CONVERT', () {
    test('converts between timestamps and DateTime', () {
      final utc = UnixTimestamp.toDateTimeUtc(knownTs);

      expect(utc, DateTime.utc(2024));
      expect(UnixTimestamp.toDateTimeLocal(knownTs).toUtc(), DateTime.utc(2024));
      expect(UnixTimestamp.toDateTimeOffset(knownTs, const Duration(hours: 3)).hour, 3);
      expect(UnixTimestamp.toDateTimeCurrentZone(knownTs).toUtc(), DateTime.utc(2024));
      expect(UnixTimestamp.fromDateTime(DateTime.utc(2024)), knownTs);
      expect(UnixTimestamp.fromDateTimeMs(DateTime.utc(2024)), 1704067200000);
      expect(UnixTimestamp.fromDateTimeUs(DateTime.utc(2024)), 1704067200000000);
      expect(UnixTimestamp.fromDateTimeNano(DateTime.utc(2024)), 1704067200000000000);
      expect(UnixTimestamp.msToDateTimeUtc(1704067200000), DateTime.utc(2024));
      expect(UnixTimestamp.msToDateTimeLocal(1704067200000).toUtc(), DateTime.utc(2024));
      expect(UnixTimestamp.usToDateTimeUtc(1704067200000000), DateTime.utc(2024));
      expect(UnixTimestamp.usToDateTimeLocal(1704067200000000).toUtc(), DateTime.utc(2024));
      expect(UnixTimestamp.nanoToDateTimeUtc(1704067200000000000), DateTime.utc(2024));
      expect(UnixTimestamp.nanoToDateTimeLocal(1704067200000000000).toUtc(), DateTime.utc(2024));
    });

    test('converts ISO, HTTP date, and date-only strings', () {
      expect(UnixTimestamp.fromIso8601('2024-01-01T00:00:00.000Z'), knownTs);
      expect(UnixTimestamp.toIso8601(knownTs), '2024-01-01T00:00:00.000Z');
      expect(UnixTimestamp.toHttpDate(knownTs), 'Mon, 01 Jan 2024 00:00:00 GMT');
      expect(UnixTimestamp.fromHttpDate('Mon, 01 Jan 2024 00:00:00 GMT'), knownTs);
      expect(UnixTimestamp.fromHttpDate('Mon, 01 Jan 2024 03:00:00 +0300'), knownTs);
      expect(UnixTimestamp.fromDateString('2024-01-01'), knownTs);
    });

    test('converts the 1779000216 sample timestamp correctly', () {
      expect(UnixTimestamp.toDateTimeUtc(sampleTs), DateTime.utc(2026, 5, 17, 6, 43, 36));
      expect(
        UnixTimestamp.toDateTimeOffset(sampleTs, const Duration(hours: 3)),
        DateTime.utc(2026, 5, 17, 9, 43, 36),
      );
      expect(UnixTimestamp.toDateTimeZone(sampleTs, 'Asia/Riyadh'),
          DateTime.utc(2026, 5, 17, 9, 43, 36));
      expect(UnixTimestamp.formatInTimeZone(sampleTs, 'yyyy-MM-dd HH:mm:ss', 'Asia/Riyadh'),
          '2026-05-17 09:43:36');
      expect(UnixTimestamp.fromDateTime(DateTime.utc(2026, 5, 17, 6, 43, 36)), sampleTs);
      expect(UnixTimestamp.fromIso8601('2026-05-17T06:43:36Z'), sampleTs);
      expect(UnixTimestamp.fromDateString('2026-05-17'), 1778976000);
    });
  });

  group('EPOCH TOOLS', () {
    test('converts units and returns epoch converter info', () {
      expect(
        UnixTimestamp.convertUnit(
          sampleTs,
          from: UnixTimestampUnit.seconds,
          to: UnixTimestampUnit.milliseconds,
        ),
        1779000216000,
      );
      expect(
        UnixTimestamp.convertUnit(
          1779000216000,
          to: UnixTimestampUnit.microseconds,
        ),
        1779000216000000,
      );
      expect(
        UnixTimestamp.convertUnit(
          1779000216000000000,
          from: UnixTimestampUnit.nanoseconds,
          to: UnixTimestampUnit.seconds,
        ),
        sampleTs,
      );
      expect(
        UnixTimestamp.convertUnit(1779000216000, to: UnixTimestampUnit.seconds),
        sampleTs,
      );
      expect(
        UnixTimestamp.fromDateTimeUnit(
          DateTime.utc(2026, 5, 17, 6, 43, 36),
          UnixTimestampUnit.milliseconds,
        ),
        1779000216000,
      );
      expect(UnixTimestamp.toDateTimeUnit(1779000216000), DateTime.utc(2026, 5, 17, 6, 43, 36));
      expect(
        UnixTimestamp.toDateTimeUnit(
          1779000216000000000,
          unit: UnixTimestampUnit.nanoseconds,
        ),
        DateTime.utc(2026, 5, 17, 6, 43, 36),
      );
      expect(
        UnixTimestamp.nowAs(UnixTimestampUnit.milliseconds),
        greaterThan(UnixTimestamp.now() * 1000 - 1000),
      );
      expect(
        UnixTimestamp.startOfTodayAs(UnixTimestampUnit.milliseconds),
        UnixTimestamp.startOfDay(UnixTimestamp.now()) * 1000,
      );
      expect(
        UnixTimestamp.endOfTodayAs(UnixTimestampUnit.microseconds),
        UnixTimestamp.endOfDay(UnixTimestamp.now()) * 1000000,
      );

      final info = UnixTimestamp.epochInfo(1779000216000);
      expect(info['input'], 1779000216000);
      expect(info['unit'], 'milliseconds');
      expect(info['seconds'], sampleTs);
      expect(info['milliseconds'], 1779000216000);
      expect(info['microseconds'], 1779000216000000);
      expect(info['nanoseconds'], 1779000216000000000);
      expect(info['utc'], DateTime.utc(2026, 5, 17, 6, 43, 36));
      expect(info['iso'], '2026-05-17T06:43:36.000Z');
      expect(info['httpDate'], 'Sun, 17 May 2026 06:43:36 GMT');
      expect(info['date'], '2026-05-17');
      expect(info['time'], '06:43:36');
      expect(info['dateTime'], '2026-05-17 06:43:36');
      expect(info['timezone'], isA<Map<String, Object>>());
      expect(info['isValid'], isTrue);

      final nanoInfo = UnixTimestamp.epochInfo(
        1779000216000000000,
        unit: UnixTimestampUnit.nanoseconds,
      );
      expect(nanoInfo['unit'], 'nanoseconds');
      expect(nanoInfo['seconds'], sampleTs);

      expect(UnixTimestamp.fromDateInput('1779000216000'), sampleTs);
      expect(UnixTimestamp.fromDateInput('2026-05-17T06:43:36Z'), sampleTs);
      expect(UnixTimestamp.fromDateInput('2026-05-17 06:43:36'), sampleTs);
      expect(
        UnixTimestamp.fromDateInput('05/17/2026 06:43:36', format: UnixDateInputFormat.mdy),
        sampleTs,
      );
      expect(
        UnixTimestamp.fromDateInput('17-05-2026 06:43:36', format: UnixDateInputFormat.dmy),
        sampleTs,
      );
      expect(
        UnixTimestamp.fromDateInput('Sun, 17 May 2026 06:43:36 GMT'),
        sampleTs,
      );

      expect(
        UnixTimestamp.batchNormalizeToSeconds(<int>[sampleTs, 1779000216000]),
        <int>[sampleTs, sampleTs],
      );
      expect(
        UnixTimestamp.batchEpochInfo(<int>[sampleTs, 1779000216000])
            .map((info) => info['seconds'])
            .toList(),
        <Object>[sampleTs, sampleTs],
      );
      expect(
        UnixTimestamp.secondsToDurationBreakdown(
            31557600 + 2629743 + 604800 + 86400 + 3600 + 60 + 1),
        <String, int>{
          'years': 1,
          'months': 1,
          'weeks': 1,
          'days': 1,
          'hours': 1,
          'minutes': 1,
          'seconds': 1,
        },
      );
      expect(UnixTimestamp.toHex(sampleTs), '0x6a096398');
      expect(UnixTimestamp.toHex(sampleTs, prefix: false), '6a096398');
      expect(UnixTimestamp.fromHex('0x6a096398'), sampleTs);
      expect(UnixTimestamp.maxInt32Timestamp(), 2147483647);
      expect(UnixTimestamp.year2038LimitUtc(), DateTime.utc(2038, 1, 19, 3, 14, 7));
      expect(UnixTimestamp.isYear2038Safe(sampleTs), isTrue);
      expect(UnixTimestamp.isYear2038Safe(2147483648000), isFalse);
    });
  });

  group('FORMAT', () {
    test('formats with tokens and presets', () {
      expect(
        UnixTimestamp.format(knownTs, 'yyyy-MM-dd HH:mm:ss.SSS E EEEE'),
        '2024-01-01 00:00:00.000 Mon Monday',
      );
      expect(UnixTimestamp.format(sampleTs, 'EEEE, MMM dd yyyy'), 'Sunday, May 17 2026');
      expect(UnixTimestamp.format(sampleTs, 'EEEE, MMMM dd yyyy'), 'Sunday, May 17 2026');
      expect(UnixTimestamp.toDate(sampleTs), '2026-05-17');
      expect(UnixTimestamp.toTime(sampleTs), '06:43:36');
      expect(UnixTimestamp.toDateTimeString(sampleTs), '2026-05-17 06:43:36');
      expect(UnixTimestamp.toIso8601(sampleTs), '2026-05-17T06:43:36.000Z');
      expect(UnixTimestamp.toSlug(sampleTs), '20260517-064336');
      expect(UnixTimestamp.toLogFormat(sampleTs), '[2026-05-17 06:43:36]');
      expect(UnixTimestamp.toDate(knownTs), '2024-01-01');
      expect(UnixTimestamp.toTime(knownTs), '00:00:00');
      expect(UnixTimestamp.toDateTimeString(knownTs), '2024-01-01 00:00:00');
      expect(UnixTimestamp.toDateTimeMs(knownTs), '2024-01-01 00:00:00.000');
      expect(UnixTimestamp.toSlug(knownTs), '20240101-000000');
      expect(UnixTimestamp.toLogFormat(knownTs), '[2024-01-01 00:00:00]');
    });
  });

  group('HUMANIZE', () {
    test('humanizes relative timestamps', () {
      expect(UnixTimestamp.humanizeFrom(knownTs, knownTs), 'just now');
      expect(UnixTimestamp.humanizeFrom(knownTs - 60, knownTs), '1 minute ago');
      expect(UnixTimestamp.humanizeFrom(knownTs + 2 * 86400, knownTs), 'in 2 days');
      expect(UnixTimestamp.humanizeFrom(knownTs - 86400, knownTs), 'yesterday');
      expect(UnixTimestamp.humanizeFrom(knownTs - 7 * 86400, knownTs), 'last week');
      expect(UnixTimestamp.humanize(UnixTimestamp.now()), 'just now');
      expect(UnixTimestamp.humanizeShort(UnixTimestamp.now() - 180), '3m');
    });
  });

  group('ARITHMETIC', () {
    test('adds, subtracts, and rounds timestamps', () {
      expect(UnixTimestamp.addSeconds(knownTs, 1), knownTs + 1);
      expect(UnixTimestamp.addMinutes(knownTs, 1), knownTs + 60);
      expect(UnixTimestamp.addHours(knownTs, 1), knownTs + 3600);
      expect(UnixTimestamp.addDays(knownTs, 1), knownTs + 86400);
      expect(UnixTimestamp.addWeeks(knownTs, 1), knownTs + 604800);
      expect(
        UnixTimestamp.addMonths(UnixTimestamp.fromDateTime(DateTime.utc(2024, 1, 31)), 1),
        UnixTimestamp.fromDateTime(DateTime.utc(2024, 2, 29)),
      );
      expect(
        UnixTimestamp.addYears(UnixTimestamp.fromDateTime(DateTime.utc(2024, 2, 29)), 1),
        UnixTimestamp.fromDateTime(DateTime.utc(2025, 2, 28)),
      );
      expect(UnixTimestamp.subtractSeconds(knownTs, 1), knownTs - 1);
      expect(UnixTimestamp.subtractMinutes(knownTs, 1), knownTs - 60);
      expect(UnixTimestamp.subtractHours(knownTs, 1), knownTs - 3600);
      expect(UnixTimestamp.subtractDays(knownTs, 1), knownTs - 86400);
      expect(UnixTimestamp.roundToMinute(knownTs + 31), knownTs + 60);
      expect(UnixTimestamp.roundToHour(knownTs + 1800), knownTs + 3600);
      expect(UnixTimestamp.roundToDay(knownTs + 43200), knownTs + 86400);
      expect(UnixTimestamp.floorToHour(knownTs + 3661), knownTs + 3600);
      expect(UnixTimestamp.ceilToHour(knownTs + 1), knownTs + 3600);
    });
  });

  group('DIFF', () {
    test('calculates differences', () {
      final later = knownTs + 2 * 86400 + 3 * 3600 + 45 * 60 + 10;

      expect(UnixTimestamp.diffSeconds(knownTs + 10, knownTs), 10);
      expect(UnixTimestamp.diffMinutes(knownTs + 120, knownTs), 2);
      expect(UnixTimestamp.diffHours(knownTs + 7200, knownTs), 2);
      expect(UnixTimestamp.diffDays(knownTs + 172800, knownTs), 2);
      expect(UnixTimestamp.diffWeeks(knownTs + 1209600, knownTs), 2);
      expect(UnixTimestamp.diffMonths(knownTs + 60 * 86400, knownTs), 2);
      expect(UnixTimestamp.diffYears(knownTs + 365 * 86400, knownTs), 1);
      expect(UnixTimestamp.diffBreakdown(later, knownTs), <String, int>{
        'days': 2,
        'hours': 3,
        'minutes': 45,
        'seconds': 10,
      });
    });
  });

  group('COMPARE', () {
    test('checks timestamp relationships', () {
      expect(UnixTimestamp.isBefore(1, 2), isTrue);
      expect(UnixTimestamp.isAfter(2, 1), isTrue);
      expect(UnixTimestamp.isSame(knownTs, knownTs), isTrue);
      expect(UnixTimestamp.isPast(UnixTimestamp.now() - 10), isTrue);
      expect(UnixTimestamp.isFuture(UnixTimestamp.now() + 10), isTrue);
      expect(UnixTimestamp.isToday(UnixTimestamp.now()), isTrue);
      expect(UnixTimestamp.isYesterday(UnixTimestamp.now() - 86400), isTrue);
      expect(UnixTimestamp.isTomorrow(UnixTimestamp.now() + 86400), isTrue);
      expect(UnixTimestamp.isThisWeek(UnixTimestamp.now()), isTrue);
      expect(UnixTimestamp.isThisMonth(UnixTimestamp.now()), isTrue);
      expect(UnixTimestamp.isThisYear(UnixTimestamp.now()), isTrue);
      expect(UnixTimestamp.isWeekend(1704499200), isTrue);
      expect(UnixTimestamp.isWeekday(knownTs), isTrue);
      expect(UnixTimestamp.isRecent(UnixTimestamp.now(), withinSeconds: 1), isTrue);
      expect(UnixTimestamp.isSameDay(knownTs, knownTs + 3600), isTrue);
      expect(UnixTimestamp.isSameMonth(knownTs, knownTs + 20 * 86400), isTrue);
      expect(UnixTimestamp.isSameYear(knownTs, knownTs + 300 * 86400), isTrue);
      expect(UnixTimestamp.isBetween(knownTs, knownTs - 1, knownTs + 1), isTrue);
      expect(UnixTimestamp.isBetween(knownTs, knownTs + 1, knownTs - 1), isTrue);
    });
  });

  group('VALIDATE', () {
    test('validates, detects, and normalizes units', () {
      expect(UnixTimestamp.isValidSeconds(knownTs), isTrue);
      expect(UnixTimestamp.isValidSeconds(-1), isFalse);
      expect(UnixTimestamp.isValidMs(1704067200000), isTrue);
      expect(UnixTimestamp.isValidUs(1704067200000000), isTrue);
      expect(UnixTimestamp.isValidNs(1704067200000000000), isTrue);
      expect(UnixTimestamp.detectUnit(knownTs), 'seconds');
      expect(UnixTimestamp.detectUnit(1704067200000), 'milliseconds');
      expect(UnixTimestamp.detectUnit(1704067200000000), 'microseconds');
      expect(UnixTimestamp.detectUnit(1704067200000000000), 'nanoseconds');
      expect(UnixTimestamp.detectUnit(9223372036854775807), 'unknown');
      expect(UnixTimestamp.normalizeToSeconds(1704067200000), knownTs);
      expect(UnixTimestamp.normalizeToSeconds(1704067200000000), knownTs);
      expect(UnixTimestamp.normalizeToSeconds(1704067200000000000), knownTs);
      expect(UnixTimestamp.normalizeToMilliseconds(knownTs), 1704067200000);
      expect(UnixTimestamp.normalizeToMicroseconds(knownTs), 1704067200000000);
      expect(UnixTimestamp.normalizeToNanoseconds(knownTs), 1704067200000000000);
      expect(UnixTimestamp.isLeapYear(knownTs), isTrue);
      expect(UnixTimestamp.isDST(knownTs), isA<bool>());
    });
  });

  group('PERIODS', () {
    test('returns UTC boundaries', () {
      expect(UnixTimestamp.startOfMinute(knownTs + 30), knownTs);
      expect(UnixTimestamp.endOfMinute(knownTs), knownTs + 59);
      expect(UnixTimestamp.startOfHour(knownTs + 30), knownTs);
      expect(UnixTimestamp.endOfHour(knownTs), knownTs + 3599);
      expect(UnixTimestamp.startOfDay(knownTs + 3600), knownTs);
      expect(UnixTimestamp.endOfDay(knownTs), 1704153599);
      expect(UnixTimestamp.startOfWeek(knownTs), knownTs);
      expect(UnixTimestamp.endOfWeek(knownTs), 1704671999);
      expect(UnixTimestamp.startOfMonth(knownTs), knownTs);
      expect(UnixTimestamp.endOfMonth(knownTs), 1706745599);
      expect(UnixTimestamp.startOfYear(knownTs), knownTs);
      expect(UnixTimestamp.endOfYear(knownTs), 1735689599);
      expect(UnixTimestamp.startOfQuarter(knownTs), knownTs);
      expect(UnixTimestamp.endOfQuarter(knownTs), 1711929599);
    });
  });

  group('RANGE', () {
    test('constructs and manipulates ranges', () {
      const range = UnixTimestampRange(knownTs, knownTs + 100);
      const other = UnixTimestampRange(knownTs + 50, knownTs + 200);

      expect(range.contains(knownTs + 50), isTrue);
      expect(UnixTimestampRange.today().containsNow, isTrue);
      expect(UnixTimestampRange.thisWeek().containsNow, isTrue);
      expect(UnixTimestampRange.thisMonth().containsNow, isTrue);
      expect(UnixTimestampRange.thisYear().containsNow, isTrue);
      expect(UnixTimestampRange.thisQuarter().containsNow, isTrue);
      expect(UnixTimestampRange.lastNDays(2).containsNow, isTrue);
      expect(UnixTimestampRange.nextNDays(2).containsNow, isTrue);
      expect(UnixTimestampRange.lastNHours(2).containsNow, isTrue);
      expect(
        UnixTimestampRange.between(DateTime.utc(2024), DateTime.utc(2024, 1, 2)),
        UnixTimestampRange(knownTs, knownTs + 86400),
      );
      expect(range.duration, const Duration(seconds: 100));
      expect(range.totalSeconds, 100);
      expect(range.totalMinutes, 1);
      expect(range.totalHours, 0);
      expect(range.totalDays, 0);
      expect(range.overlap(other), UnixTimestampRange(knownTs + 50, knownTs + 100));
      expect(range.merge(other), UnixTimestampRange(knownTs, knownTs + 200));
      expect(const UnixTimestampRange(0, 172799).splitByDays(1), <UnixTimestampRange>[
        const UnixTimestampRange(0, 86399),
        const UnixTimestampRange(86400, 172799),
      ]);
      expect(const UnixTimestampRange(0, 7199).splitByHours(1), <UnixTimestampRange>[
        const UnixTimestampRange(0, 3599),
        const UnixTimestampRange(3600, 7199),
      ]);
      expect(const UnixTimestampRange(0, 9).splitInto(3), <UnixTimestampRange>[
        const UnixTimestampRange(0, 3),
        const UnixTimestampRange(4, 6),
        const UnixTimestampRange(7, 9),
      ]);
      expect(const UnixTimestampRange(0, 10).toList(5), <int>[0, 5, 10]);
      expect(range.toMap(), <String, int>{'start': knownTs, 'end': knownTs + 100});
      expect(range.toString(), 'UnixTimestampRange(start: $knownTs, end: ${knownTs + 100})');
      expect(range, const UnixTimestampRange(knownTs, knownTs + 100));
      expect(range.hashCode, const UnixTimestampRange(knownTs, knownTs + 100).hashCode);
    });
  });

  group('SCHEDULER', () {
    test('handles countdowns, expiry, progress, and TTLs', () {
      final current = UnixTimestamp.now();
      final countdown = UnixTimestampScheduler.countdown(current + 90);
      final countdownSeconds = countdown['days']! * 86400 +
          countdown['hours']! * 3600 +
          countdown['minutes']! * 60 +
          countdown['seconds']!;

      expect(countdownSeconds, inInclusiveRange(89, 90));
      expect(UnixTimestampScheduler.isExpired(current - 1), isTrue);
      expect(UnixTimestampScheduler.expiresIn(current + 60), isA<Duration>());
      expect(UnixTimestampScheduler.expiredAgo(current - 60), isA<Duration>());
      expect(UnixTimestampScheduler.percentElapsed(current - 10, current + 10),
          inInclusiveRange(0.4, 0.6));
      expect(UnixTimestampScheduler.ttlFromNow(60), greaterThanOrEqualTo(current + 59));
      expect(UnixTimestampScheduler.ttl(1), greaterThanOrEqualTo(current + 59));
      expect(UnixTimestampScheduler.isSessionValid(current, 60), isTrue);
    });
  });

  group('SERIALIZATION', () {
    test('serializes and deserializes timestamp shapes', () {
      expect(UnixTimestampSerializer.toJson(knownTs), <String, dynamic>{
        'timestamp': knownTs,
        'iso': '2024-01-01T00:00:00.000Z',
        'ms': 1704067200000,
      });
      expect(UnixTimestampSerializer.fromJson(<String, dynamic>{'timestamp': knownTs}), knownTs);
      expect(UnixTimestampSerializer.fromJson(<String, dynamic>{'seconds': knownTs}), knownTs);
      expect(UnixTimestampSerializer.fromJson(<String, dynamic>{'ms': 1704067200000}), knownTs);
      expect(
        UnixTimestampSerializer.fromJson(<String, dynamic>{'milliseconds': 1704067200000}),
        knownTs,
      );
      expect(
        UnixTimestampSerializer.fromJson(<String, dynamic>{'iso': '2024-01-01T00:00:00.000Z'}),
        knownTs,
      );
      expect(UnixTimestampSerializer.toFirestoreTs(knownTs), <String, int>{
        'seconds': knownTs,
        'nanoseconds': 0,
      });
      expect(UnixTimestampSerializer.fromFirestoreTs(<String, int>{'seconds': knownTs}), knownTs);
      expect(UnixTimestampSerializer.toHive(knownTs), knownTs);
      expect(UnixTimestampSerializer.fromHive(1704067200000), knownTs);
      expect(UnixTimestampSerializer.fromHive(DateTime.utc(2024)), knownTs);
      expect(UnixTimestampSerializer.fromHive('2024-01-01T00:00:00.000Z'), knownTs);
      expect(UnixTimestampSerializer.toProto(knownTs), <String, int>{
        'seconds': knownTs,
        'nanos': 0,
      });
      expect(UnixTimestampSerializer.fromProto(<String, int>{'seconds': knownTs}), knownTs);
    });
  });

  group('EXTENSIONS', () {
    test('adds fluent APIs to int timestamps', () {
      final future = UnixTimestamp.now() + 60;

      expect(knownTs.toDateTimeUtc(), DateTime.utc(2024));
      expect(knownTs.toDateTimeLocal().toUtc(), DateTime.utc(2024));
      expect(knownTs.toDateTimeOffset(const Duration(hours: 3)).hour, 3);
      expect(knownTs.toDate(), '2024-01-01');
      expect(knownTs.toTime(), '00:00:00');
      expect(knownTs.toDateTimeString(), '2024-01-01 00:00:00');
      expect(knownTs.toIso8601(), '2024-01-01T00:00:00.000Z');
      expect(knownTs.toSlug(), '20240101-000000');
      expect(knownTs.toLogFormat(), '[2024-01-01 00:00:00]');
      expect(knownTs.toHttpDate(), 'Mon, 01 Jan 2024 00:00:00 GMT');
      expect(sampleTs.toDate(), '2026-05-17');
      expect(sampleTs.toIso8601(), '2026-05-17T06:43:36.000Z');
      expect(sampleTs.toDateTimeZone('Asia/Riyadh'), DateTime.utc(2026, 5, 17, 9, 43, 36));
      expect(sampleTs.formatInTimeZone('HH:mm:ss', 'Asia/Riyadh'), '09:43:36');
      expect(sampleTs.isWeekend, isTrue);
      expect(sampleTs.startOfDay, 1778976000);
      expect(sampleTs.startOfDay.toDate(), '2026-05-17');
      expect(sampleTs.startOfWeek.toDate(), '2026-05-11');
      expect(knownTs.humanizeFrom(knownTs + 60), '1 minute ago');
      expect((UnixTimestamp.now() - 180).humanizeShort(), '3m');
      expect((UnixTimestamp.now() - 1).isPast, isTrue);
      expect(future.isFuture, isTrue);
      expect(UnixTimestamp.now().isToday, isTrue);
      expect((UnixTimestamp.now() - 86400).isYesterday, isTrue);
      expect((UnixTimestamp.now() + 86400).isTomorrow, isTrue);
      expect(1704499200.isWeekend, isTrue);
      expect(knownTs.isWeekday, isTrue);
      expect(UnixTimestamp.now().isThisWeek, isTrue);
      expect(UnixTimestamp.now().isThisMonth, isTrue);
      expect(UnixTimestamp.now().isThisYear, isTrue);
      expect(UnixTimestamp.now().isRecent(withinSeconds: 1), isTrue);
      expect(1.isBefore(2), isTrue);
      expect(2.isAfter(1), isTrue);
      expect(2.isBetween(1, 3), isTrue);
      expect(knownTs.isSameDay(knownTs + 3600), isTrue);
      expect(knownTs.addSeconds(1), knownTs + 1);
      expect(knownTs.addMinutes(1), knownTs + 60);
      expect(knownTs.addHours(1), knownTs + 3600);
      expect(knownTs.addDays(1), knownTs + 86400);
      expect(knownTs.addWeeks(1), knownTs + 604800);
      expect(knownTs.addMonths(1), UnixTimestamp.fromDateTime(DateTime.utc(2024, 2, 1)));
      expect(knownTs.addYears(1), UnixTimestamp.fromDateTime(DateTime.utc(2025)));
      expect(knownTs.subtractDays(1), knownTs - 86400);
      expect((knownTs + 86400).diffDays(knownTs), 1);
      expect((knownTs + 3600).diffHours(knownTs), 1);
      expect((knownTs + 60).diffMinutes(knownTs), 1);
      expect((knownTs + 61).diffBreakdown(knownTs), <String, int>{
        'days': 0,
        'hours': 0,
        'minutes': 1,
        'seconds': 1,
      });
      expect(future.countdown(), containsPair('minutes', anyOf(0, 1)));
      expect((UnixTimestamp.now() - 1).isExpired, isTrue);
      expect(future.expiresIn, isA<Duration>());
      expect(future.percentElapsed(UnixTimestamp.now()), inInclusiveRange(0, 0.1));
      expect((knownTs + 3600).startOfDay, knownTs);
      expect(knownTs.endOfDay, 1704153599);
      expect(knownTs.startOfWeek, knownTs);
      expect(knownTs.endOfWeek, 1704671999);
      expect(knownTs.startOfMonth, knownTs);
      expect(knownTs.endOfMonth, 1706745599);
      expect(knownTs.startOfYear, knownTs);
      expect(knownTs.endOfYear, 1735689599);
      expect(knownTs.startOfQuarter, knownTs);
      expect(knownTs.endOfQuarter, 1711929599);
      expect((knownTs + 1800).roundToHour, knownTs + 3600);
      expect((knownTs + 1).floorToHour, knownTs);
      expect((knownTs + 1).ceilToHour, knownTs + 3600);
      expect(1704067200000.unit, 'milliseconds');
      expect(1704067200000.normalizedSeconds, knownTs);
      expect(1779000216000.normalizedSeconds, sampleTs);
      expect(knownTs.normalizedMilliseconds, 1704067200000);
      expect(knownTs.normalizedMicroseconds, 1704067200000000);
      expect(knownTs.normalizedNanoseconds, 1704067200000000000);
      expect(
        1779000216000.convertUnixUnit(
          to: UnixTimestampUnit.seconds,
        ),
        sampleTs,
      );
      expect(1779000216000.toDateTimeUnit(), DateTime.utc(2026, 5, 17, 6, 43, 36));
      expect(sampleTs.epochInfo(), containsPair('iso', '2026-05-17T06:43:36.000Z'));
      expect(90061.secondsDurationBreakdown, containsPair('hours', 1));
      expect(sampleTs.toUnixHex(), '0x6a096398');
      expect(sampleTs.isYear2038Safe, isTrue);
      expect(knownTs.isLeapYear, isTrue);
      expect(knownTs.toJson(), containsPair('timestamp', knownTs));
      expect(sampleTs.toJson(), containsPair('ms', 1779000216000));
      expect(knownTs.toFirestoreTs(), containsPair('seconds', knownTs));
      expect(knownTs.toProto(), containsPair('seconds', knownTs));
    });

    test('adds fluent APIs to DateTime', () {
      final dateTime = DateTime.utc(2024);

      expect(dateTime.toUnixSeconds(), knownTs);
      expect(dateTime.toUnixMs(), 1704067200000);
      expect(dateTime.toUnixUs(), 1704067200000000);
      expect(dateTime.toUnixNano(), 1704067200000000000);
      expect(dateTime.toUnixUnit(UnixTimestampUnit.milliseconds), 1704067200000);
      expect(DateTime.now().humanize(), 'just now');
      expect(DateTime.now().humanizeShort(), matches(RegExp(r'^\d+[smhdwy]$')));
      expect(dateTime.toUnixJson(), containsPair('timestamp', knownTs));
      expect(dateTime.toFirestoreTs(), containsPair('seconds', knownTs));
    });
  });
}
