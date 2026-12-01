import '../../../core/utils/nacar_dates.dart';
import 'appointment.dart';

class CancelPolicy {
  const CancelPolicy();

  static const int lateFeeSoles = 50;
  static const int arrivalToleranceMinutes = 15;
  static const Duration freeWindow = Duration(hours: 24);

  DateTime appointmentDateTime(String isoDate, String hhmm) {
    final d = NacarDates.fromIso(isoDate);
    final mins = NacarDates.toMin(hhmm);
    return DateTime(d.year, d.month, d.day, mins ~/ 60, mins % 60);
  }

  /// Returns `true` if less than 24 hours remain before the appointment.
  /// At exactly 24 hours (`remaining == Duration(hours: 24)`), it is still free (`false`).
  bool isWithin24Hours({
    required String isoDate,
    required String time,
    required DateTime now,
  }) {
    final target = appointmentDateTime(isoDate, time);
    return target.difference(now) < freeWindow;
  }

  bool isAppointmentWithin24Hours(Appointment appointment, DateTime now) {
    return isWithin24Hours(
      isoDate: appointment.date,
      time: appointment.time,
      now: now,
    );
  }

  int feeFor({
    required String isoDate,
    required String time,
    required DateTime now,
  }) {
    return isWithin24Hours(isoDate: isoDate, time: time, now: now)
        ? lateFeeSoles
        : 0;
  }

  String freeLimitDateIso(String appointmentDateIso) {
    final d = NacarDates.fromIso(appointmentDateIso);
    return NacarDates.toIso(NacarDates.addDays(d, -1));
  }
}
