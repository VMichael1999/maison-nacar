import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../appointments/domain/appointment.dart';
import '../../availability/data/availability_repository.dart';
import '../../availability/domain/slot_policy.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../domain/booking_draft.dart';
import '../domain/confirm_booking_use_case.dart';
import '../domain/pricing_policy.dart';

enum BookingSubmissionStatus {
  idle,
  submitting,
  confirmed,
  rescheduled,
  slotTaken,
  needsCustomerIdentity,
  needsGuaranteeCard,
  openRescheduleReviewSheet,
}

sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => const [];
}

final class BookingStarted extends BookingEvent {
  const BookingStarted([this.prefill]);

  final BookingPrefill? prefill;

  @override
  List<Object?> get props => [prefill];
}

final class BookingCategoryFiltered extends BookingEvent {
  const BookingCategoryFiltered(this.categoryId);

  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class BookingServiceSelected extends BookingEvent {
  const BookingServiceSelected(this.serviceId);

  final String serviceId;

  @override
  List<Object?> get props => [serviceId];
}

final class BookingExtraToggled extends BookingEvent {
  const BookingExtraToggled(this.extraId);

  final String extraId;

  @override
  List<Object?> get props => [extraId];
}

final class BookingStylistSelected extends BookingEvent {
  const BookingStylistSelected(this.stylist);

  final StylistChoice stylist;

  @override
  List<Object?> get props => [stylist];
}

final class BookingStylistUnlocked extends BookingEvent {
  const BookingStylistUnlocked();
}

final class BookingDateSelected extends BookingEvent {
  const BookingDateSelected(this.isoDate);

  final String isoDate;

  @override
  List<Object?> get props => [isoDate];
}

final class BookingTimeSelected extends BookingEvent {
  const BookingTimeSelected(this.time);

  final String time;

  @override
  List<Object?> get props => [time];
}

final class BookingNoteChanged extends BookingEvent {
  const BookingNoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class BookingStepRequested extends BookingEvent {
  const BookingStepRequested(this.step);

  final int step;

  @override
  List<Object?> get props => [step];
}

final class BookingNextPressed extends BookingEvent {
  const BookingNextPressed();
}

final class BookingBackPressed extends BookingEvent {
  const BookingBackPressed();
}

final class BookingConfirmSlid extends BookingEvent {
  const BookingConfirmSlid({
    this.hasCustomerIdentity = true,
    this.hasGuaranteeCard = true,
  });

  final bool hasCustomerIdentity;
  final bool hasGuaranteeCard;

  @override
  List<Object?> get props => [hasCustomerIdentity, hasGuaranteeCard];
}

final class BookingSubmissionHandled extends BookingEvent {
  const BookingSubmissionHandled();
}

class BookingAlternativeDay extends Equatable {
  const BookingAlternativeDay({
    required this.isoDate,
    required this.freeCount,
  });

  final String isoDate;
  final int freeCount;

  @override
  List<Object?> get props => [isoDate, freeCount];
}

class BookingState extends Equatable {
  const BookingState({
    required this.draft,
    required this.stepState,
    required this.maxReachedStep,
    required this.price,
    required this.durationMin,
    this.assignedStylistId,
    this.dayStrip = const [],
    this.slots = const [],
    this.alternativeDays = const [],
    this.submissionStatus = BookingSubmissionStatus.idle,
    this.slotTakenAlternatives = const [],
    this.confirmedAppointment,
  });

  final BookingDraft draft;
  final BookingStepState stepState;
  final int maxReachedStep;
  final int price;
  final int durationMin;
  final String? assignedStylistId;
  final List<DayStripItem> dayStrip;
  final List<TimeSlotInfo> slots;
  final List<BookingAlternativeDay> alternativeDays;
  final BookingSubmissionStatus submissionStatus;
  final List<String> slotTakenAlternatives;
  final Appointment? confirmedAppointment;

  int get currentStep => stepState.stepNumber;
  bool get canContinue => stepState.isValid(draft);
  List<int> get visibleSteps =>
      draft.isStylistLocked ? const [1, 3, 4] : const [1, 2, 3, 4];

  bool isStepCompleted(int step) {
    if (step >= currentStep && step > maxReachedStep) return false;
    final s = BookingStepState.forStep(step);
    return step < currentStep ? s.isValid(draft) : false;
  }

