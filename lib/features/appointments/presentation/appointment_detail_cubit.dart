import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/nacar_dates.dart';
import '../data/appointment_repository.dart';
import '../domain/appointment.dart';
import '../domain/cancel_policy.dart';

enum AppointmentActionSet {
  upcoming,
  completed,
  cancelled,
}

class AppointmentDetailState extends Equatable {
  const AppointmentDetailState({
    required this.appointment,
    required this.actionSet,
    required this.isWithin24Hours,
    required this.freeDeadlineDateIso,
    this.selectedCancelReason = '',
  });

  final Appointment appointment;
  final AppointmentActionSet actionSet;
  final bool isWithin24Hours;
  final String freeDeadlineDateIso;
  final String selectedCancelReason;

  bool get canReschedule => actionSet == AppointmentActionSet.upcoming;
  bool get canCancel => actionSet == AppointmentActionSet.upcoming;
  bool get canRate =>
      actionSet == AppointmentActionSet.completed && !appointment.isRated;
  bool get canRepeat => actionSet == AppointmentActionSet.completed;
  bool get canBookAgain => actionSet == AppointmentActionSet.cancelled;

  AppointmentDetailState copyWith({
    Appointment? appointment,
    AppointmentActionSet? actionSet,
    bool? isWithin24Hours,
    String? freeDeadlineDateIso,
    String? selectedCancelReason,
  }) {
    return AppointmentDetailState(
      appointment: appointment ?? this.appointment,
      actionSet: actionSet ?? this.actionSet,
      isWithin24Hours: isWithin24Hours ?? this.isWithin24Hours,
      freeDeadlineDateIso: freeDeadlineDateIso ?? this.freeDeadlineDateIso,
      selectedCancelReason: selectedCancelReason ?? this.selectedCancelReason,
    );
  }

  @override
  List<Object?> get props => [
        appointment,
        actionSet,
        isWithin24Hours,
        freeDeadlineDateIso,
        selectedCancelReason,
      ];
}

class AppointmentDetailCubit extends Cubit<AppointmentDetailState> {
  AppointmentDetailCubit({
    required AppointmentRepository repository,
    required CancelPolicy cancelPolicy,
    required NacarClock clock,
    String? initialCode,
  })  : _repository = repository,
        _cancelPolicy = cancelPolicy,
        _clock = clock,
        super(
          _buildState(
            repository: repository,
            cancelPolicy: cancelPolicy,
            clock: clock,
            code: initialCode,
          ),
        );

  final AppointmentRepository _repository;
  final CancelPolicy _cancelPolicy;
  final NacarClock _clock;

  static AppointmentDetailState _buildState({
    required AppointmentRepository repository,
    required CancelPolicy cancelPolicy,
    required NacarClock clock,
    String? code,
    String cancelReason = '',
  }) {
    final all = repository.getAll();
    final ap = (code != null ? repository.getByCode(code) : null) ?? all.first;
    final isUpcomingStatus = ap.status == AppointmentStatus.confirmed ||
        ap.status == AppointmentStatus.rescheduled;
    final isFutureOrToday = NacarDates.daysFrom(ap.date, clock.today) >= 0;
    final isUpcoming = isUpcomingStatus && isFutureOrToday;

    final AppointmentActionSet actionSet;
    if (isUpcoming) {
      actionSet = AppointmentActionSet.upcoming;
    } else if (ap.status == AppointmentStatus.completed) {
      actionSet = AppointmentActionSet.completed;
    } else {
      actionSet = AppointmentActionSet.cancelled;
    }

    final late =
        isUpcoming && cancelPolicy.isAppointmentWithin24Hours(ap, clock.now());
    final deadlineIso = cancelPolicy.freeLimitDateIso(ap.date);

    return AppointmentDetailState(
      appointment: ap,
      actionSet: actionSet,
      isWithin24Hours: late,
      freeDeadlineDateIso: deadlineIso,
      selectedCancelReason: cancelReason,
    );
  }

  void load(String code) {
    emit(
      _buildState(
        repository: _repository,
        cancelPolicy: _cancelPolicy,
        clock: _clock,
        code: code,
      ),
    );
  }

  void refresh() {
    emit(
      _buildState(
        repository: _repository,
        cancelPolicy: _cancelPolicy,
        clock: _clock,
        code: state.appointment.code,
        cancelReason: state.selectedCancelReason,
      ),
    );
  }

  void toggleCancelReason(String reason) {
    final next = state.selectedCancelReason == reason ? '' : reason;
    emit(state.copyWith(selectedCancelReason: next));
  }
}
