import 'package:equatable/equatable.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/utils/validators.dart';

enum SlotMark {
  none,
  popular,
  lastSpot,
}

enum DayAvailabilityDot {
  none,
  low,
  normal,
}

enum SlotPeriod {
  morning,
  afternoon,
  evening,
}

class TimeSlotInfo extends Equatable {
  const TimeSlotInfo({
    required this.minutes,
    required this.mark,
  });

  final int minutes;
  final SlotMark mark;

  String get hhmm => NacarDates.hm(minutes);

  SlotPeriod get period {
    if (minutes < 720) return SlotPeriod.morning;
    if (minutes < 1080) return SlotPeriod.afternoon;
    return SlotPeriod.evening;
  }

  @override
  List<Object?> get props => [minutes, mark];
}

class DayStripItem extends Equatable {
  const DayStripItem({
    required this.isoDate,
    required this.isClosed,
    required this.freeCount,
  });

  final String isoDate;
  final bool isClosed;
  final int freeCount;

  bool get isFull => !isClosed && freeCount == 0;

  DayAvailabilityDot get dot {
    if (isClosed || freeCount <= 0) return DayAvailabilityDot.none;
    if (freeCount <= 4) return DayAvailabilityDot.low;
    return DayAvailabilityDot.normal;
  }

  @override
  List<Object?> get props => [isoDate, isClosed, freeCount];
}

class SlotPolicy {
  const SlotPolicy();

  static const Set<int> popularMinutes = {600, 660, 1080, 1110};

  /// Returns `[openMinutes, closeMinutes]` or `null` if closed (Sunday).
  (int, int)? openingHoursFor(String isoDate) {
    final d = NacarDates.fromIso(isoDate);
    if (d.weekday == DateTime.sunday) return null;
    if (d.weekday == DateTime.saturday) return (540, 1080); // 9:00 - 18:00
    return (540, 1200); // 9:00 - 20:00
  }

  bool isClosed(String isoDate) => openingHoursFor(isoDate) == null;

  bool isPopularSlot(int minutes) => popularMinutes.contains(minutes);

  bool isLastSpot(String isoDate, int minutes) =>
      !isPopularSlot(minutes) &&
      FnvHash.hash('${isoDate}l$minutes') % 5 == 0;

  SlotMark markFor(String isoDate, int minutes) {
    if (isPopularSlot(minutes)) return SlotMark.popular;
    if (isLastSpot(isoDate, minutes)) return SlotMark.lastSpot;
    return SlotMark.none;
  }

  /// Generates candidate start times (every 30 min) that fit `durationMin`
  /// before closing and respect the 1-hour lead time if `isoDate` is today.
  List<int> candidateSlotMinutes({
    required String isoDate,
    required int durationMin,
    required DateTime now,
  }) {
    final hours = openingHoursFor(isoDate);
    if (hours == null) return const [];
    final (openMin, closeMin) = hours;
    final todayIso = NacarDates.toIso(DateTime(now.year, now.month, now.day));
    final nowMinutes = now.hour * 60 + now.minute;

    final result = <int>[];
    for (var t = openMin; t + durationMin <= closeMin; t += 30) {
      if (isoDate == todayIso && t < nowMinutes + 60) {
        continue;
      }
      result.add(t);
    }
    return result;
  }

  static bool overlaps({
    required int startA,
    required int durationA,
    required int startB,
    required int durationB,
  }) {
    return startA < startB + durationB && startB < startA + durationA;
  }
}