  bool canTapStep(int step) {
    if (draft.isReschedule) return false;
    if (step == currentStep) return false;
    if (step > maxReachedStep && step > currentStep) return false;
    return BookingStepState.forStep(step).isValid(draft);
  }

  List<TimeSlotInfo> get morningSlots =>
      slots.where((s) => s.period == SlotPeriod.morning).toList();

  List<TimeSlotInfo> get afternoonSlots =>
      slots.where((s) => s.period == SlotPeriod.afternoon).toList();

  List<TimeSlotInfo> get eveningSlots =>
      slots.where((s) => s.period == SlotPeriod.evening).toList();

  BookingState copyWith({
    BookingDraft? draft,
    BookingStepState? stepState,
    int? maxReachedStep,
    int? price,
    int? durationMin,
    String? Function()? assignedStylistId,
    List<DayStripItem>? dayStrip,
    List<TimeSlotInfo>? slots,
    List<BookingAlternativeDay>? alternativeDays,
    BookingSubmissionStatus? submissionStatus,
    List<String>? slotTakenAlternatives,
    Appointment? Function()? confirmedAppointment,
  }) {
    return BookingState(
      draft: draft ?? this.draft,
      stepState: stepState ?? this.stepState,
      maxReachedStep: maxReachedStep ?? this.maxReachedStep,
      price: price ?? this.price,
      durationMin: durationMin ?? this.durationMin,
      assignedStylistId: assignedStylistId != null
          ? assignedStylistId()
          : this.assignedStylistId,
      dayStrip: dayStrip ?? this.dayStrip,
      slots: slots ?? this.slots,
      alternativeDays: alternativeDays ?? this.alternativeDays,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      slotTakenAlternatives:
          slotTakenAlternatives ?? this.slotTakenAlternatives,
      confirmedAppointment: confirmedAppointment != null
          ? confirmedAppointment()
          : this.confirmedAppointment,
    );
  }

  @override
  List<Object?> get props => [
        draft,
        stepState,
        maxReachedStep,
        price,
        durationMin,
        assignedStylistId,
        dayStrip,
        slots,
        alternativeDays,
        submissionStatus,
        slotTakenAlternatives,
        confirmedAppointment,
      ];
}

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc({
    required this._catalog,
    required this._availability,
    required this._pricing,
    required this._confirmBookingUseCase,
    required this._clock,
  })  : super(
          const BookingState(
            draft: BookingDraft(),
            stepState: BookingStep1Service(),
            maxReachedStep: 1,
            price: 0,
            durationMin: 0,
          ),
        ) {
    on<BookingStarted>(_onStarted);
    on<BookingCategoryFiltered>(_onCategoryFiltered);
    on<BookingServiceSelected>(_onServiceSelected);
    on<BookingExtraToggled>(_onExtraToggled);
    on<BookingStylistSelected>(_onStylistSelected);
    on<BookingStylistUnlocked>(_onStylistUnlocked);
    on<BookingDateSelected>(_onDateSelected);
    on<BookingTimeSelected>(_onTimeSelected);
    on<BookingNoteChanged>(_onNoteChanged);
    on<BookingStepRequested>(_onStepRequested);
    on<BookingNextPressed>(_onNextPressed);
    on<BookingBackPressed>(_onBackPressed);
    on<BookingConfirmSlid>(_onConfirmSlid);
    on<BookingSubmissionHandled>(_onSubmissionHandled);
  }

  final CatalogRepository _catalog;
  final AvailabilityRepository _availability;
  final PricingPolicy _pricing;
  final ConfirmBookingUseCase _confirmBookingUseCase;
  final NacarClock _clock;

