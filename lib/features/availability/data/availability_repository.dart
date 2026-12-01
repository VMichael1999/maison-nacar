import '../../../core/utils/nacar_dates.dart';
import '../../../core/utils/validators.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../domain/slot_policy.dart';

class NextFreeSlot {
  const NextFreeSlot({
    required this.isoDate,
    required this.minutes,
  });

  final String isoDate;
  final int minutes;

  String get hhmm => NacarDates.hm(minutes);
}

abstract interface class AvailabilityRepository {
  SlotPolicy get policy;
  String get fullDayIso;
  bool get simulateNextSlotTaken;
  set simulateNextSlotTaken(bool value);

  List<int> freeMinutesForStylist({
    required String isoDate,
    required String stylistId,
    required int durationMin,
    String? ignoreAppointmentCode,
  });

  /// Returns `null` if the salon is closed on `isoDate`.
  List<TimeSlotInfo>? slotsFor({
    required String isoDate,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  });

  String? assignStylistFor({
    required String isoDate,
    required int minutes,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  });

  NextFreeSlot? nextFreeForStylist(String stylistId, {int durationMin = 60});

  String formatNextFreeLabel(NextFreeSlot? slot);

  void blockSlot(String isoDate, int minutes);

  bool isSlotBlocked(String isoDate, int minutes);

  /// If `simulateNextSlotTaken` is true (or the slot is no longer available),
  /// blocks the slot and returns the 3 closest alternative `HH:MM` strings
  /// on that same day, sorted chronologically. Returns `null` if the slot is free.
  List<String>? checkOrConsumeSlotTaken({
    required String isoDate,
    required String time,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  });
}

class InMemoryAvailabilityRepository implements AvailabilityRepository {
  InMemoryAvailabilityRepository({
    required this._catalog,
    required this._appointments,
    required this._clock,
    SlotPolicy? policy,
  })  : policy = policy ?? const SlotPolicy();

  final CatalogRepository _catalog;
  final AppointmentRepository _appointments;
  final NacarClock _clock;

  @override
  final SlotPolicy policy;

  final Set<String> _blockedSlots = {};

  @override
  bool simulateNextSlotTaken = false;

  @override
  String get fullDayIso => NacarDates.toIso(
        NacarDates.nonSunday(NacarDates.addDays(_clock.today, 3)),
      );

  @override
  void blockSlot(String isoDate, int minutes) {
    _blockedSlots.add('$isoDate|$minutes');
  }

  @override
  bool isSlotBlocked(String isoDate, int minutes) =>
      _blockedSlots.contains('$isoDate|$minutes');

  @override
  List<int> freeMinutesForStylist({
    required String isoDate,
    required String stylistId,
    required int durationMin,
    String? ignoreAppointmentCode,
  }) {
    if (policy.isClosed(isoDate) || isoDate == fullDayIso) {
      return const [];
    }
    final candidates = policy.candidateSlotMinutes(
      isoDate: isoDate,
      durationMin: durationMin,
      now: _clock.now(),
    );
    if (candidates.isEmpty) return const [];

    final dateObj = NacarDates.fromIso(isoDate);
    final stylist = _catalog.getStylistById(stylistId);
    final busyThreshold = 40 +
        (dateObj.weekday == DateTime.saturday ? 20 : 0) +
        (stylist.priceFactor > 1.1 ? 12 : 0);

    final activeAppointments = _appointments.getAll().where(
          (a) =>
              a.isActive &&
              a.code != ignoreAppointmentCode &&
              a.date == isoDate &&
              a.stylistId == stylistId,
        );

    final reschedulingAp = ignoreAppointmentCode != null
        ? _appointments.getByCode(ignoreAppointmentCode)
        : null;

    final out = <int>[];
    for (final t in candidates) {
      final isOwnRescheduledSlot = reschedulingAp != null &&
          reschedulingAp.date == isoDate &&
          reschedulingAp.stylistId == stylistId &&
          NacarDates.toMin(reschedulingAp.time) == t;
      if (!isOwnRescheduledSlot &&
          FnvHash.hash('$isoDate$stylistId$t') % 100 < busyThreshold) {
        continue;
      }
      if (isSlotBlocked(isoDate, t)) {
        continue;
      }
      final hasOverlap = activeAppointments.any(
        (a) => SlotPolicy.overlaps(
          startA: t,
          durationA: durationMin,
          startB: NacarDates.toMin(a.time),
          durationB: a.durationMin,
        ),
      );
      if (hasOverlap) continue;
      out.add(t);
    }
    return out;
  }

