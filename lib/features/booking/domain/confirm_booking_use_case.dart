import '../../../core/utils/nacar_dates.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../appointments/domain/appointment.dart';
import '../../availability/data/availability_repository.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../notifications/presentation/notifications_cubit.dart';
import 'booking_draft.dart';
import 'pricing_policy.dart';

sealed class ConfirmBookingResult {
  const ConfirmBookingResult();
}

final class ConfirmBookingSuccess extends ConfirmBookingResult {
  const ConfirmBookingSuccess(this.appointment);

  final Appointment appointment;
}

final class ConfirmBookingSlotTaken extends ConfirmBookingResult {
  const ConfirmBookingSlotTaken(this.alternatives);

  final List<String> alternatives;
}

class ConfirmBookingUseCase {
  const ConfirmBookingUseCase({
    required this._catalog,
    required this._availability,
    required this._appointments,
    required this._pricing,
    this._notifications,
  });

  final CatalogRepository _catalog;
  final AvailabilityRepository _availability;
  final AppointmentRepository _appointments;
  final PricingPolicy _pricing;
  final NotificationsCubit? _notifications;

  ConfirmBookingResult execute(BookingDraft draft) {
    final service = _catalog.getServiceById(draft.serviceId!);
    final stylistChoice = draft.stylist ?? StylistChoice.any;
    final durationMin = _pricing.totalDurationMin(
      service: service,
      extraIds: draft.extras,
    );
    final date = draft.date!;
    final time = draft.time!;

    if (!draft.isReschedule) {
      final alternatives = _availability.checkOrConsumeSlotTaken(
        isoDate: date,
        time: time,
        service: service,
        stylistChoice: stylistChoice,
        durationMin: durationMin,
      );
      if (alternatives != null) {
        return ConfirmBookingSlotTaken(alternatives);
      }
    }

    if (draft.isReschedule && draft.appointmentId != null) {
      final existing = _appointments.getByCode(draft.appointmentId!)!;
      final updated = existing.copyWith(
        date: date,
        time: time,
        status: AppointmentStatus.rescheduled,
      );
      _appointments.update(updated);
      _notifications?.addBookingRescheduled(
        appointmentCode: updated.code,
        serviceName: service.name,
        isoDate: date,
        time: time,
      );
      return ConfirmBookingSuccess(updated);
    }

    final assignedId = _availability.assignStylistFor(
          isoDate: date,
          minutes: NacarDates.toMin(time),
          service: service,
          stylistChoice: stylistChoice,
          durationMin: durationMin,
        ) ??
        _catalog.getStylistsForService(service).first.id;

    final totalPrice = _pricing.totalPrice(
      service: service,
      stylistChoice: stylistChoice,
      extraIds: draft.extras,
    );

    final code = _appointments.nextCode();
    final appointment = Appointment(
      code: code,
      serviceId: service.id,
      stylistId: assignedId,
      assigned: stylistChoice.isAny,
      extras: List.unmodifiable(draft.extras),
      date: date,
      time: time,
      durationMin: durationMin,
      price: totalPrice,
      note: draft.note,
      status: AppointmentStatus.confirmed,
    );

    _appointments.add(appointment);
    _notifications?.addBookingConfirmed(
      appointmentCode: appointment.code,
      serviceName: service.name,
      isoDate: date,
      time: time,
    );

    return ConfirmBookingSuccess(appointment);
  }
}