  void _onStarted(BookingStarted event, Emitter<BookingState> emit) {
    final p = event.prefill;
    if (p == null) {
      emit(_recalculate(draft: const BookingDraft(), step: 1, maxStep: 1));
      return;
    }

    final cat = p.serviceId != null
        ? _catalog.getServiceById(p.serviceId!).category
        : 'all';
    final locked =
        p.lockedStylistId ?? (p.serviceId == null ? p.stylist?.stylistId : null);

    var targetStep = p.initialStep ?? 1;
    if (p.initialStep == null) {
      if (p.mode == BookingMode.reschedule) {
        targetStep = 3;
      } else if (p.serviceId != null &&
          p.stylist != null &&
          p.date != null &&
          p.time != null) {
        targetStep = 4;
      } else if (p.serviceId != null && p.stylist != null) {
        targetStep = 3;
      } else if (p.serviceId != null) {
        targetStep = 2;
      } else {
        targetStep = 1;
      }
    }

    final draft = BookingDraft(
      serviceId: p.serviceId,
      extras: List.of(p.extras),
      stylist: p.stylist,
      lockedStylistId: locked,
      date: p.date,
      time: p.time,
      mode: p.mode,
      appointmentId: p.appointmentId,
      categoryFilter: cat,
    );

    emit(
      _recalculate(
        draft: draft,
        step: targetStep,
        maxStep: targetStep,
      ),
    );
  }

