import '../../../core/utils/nacar_dates.dart';
import '../../booking/domain/pricing_policy.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../domain/appointment.dart';

abstract interface class AppointmentRepository {
  List<Appointment> getAll();
  Appointment? getByCode(String code);
  String nextCode();
  void add(Appointment appointment);
  void update(Appointment appointment);
  void resetDemoData();
}

class InMemoryAppointmentRepository implements AppointmentRepository {
  InMemoryAppointmentRepository({
    required this._catalog,
    required this._pricing,
    required this._clock,
  }) {
    resetDemoData();
  }

  final CatalogRepository _catalog;
  final PricingPolicy _pricing;
  final NacarClock _clock;

  final List<Appointment> _appointments = [];
  int _seq = 2320;

  Appointment _mkInitial({
    required String code,
    required String serviceId,
    required String stylistId,
    required DateTime date,
    required String time,
    required AppointmentStatus status,
    int? rating,
  }) {
    final service = _catalog.getServiceById(serviceId);
    final price = _pricing.priceForServiceAndStylist(
      service,
      StylistChoice.specific(stylistId),
    );
    return Appointment(
      code: code,
      serviceId: serviceId,
      stylistId: stylistId,
      date: NacarDates.toIso(date),
      time: time,
      durationMin: service.durationMin,
      price: price,
      status: status,
      rating: rating,
    );
  }

  @override
  void resetDemoData() {
    _seq = 2320;
    final today = _clock.today;
    _appointments
      ..clear()
      ..addAll([
        _mkInitial(
          code: 'MN-2318',
          serviceId: 'mani',
          stylistId: 'valeria',
          date: NacarDates.nonSunday(NacarDates.addDays(today, 5)),
          time: '17:00',
          status: AppointmentStatus.confirmed,
        ),
        _mkInitial(
          code: 'MN-2207',
          serviceId: 'corte',
          stylistId: 'jimena',
          date: NacarDates.nonSunday(NacarDates.addDays(today, -21)),
          time: '11:00',
          status: AppointmentStatus.completed,
        ),
        _mkInitial(
          code: 'MN-2144',
          serviceId: 'lifting',
          stylistId: 'camila',
          date: NacarDates.nonSunday(NacarDates.addDays(today, -48)),
          time: '16:30',
          status: AppointmentStatus.completed,
          rating: 5,
        ),
        _mkInitial(
          code: 'MN-2090',
          serviceId: 'masaje',
          stylistId: 'andrea',
          date: NacarDates.nonSunday(NacarDates.addDays(today, -70)),
          time: '18:00',
          status: AppointmentStatus.cancelled,
        ),
      ]);
  }

  @override
  List<Appointment> getAll() => List.unmodifiable(_appointments);

  @override
  Appointment? getByCode(String code) {
    for (final a in _appointments) {
      if (a.code == code) return a;
    }
    return null;
  }

  @override
  String nextCode() => 'MN-${++_seq}';

  @override
  void add(Appointment appointment) {
    _appointments.add(appointment);
  }

  @override
  void update(Appointment appointment) {
    final idx = _appointments.indexWhere((a) => a.code == appointment.code);
    if (idx >= 0) {
      _appointments[idx] = appointment;
    }
  }
}
