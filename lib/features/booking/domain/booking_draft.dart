import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../catalog/domain/catalog_models.dart';

enum BookingMode {
  create,
  reschedule,
}

@immutable
class BookingPrefill extends Equatable {
  const BookingPrefill({
    this.serviceId,
    this.extras = const [],
    this.stylist,
    this.lockedStylistId,
    this.date,
    this.time,
    this.mode = BookingMode.create,
    this.appointmentId,
    this.initialStep,
  });

  final String? serviceId;
  final List<String> extras;
  final StylistChoice? stylist;
  final String? lockedStylistId;
  final String? date;
  final String? time;
  final BookingMode mode;
  final String? appointmentId;
  final int? initialStep;

  @override
  List<Object?> get props => [
        serviceId,
        extras,
        stylist,
        lockedStylistId,
        date,
        time,
        mode,
        appointmentId,
        initialStep,
      ];
}

@immutable
class BookingDraft extends Equatable {
  const BookingDraft({
    this.serviceId,
    this.extras = const [],
    this.stylist,
    this.date,
    this.time,
    this.note = '',
    this.mode = BookingMode.create,
    this.appointmentId,
    this.lockedStylistId,
    this.categoryFilter = 'all',
  });

  final String? serviceId;
  final List<String> extras;
  final StylistChoice? stylist;
  final String? date;
  final String? time;
  final String note;
  final BookingMode mode;
  final String? appointmentId;
  final String? lockedStylistId;
  final String categoryFilter;

  bool get isReschedule => mode == BookingMode.reschedule;
  bool get isStylistLocked => lockedStylistId != null;

  BookingDraft copyWith({
    String? Function()? serviceId,
    List<String>? extras,
    StylistChoice? Function()? stylist,
    String? Function()? date,
    String? Function()? time,
    String? note,
    BookingMode? mode,
    String? Function()? appointmentId,
    String? Function()? lockedStylistId,
    String? categoryFilter,
  }) {
    return BookingDraft(
      serviceId: serviceId != null ? serviceId() : this.serviceId,
      extras: extras ?? this.extras,
      stylist: stylist != null ? stylist() : this.stylist,
      date: date != null ? date() : this.date,
      time: time != null ? time() : this.time,
      note: note ?? this.note,
      mode: mode ?? this.mode,
      appointmentId:
          appointmentId != null ? appointmentId() : this.appointmentId,
      lockedStylistId:
          lockedStylistId != null ? lockedStylistId() : this.lockedStylistId,
      categoryFilter: categoryFilter ?? this.categoryFilter,
    );
  }

  @override
  List<Object?> get props => [
        serviceId,
        extras,
        stylist,
        date,
        time,
        note,
        mode,
        appointmentId,
        lockedStylistId,
        categoryFilter,
      ];
}

/// Sealed state class hierarchy for the 4 steps of the booking wizard (State pattern).
sealed class BookingStepState extends Equatable {
  const BookingStepState();

  int get stepNumber;
  bool isValid(BookingDraft draft);
  String buttonLabel(BookingDraft draft);

  static BookingStepState forStep(int step) {
    return switch (step) {
      1 => const BookingStep1Service(),
      2 => const BookingStep2Stylist(),
      3 => const BookingStep3DateTime(),
      _ => const BookingStep4Confirm(),
    };
  }
}

final class BookingStep1Service extends BookingStepState {
  const BookingStep1Service();

  @override
  int get stepNumber => 1;

  @override
  bool isValid(BookingDraft draft) => draft.serviceId != null;

  @override
  String buttonLabel(BookingDraft draft) => 'Continuar';

  @override
  List<Object?> get props => const [1];
}

final class BookingStep2Stylist extends BookingStepState {
  const BookingStep2Stylist();

  @override
  int get stepNumber => 2;

  @override
  bool isValid(BookingDraft draft) =>
      draft.serviceId != null && draft.stylist != null;

  @override
  String buttonLabel(BookingDraft draft) => 'Continuar';

  @override
  List<Object?> get props => const [2];
}

final class BookingStep3DateTime extends BookingStepState {
  const BookingStep3DateTime();

  @override
  int get stepNumber => 3;

  @override
  bool isValid(BookingDraft draft) =>
      draft.serviceId != null &&
      draft.stylist != null &&
      draft.date != null &&
      draft.time != null;

  @override
  String buttonLabel(BookingDraft draft) =>
      draft.isReschedule ? 'Revisar cambio' : 'Continuar';

  @override
  List<Object?> get props => const [3];
}

final class BookingStep4Confirm extends BookingStepState {
  const BookingStep4Confirm();

  @override
  int get stepNumber => 4;

  @override
  bool isValid(BookingDraft draft) =>
      draft.serviceId != null &&
      draft.stylist != null &&
      draft.date != null &&
      draft.time != null;

  @override
  String buttonLabel(BookingDraft draft) => 'Confirmar reserva';

  @override
  List<Object?> get props => const [4];
}