  void _onCategoryFiltered(
    BookingCategoryFiltered event,
    Emitter<BookingState> emit,
  ) {
    emit(
      _recalculate(
        draft: state.draft.copyWith(categoryFilter: event.categoryId),
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onServiceSelected(
    BookingServiceSelected event,
    Emitter<BookingState> emit,
  ) {
    if (state.draft.serviceId == event.serviceId) return;
    final newService = _catalog.getServiceById(event.serviceId);
    var nextStylist = state.draft.stylist;
    var nextLockedStylistId = state.draft.lockedStylistId;
    if (nextStylist != null && !nextStylist.isAny) {
      final st = _catalog.getStylistById(nextStylist.stylistId!);
      if (!st.categories.contains(newService.category)) {
        nextStylist = null;
        nextLockedStylistId = null;
      }
    } else if (nextLockedStylistId != null) {
      final st = _catalog.getStylistById(nextLockedStylistId);
      if (!st.categories.contains(newService.category)) {
        nextLockedStylistId = null;
        nextStylist = null;
      }
    }

    final nextDraft = state.draft.copyWith(
      serviceId: () => event.serviceId,
      extras: const [],
      stylist: () => nextStylist,
      lockedStylistId: () => nextLockedStylistId,
      time: () => null,
    );

    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onExtraToggled(
    BookingExtraToggled event,
    Emitter<BookingState> emit,
  ) {
    final nextExtras = List<String>.from(state.draft.extras);
    if (nextExtras.contains(event.extraId)) {
      nextExtras.remove(event.extraId);
    } else {
      nextExtras.add(event.extraId);
    }

    final nextDraft = state.draft.copyWith(extras: nextExtras);
    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onStylistSelected(
    BookingStylistSelected event,
    Emitter<BookingState> emit,
  ) {
    if (state.draft.stylist == event.stylist) return;
    final nextDraft = state.draft.copyWith(
      stylist: () => event.stylist,
    );
    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onStylistUnlocked(
    BookingStylistUnlocked event,
    Emitter<BookingState> emit,
  ) {
    final nextDraft = state.draft.copyWith(
      lockedStylistId: () => null,
      stylist: () => null,
    );
    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onDateSelected(
    BookingDateSelected event,
    Emitter<BookingState> emit,
  ) {
    if (_availability.policy.isClosed(event.isoDate)) return;
    final dateChanged = state.draft.date != event.isoDate;
    final nextDraft = state.draft.copyWith(
      date: () => event.isoDate,
      time: dateChanged ? () => null : null,
    );
    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
      ),
    );
  }

  void _onTimeSelected(
    BookingTimeSelected event,
    Emitter<BookingState> emit,
  ) {
    final isAvailable = state.slots.any((s) => s.hhmm == event.time);
    if (!isAvailable && state.slots.isNotEmpty) return;
    final nextDraft = state.draft.copyWith(
      time: () => event.time,
    );
    emit(
      _recalculate(
        draft: nextDraft,
        step: state.currentStep,
        maxStep: state.maxReachedStep,
        submissionStatus: BookingSubmissionStatus.idle,
      ),
    );
  }

  void _onNoteChanged(
    BookingNoteChanged event,
    Emitter<BookingState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(note: event.note),
      ),
    );
  }

  void _onStepRequested(
    BookingStepRequested event,
    Emitter<BookingState> emit,
  ) {
    final target = event.step;
    if (target < 1 || target > 4) return;
    final nextDraft = target == 2 && state.draft.isStylistLocked
        ? state.draft.copyWith(lockedStylistId: () => null)
        : state.draft;
    if (target > state.currentStep && target > state.maxReachedStep) return;
    for (var i = 1; i < target; i++) {
      if (!BookingStepState.forStep(i).isValid(nextDraft)) return;
    }
    emit(
      _recalculate(
        draft: nextDraft,
        step: target,
        maxStep: state.maxReachedStep > target ? state.maxReachedStep : target,
      ),
    );
  }

  void _onNextPressed(
    BookingNextPressed event,
    Emitter<BookingState> emit,
  ) {
    if (!state.canContinue) return;
    if (state.draft.isReschedule) {
      emit(
        state.copyWith(
          submissionStatus: BookingSubmissionStatus.openRescheduleReviewSheet,
        ),
      );
      return;
    }
    if (state.currentStep < 4) {
      final nextStep =
          (state.currentStep == 1 && state.draft.isStylistLocked)
              ? 3
              : state.currentStep + 1;
      final nextMax =
          nextStep > state.maxReachedStep ? nextStep : state.maxReachedStep;
      emit(
        _recalculate(
          draft: state.draft,
          step: nextStep,
          maxStep: nextMax,
        ),
      );
    }
  }

  void _onBackPressed(
    BookingBackPressed event,
    Emitter<BookingState> emit,
  ) {
    if (!state.draft.isReschedule && state.currentStep > 1) {
      final prevStep =
          (state.currentStep == 3 && state.draft.isStylistLocked)
              ? 1
              : state.currentStep - 1;
      emit(
        _recalculate(
          draft: state.draft,
          step: prevStep,
          maxStep: state.maxReachedStep,
        ),
      );
    }
  }

  void _onConfirmSlid(
    BookingConfirmSlid event,
    Emitter<BookingState> emit,
  ) {
    if (!state.draft.isReschedule) {
      if (!event.hasCustomerIdentity) {
        emit(
          state.copyWith(
            submissionStatus: BookingSubmissionStatus.needsCustomerIdentity,
          ),
        );
        return;
      }
      if (!event.hasGuaranteeCard) {
        emit(
          state.copyWith(
            submissionStatus: BookingSubmissionStatus.needsGuaranteeCard,
          ),
        );
        return;
      }
    }

    final result = _confirmBookingUseCase.execute(state.draft);
    switch (result) {
      case ConfirmBookingSlotTaken(:final alternatives):
        final clearedDraft = state.draft.copyWith(time: () => null);
        final recalculated = _recalculate(
          draft: clearedDraft,
          step: state.currentStep,
          maxStep: state.maxReachedStep,
        );
        emit(
          recalculated.copyWith(
            submissionStatus: BookingSubmissionStatus.slotTaken,
            slotTakenAlternatives: alternatives,
          ),
        );
      case ConfirmBookingSuccess(:final appointment):
        emit(
          state.copyWith(
            submissionStatus: state.draft.isReschedule
                ? BookingSubmissionStatus.rescheduled
                : BookingSubmissionStatus.confirmed,
            confirmedAppointment: () => appointment,
          ),
        );
    }
  }

  void _onSubmissionHandled(
    BookingSubmissionHandled event,
    Emitter<BookingState> emit,
  ) {
    emit(state.copyWith(submissionStatus: BookingSubmissionStatus.idle));
  }

  BookingState _recalculate({
    required BookingDraft draft,
    required int step,
    required int maxStep,
    BookingSubmissionStatus submissionStatus = BookingSubmissionStatus.idle,
  }) {
    if (draft.serviceId == null) {
      return BookingState(
        draft: draft,
        stepState: BookingStepState.forStep(step),
        maxReachedStep: maxStep,
        price: 0,
        durationMin: 0,
        submissionStatus: submissionStatus,
      );
    }

    final service = _catalog.getServiceById(draft.serviceId!);
    final effectiveStylistForPricing = draft.stylist ??
        (draft.lockedStylistId != null
            ? StylistChoice.specific(draft.lockedStylistId!)
            : StylistChoice.any);

    final price = _pricing.totalPrice(
      service: service,
      stylistChoice: effectiveStylistForPricing,
      extraIds: draft.extras,
    );
    final durationMin = _pricing.totalDurationMin(
      service: service,
      extraIds: draft.extras,
    );

    final effectiveStylistForSlots = draft.stylist ?? StylistChoice.any;
    final today = _clock.today;
    final stripLength = draft.date != null
        ? (NacarDates.daysFrom(draft.date!, today) + 4).clamp(21, 90)
        : 21;
    final rawDays = List.generate(
      stripLength,
      (i) => NacarDates.toIso(NacarDates.addDays(today, i)),
    );

    String? selectedDate = draft.date;
    if (step >= 3 || selectedDate != null) {
      if (selectedDate == null || _availability.policy.isClosed(selectedDate)) {
        // Default date: first day with >= 4 free slots; otherwise first day with >= 1; fallback days[1]
        String? firstWith4;
        String? firstWithAny;
        for (final d in rawDays) {
          final sl = _availability.slotsFor(
            isoDate: d,
            service: service,
            stylistChoice: effectiveStylistForSlots,
            durationMin: durationMin,
            ignoreAppointmentCode:
                draft.isReschedule ? draft.appointmentId : null,
          );
          if (sl != null && sl.isNotEmpty) {
            firstWithAny ??= d;
            if (sl.length >= 4) {
              firstWith4 = d;
              break;
            }
          }
        }
        selectedDate = firstWith4 ?? firstWithAny ?? rawDays[1];
      }
    }

    final dayStrip = <DayStripItem>[];
    for (final d in rawDays) {
      final sl = _availability.slotsFor(
        isoDate: d,
        service: service,
        stylistChoice: effectiveStylistForSlots,
        durationMin: durationMin,
        ignoreAppointmentCode: draft.isReschedule ? draft.appointmentId : null,
      );
      dayStrip.add(
        DayStripItem(
          isoDate: d,
          isClosed: sl == null,
          freeCount: sl?.length ?? 0,
        ),
      );
    }

    final slots = selectedDate != null
        ? (_availability.slotsFor(
              isoDate: selectedDate,
              service: service,
              stylistChoice: effectiveStylistForSlots,
              durationMin: durationMin,
              ignoreAppointmentCode:
                  draft.isReschedule ? draft.appointmentId : null,
            ) ??
            const <TimeSlotInfo>[])
        : const <TimeSlotInfo>[];

    var selectedTime = draft.time;
    if (selectedTime != null && selectedDate != null) {
      final stillFits = slots.any((s) => s.hhmm == selectedTime);
      if (!stillFits) {
        selectedTime = null;
      }
    }

    final alternativeDays = <BookingAlternativeDay>[];
    if (selectedDate != null && slots.isEmpty) {
      for (final item in dayStrip) {
        if (item.isoDate.compareTo(selectedDate) > 0 && item.freeCount > 0) {
          alternativeDays.add(
            BookingAlternativeDay(
              isoDate: item.isoDate,
              freeCount: item.freeCount,
            ),
          );
          if (alternativeDays.length >= 3) break;
        }
      }
    }

    String? assignedStylistId;
    if (draft.stylist != null) {
      if (!draft.stylist!.isAny) {
        assignedStylistId = draft.stylist!.stylistId;
      } else if (selectedDate != null && selectedTime != null) {
        assignedStylistId = _availability.assignStylistFor(
          isoDate: selectedDate,
          minutes: NacarDates.toMin(selectedTime),
          service: service,
          stylistChoice: StylistChoice.any,
          durationMin: durationMin,
          ignoreAppointmentCode:
              draft.isReschedule ? draft.appointmentId : null,
        );
      }
    }

    final updatedDraft = draft.copyWith(
      date: () => selectedDate,
      time: () => selectedTime,
    );

    return BookingState(
      draft: updatedDraft,
      stepState: BookingStepState.forStep(step),
      maxReachedStep: maxStep,
      price: price,
      durationMin: durationMin,
      assignedStylistId: assignedStylistId,
      dayStrip: dayStrip,
      slots: slots,
      alternativeDays: alternativeDays,
      submissionStatus: submissionStatus,
      confirmedAppointment: state.confirmedAppointment,
    );
  }
}
