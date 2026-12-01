import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/nacar_dates.dart';
import '../data/appointment_repository.dart';
import '../domain/appointment.dart';

enum AppointmentsTab {
  upcoming,
  past,
}

sealed class AppointmentsEvent extends Equatable {
  const AppointmentsEvent();

  @override
  List<Object?> get props => const [];
}

final class AppointmentsRefreshed extends AppointmentsEvent {
  const AppointmentsRefreshed({this.withSkeleton = false});

  final bool withSkeleton;

  @override
  List<Object?> get props => [withSkeleton];
}

final class AppointmentsTabChanged extends AppointmentsEvent {
  const AppointmentsTabChanged(this.tab, {this.withSkeleton = true});

  final AppointmentsTab tab;
  final bool withSkeleton;

  @override
  List<Object?> get props => [tab, withSkeleton];
}

final class AppointmentsSkeletonFinished extends AppointmentsEvent {
  const AppointmentsSkeletonFinished();
}

class AppointmentsState extends Equatable {
  const AppointmentsState({
    required this.tab,
    required this.upcoming,
    required this.past,
    required this.all,
    this.isLoading = false,
  });

  final AppointmentsTab tab;
  final List<Appointment> upcoming;
  final List<Appointment> past;
  final List<Appointment> all;
  final bool isLoading;

  Appointment? get nextUpcoming => upcoming.isEmpty ? null : upcoming.first;

  Appointment? get lastCompleted {
    final completed = all
        .where((a) => a.status == AppointmentStatus.completed)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return completed.isEmpty ? null : completed.first;
  }

  List<Appointment> get currentList =>
      tab == AppointmentsTab.upcoming ? upcoming : past;

  int get activeCount =>
      all.where((a) => a.status != AppointmentStatus.cancelled).length;

  int get ratedCount => all.where((a) => a.isRated).length;

  AppointmentsState copyWith({
    AppointmentsTab? tab,
    List<Appointment>? upcoming,
    List<Appointment>? past,
    List<Appointment>? all,
    bool? isLoading,
  }) {
    return AppointmentsState(
      tab: tab ?? this.tab,
      upcoming: upcoming ?? this.upcoming,
      past: past ?? this.past,
      all: all ?? this.all,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [tab, upcoming, past, all, isLoading];
}

class AppointmentsBloc extends Bloc<AppointmentsEvent, AppointmentsState> {
  AppointmentsBloc({
    required AppointmentRepository repository,
    required NacarClock clock,
    this.skeletonDuration = const Duration(milliseconds: 380),
  })  : _repository = repository,
        _clock = clock,
        super(
          _computeState(
            repository: repository,
            clock: clock,
            tab: AppointmentsTab.upcoming,
            isLoading: false,
          ),
        ) {
    on<AppointmentsRefreshed>((event, emit) {
      _skeletonTimer?.cancel();
      final next = _computeState(
        repository: _repository,
        clock: _clock,
        tab: state.tab,
        isLoading: event.withSkeleton && skeletonDuration > Duration.zero,
      );
      emit(next);
      if (next.isLoading) {
        _scheduleSkeletonFinish();
      }
    });

    on<AppointmentsTabChanged>((event, emit) {
      _skeletonTimer?.cancel();
      final next = _computeState(
        repository: _repository,
        clock: _clock,
        tab: event.tab,
        isLoading: event.withSkeleton && skeletonDuration > Duration.zero,
      );
      emit(next);
      if (next.isLoading) {
        _scheduleSkeletonFinish();
      }
    });

    on<AppointmentsSkeletonFinished>((event, emit) {
      emit(state.copyWith(isLoading: false));
    });
  }

  final AppointmentRepository _repository;
  final NacarClock _clock;
  final Duration skeletonDuration;
  Timer? _skeletonTimer;

  void _scheduleSkeletonFinish() {
    _skeletonTimer = Timer(skeletonDuration, () {
      if (!isClosed) {
        add(const AppointmentsSkeletonFinished());
      }
    });
  }

  static (List<Appointment>, List<Appointment>) splitAndSort(
    List<Appointment> all,
    DateTime today,
  ) {
    final upcoming = <Appointment>[];
    final past = <Appointment>[];
    for (final a in all) {
      final isUpcomingStatus = a.status == AppointmentStatus.confirmed ||
          a.status == AppointmentStatus.rescheduled;
      final isFutureOrToday = NacarDates.daysFrom(a.date, today) >= 0;
      if (isUpcomingStatus && isFutureOrToday) {
        upcoming.add(a);
      } else {
        past.add(a);
      }
    }
    upcoming.sort((a, b) => '${a.date}${a.time}'.compareTo('${b.date}${b.time}'));
    past.sort((a, b) => '${b.date}${b.time}'.compareTo('${a.date}${a.time}'));
    return (upcoming, past);
  }

  static AppointmentsState _computeState({
    required AppointmentRepository repository,
    required NacarClock clock,
    required AppointmentsTab tab,
    required bool isLoading,
  }) {
    final all = repository.getAll();
    final (upcoming, past) = splitAndSort(all, clock.today);
    return AppointmentsState(
      tab: tab,
      upcoming: upcoming,
      past: past,
      all: all,
      isLoading: isLoading,
    );
  }

  @override
  Future<void> close() {
    _skeletonTimer?.cancel();
    return super.close();
  }
}
