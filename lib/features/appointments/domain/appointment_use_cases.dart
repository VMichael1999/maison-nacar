import '../../catalog/data/catalog_repository.dart';
import '../../notifications/presentation/notifications_cubit.dart';
import '../data/appointment_repository.dart';
import 'appointment.dart';

class RescheduleAppointmentUseCase {
  const RescheduleAppointmentUseCase({
    required this._appointments,
    required this._catalog,
    this._notifications,
  });

  final AppointmentRepository _appointments;
  final CatalogRepository _catalog;
  final NotificationsCubit? _notifications;

  Appointment execute({
    required String appointmentCode,
    required String newDate,
    required String newTime,
  }) {
    final current = _appointments.getByCode(appointmentCode)!;
    final updated = current.copyWith(
      date: newDate,
      time: newTime,
      status: AppointmentStatus.rescheduled,
    );
    _appointments.update(updated);
    final service = _catalog.getServiceById(updated.serviceId);
    _notifications?.addBookingRescheduled(
      appointmentCode: updated.code,
      serviceName: service.name,
      isoDate: newDate,
      time: newTime,
    );
    return updated;
  }
}

class CancelAppointmentUseCase {
  const CancelAppointmentUseCase({
    required this._appointments,
  });

  final AppointmentRepository _appointments;

  Appointment execute(String appointmentCode) {
    final current = _appointments.getByCode(appointmentCode)!;
    final updated = current.copyWith(status: AppointmentStatus.cancelled);
    _appointments.update(updated);
    return updated;
  }
}

class SubmitReviewUseCase {
  const SubmitReviewUseCase({
    required this._appointments,
    this._notifications,
  });

  final AppointmentRepository _appointments;
  final NotificationsCubit? _notifications;

  Appointment execute({
    required String appointmentCode,
    required int stars,
  }) {
    final current = _appointments.getByCode(appointmentCode)!;
    final updated = current.copyWith(rating: stars);
    _appointments.update(updated);
    _notifications?.markRateNotificationReadForAppointment(appointmentCode);
    return updated;
  }
}
