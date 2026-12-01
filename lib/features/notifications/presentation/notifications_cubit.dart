import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../appointments/data/appointment_repository.dart';

enum NotificationAccent {
  rose,
  gold,
  success,
}

enum NotificationTargetType {
  none,
  appointmentDetail,
  rateVisit,
  serviceDetail,
}

class NacarNotification extends Equatable {
  const NacarNotification({
    required this.id,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.when,
    required this.unread,
    this.targetType = NotificationTargetType.none,
    this.targetId,
  });

  final int id;
  final String icon;
  final NotificationAccent accent;
  final String title;
  final String subtitle;
  final String when;
  final bool unread;
  final NotificationTargetType targetType;
  final String? targetId;

  NacarNotification copyWith({
    String? subtitle,
    bool? unread,
  }) {
    return NacarNotification(
      id: id,
      icon: icon,
      accent: accent,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      when: when,
      unread: unread ?? this.unread,
      targetType: targetType,
      targetId: targetId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        icon,
        accent,
        title,
        subtitle,
        when,
        unread,
        targetType,
        targetId,
      ];
}

class NotificationsState extends Equatable {
  const NotificationsState({required this.items});

  final List<NacarNotification> items;

  bool get hasUnread => items.any((n) => n.unread);

  @override
  List<Object?> get props => [items];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({required AppointmentRepository appointments})
      : _appointments = appointments,
        super(NotificationsState(items: _buildInitial(appointments)));

  final AppointmentRepository _appointments;
  int _nextId = 100;

  static List<NacarNotification> _buildInitial(
    AppointmentRepository appointments,
  ) {
    final upcoming = appointments.getByCode('MN-2318');
    final upcomingSubtitle = upcoming != null
        ? 'Manicure semipermanente con Valeria, ${NacarDates.formatShort(upcoming.date)} a las ${upcoming.time}.'
        : 'Manicure semipermanente con Valeria.';
    return [
      NacarNotification(
        id: 1,
        icon: 'i-bell',
        accent: NotificationAccent.rose,
        title: 'Tu próxima cita',
        subtitle: upcomingSubtitle,
        when: 'Hace 2 h',
        unread: true,
        targetType: NotificationTargetType.appointmentDetail,
        targetId: 'MN-2318',
      ),
      const NacarNotification(
        id: 2,
        icon: 'i-star',
        accent: NotificationAccent.gold,
        title: '¿Cómo te fue con Jimena?',
        subtitle: 'Califica tu corte y brushing. Nos ayuda a mejorar.',
        when: 'Hace 3 semanas',
        unread: true,
        targetType: NotificationTargetType.rateVisit,
        targetId: 'MN-2207',
      ),
      const NacarNotification(
        id: 3,
        icon: 'i-gift',
        accent: NotificationAccent.gold,
        title: 'Martes de color',
        subtitle: '15 % en balayage y mechas todos los martes de noviembre.',
        when: 'Hace 4 días',
        unread: false,
        targetType: NotificationTargetType.serviceDetail,
        targetId: 'balayage',
      ),
      const NacarNotification(
        id: 4,
        icon: 'i-checkc',
        accent: NotificationAccent.success,
        title: 'Reserva confirmada',
        subtitle: 'Lifting de pestañas con Camila.',
        when: 'Hace 7 semanas',
        unread: false,
      ),
    ];
  }

  void refreshUpcomingNotificationText() {
    final upcoming = _appointments.getByCode('MN-2318');
    if (upcoming == null) return;
    final sub =
        'Manicure semipermanente con Valeria, ${NacarDates.formatShort(upcoming.date)} a las ${upcoming.time}.';
    emit(
      NotificationsState(
        items: [
          for (final n in state.items)
            if (n.id == 1) n.copyWith(subtitle: sub) else n,
        ],
      ),
    );
  }

  void markAsRead(int id) {
    emit(
      NotificationsState(
        items: [
          for (final n in state.items)
            if (n.id == id) n.copyWith(unread: false) else n,
        ],
      ),
    );
  }

  void markAllAsRead() {
    emit(
      NotificationsState(
        items: [for (final n in state.items) n.copyWith(unread: false)],
      ),
    );
  }

  void markRateNotificationReadForAppointment(String code) {
    emit(
      NotificationsState(
        items: [
          for (final n in state.items)
            if (n.targetType == NotificationTargetType.rateVisit &&
                n.targetId == code)
              n.copyWith(unread: false)
            else
              n,
        ],
      ),
    );
  }

  void addBookingConfirmed({
    required String appointmentCode,
    required String serviceName,
    required String isoDate,
    required String time,
  }) {
    final notif = NacarNotification(
      id: ++_nextId,
      icon: 'i-checkc',
      accent: NotificationAccent.success,
      title: 'Reserva confirmada',
      subtitle: '$serviceName el ${NacarDates.formatShort(isoDate)} a las $time.',
      when: 'Ahora',
      unread: true,
      targetType: NotificationTargetType.appointmentDetail,
      targetId: appointmentCode,
    );
    emit(NotificationsState(items: [notif, ...state.items]));
  }

  void addBookingRescheduled({
    required String appointmentCode,
    required String serviceName,
    required String isoDate,
    required String time,
  }) {
    final notif = NacarNotification(
      id: ++_nextId,
      icon: 'i-cal',
      accent: NotificationAccent.rose,
      title: 'Cita reprogramada',
      subtitle:
          '$serviceName, ahora el ${NacarDates.formatShort(isoDate)} a las $time.',
      when: 'Ahora',
      unread: true,
      targetType: NotificationTargetType.appointmentDetail,
      targetId: appointmentCode,
    );
    emit(NotificationsState(items: [notif, ...state.items]));
  }
}
