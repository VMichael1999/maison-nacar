import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/appointment_use_cases.dart';

class ReviewState extends Equatable {
  const ReviewState({
    required this.appointmentCode,
    this.stars = 0,
    this.selectedTags = const {},
    this.comment = '',
    this.submitted = false,
  });

  final String appointmentCode;
  final int stars;
  final Set<String> selectedTags;
  final String comment;
  final bool submitted;

  bool get canSubmit => stars >= 1 && stars <= 5 && !submitted;

  static const List<String> availableTags = [
    'Resultado',
    'Puntualidad',
    'Trato',
    'Limpieza',
    'Ambiente',
    'Asesoría',
  ];

  static String ratingDescription(int stars) {
    return switch (stars) {
      1 => 'No fue lo que esperaba',
      2 => 'Puede mejorar',
      3 => 'Estuvo bien',
      4 => 'Muy buena',
      5 => '¡Me encantó!',
      _ => '',
    };
  }

  String get currentDescription => ratingDescription(stars);

  ReviewState copyWith({
    String? appointmentCode,
    int? stars,
    Set<String>? selectedTags,
    String? comment,
    bool? submitted,
  }) {
    return ReviewState(
      appointmentCode: appointmentCode ?? this.appointmentCode,
      stars: stars ?? this.stars,
      selectedTags: selectedTags ?? this.selectedTags,
      comment: comment ?? this.comment,
      submitted: submitted ?? this.submitted,
    );
  }

  @override
  List<Object?> get props => [
        appointmentCode,
        stars,
        selectedTags,
        comment,
        submitted,
      ];
}

class ReviewCubit extends Cubit<ReviewState> {
  ReviewCubit({
    required this._submitReviewUseCase,
    String initialAppointmentCode = 'MN-2207',
  })  : super(ReviewState(appointmentCode: initialAppointmentCode));

  final SubmitReviewUseCase _submitReviewUseCase;

  void startForAppointment(String appointmentCode, {int initialStars = 0}) {
    emit(
      ReviewState(
        appointmentCode: appointmentCode,
        stars: initialStars,
        selectedTags: const {},
        comment: '',
        submitted: false,
      ),
    );
  }

  void setStars(int stars) {
    if (state.submitted || stars < 1 || stars > 5) return;
    emit(state.copyWith(stars: stars));
  }

  void toggleTag(String tag) {
    if (state.submitted) return;
    final next = Set<String>.from(state.selectedTags);
    if (next.contains(tag)) {
      next.remove(tag);
    } else {
      next.add(tag);
    }
    emit(state.copyWith(selectedTags: next));
  }

  void updateComment(String value) {
    if (state.submitted) return;
    emit(state.copyWith(comment: value));
  }

  bool submit() {
    if (!state.canSubmit) return false;
    _submitReviewUseCase.execute(
      appointmentCode: state.appointmentCode,
      stars: state.stars,
    );
    emit(state.copyWith(submitted: true));
    return true;
  }
}