  @override
  List<TimeSlotInfo>? slotsFor({
    required String isoDate,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  }) {
    if (policy.isClosed(isoDate)) return null;

    final List<int> minutesList;
    if (!stylistChoice.isAny) {
      minutesList = freeMinutesForStylist(
        isoDate: isoDate,
        stylistId: stylistChoice.stylistId!,
        durationMin: durationMin,
        ignoreAppointmentCode: ignoreAppointmentCode,
      );
    } else {
      final union = <int>{};
      for (final s in _catalog.getStylistsForService(service)) {
        union.addAll(
          freeMinutesForStylist(
            isoDate: isoDate,
            stylistId: s.id,
            durationMin: durationMin,
            ignoreAppointmentCode: ignoreAppointmentCode,
          ),
        );
      }
      minutesList = union.toList()..sort();
    }

    return minutesList
        .map((m) => TimeSlotInfo(minutes: m, mark: policy.markFor(isoDate, m)))
        .toList();
  }

  @override
  String? assignStylistFor({
    required String isoDate,
    required int minutes,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  }) {
    if (!stylistChoice.isAny) return stylistChoice.stylistId;
    for (final s in _catalog.getStylistsForService(service)) {
      final free = freeMinutesForStylist(
        isoDate: isoDate,
        stylistId: s.id,
        durationMin: durationMin,
        ignoreAppointmentCode: ignoreAppointmentCode,
      );
      if (free.contains(minutes)) {
        return s.id;
      }
    }
    return _catalog.getStylistsForService(service).first.id;
  }

  @override
  NextFreeSlot? nextFreeForStylist(String stylistId, {int durationMin = 60}) {
    final today = _clock.today;
    for (var i = 0; i < 21; i++) {
      final iso = NacarDates.toIso(NacarDates.addDays(today, i));
      final free = freeMinutesForStylist(
        isoDate: iso,
        stylistId: stylistId,
        durationMin: durationMin,
      );
      if (free.isNotEmpty) {
        return NextFreeSlot(isoDate: iso, minutes: free.first);
      }
    }
    return null;
  }

  @override
  String formatNextFreeLabel(NextFreeSlot? slot) {
    if (slot == null) return 'Sin horas';
    final rel = NacarDates.relativeLabel(slot.isoDate, _clock.today);
    final dayPart = (rel == 'hoy' || rel == 'mañana')
        ? rel
        : NacarDates.formatShort(slot.isoDate);
    return '${NacarDates.capitalize(dayPart)} ${slot.hhmm}';
  }

  @override
  List<String>? checkOrConsumeSlotTaken({
    required String isoDate,
    required String time,
    required Service service,
    required StylistChoice stylistChoice,
    required int durationMin,
    String? ignoreAppointmentCode,
  }) {
    final targetMin = NacarDates.toMin(time);
    final currentSlots = slotsFor(
          isoDate: isoDate,
          service: service,
          stylistChoice: stylistChoice,
          durationMin: durationMin,
          ignoreAppointmentCode: ignoreAppointmentCode,
        ) ??
        const [];

    final stillAvailable = currentSlots.any((s) => s.minutes == targetMin);
    if (!simulateNextSlotTaken && stillAvailable) {
      return null;
    }

    simulateNextSlotTaken = false;
    blockSlot(isoDate, targetMin);

    final remaining = slotsFor(
          isoDate: isoDate,
          service: service,
          stylistChoice: stylistChoice,
          durationMin: durationMin,
          ignoreAppointmentCode: ignoreAppointmentCode,
        ) ??
        const [];

    final sortedByProximity = [...remaining]..sort(
        (a, b) =>
            (a.minutes - targetMin).abs().compareTo((b.minutes - targetMin).abs()),
      );
    final closestThree = sortedByProximity.take(3).toList()
      ..sort((a, b) => a.minutes.compareTo(b.minutes));
    return closestThree.map((s) => s.hhmm).toList();
  }
}
