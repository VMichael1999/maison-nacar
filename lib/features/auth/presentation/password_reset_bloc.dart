import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/validators.dart';
import '../domain/auth_models.dart';

class PasswordResetState extends Equatable {
  const PasswordResetState({
    this.step = 1,
    this.email = 'michaeldev@gmail.com',
    this.codeDigits = const ['', '', '', ''],
    this.resendSeconds = 30,
    this.newPassword = '',
    this.confirmPassword = '',
    this.emailError = false,
    this.newPasswordError = false,
    this.confirmPasswordError = false,
    this.completed = false,
  });

  final int step;
  final String email;
  final List<String> codeDigits;
  final int resendSeconds;
  final String newPassword;
  final String confirmPassword;
  final bool emailError;
  final bool newPasswordError;
  final bool confirmPasswordError;
  final bool completed;

  bool get isCodeComplete => codeDigits.every((d) => d.length == 1);

  PasswordResetState copyWith({
    int? step,
    String? email,
    List<String>? codeDigits,
    int? resendSeconds,
    String? newPassword,
    String? confirmPassword,
    bool? emailError,
    bool? newPasswordError,
    bool? confirmPasswordError,
    bool? completed,
  }) {
    return PasswordResetState(
      step: step ?? this.step,
      email: email ?? this.email,
      codeDigits: codeDigits ?? this.codeDigits,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      emailError: emailError ?? this.emailError,
      newPasswordError: newPasswordError ?? this.newPasswordError,
      confirmPasswordError: confirmPasswordError ?? this.confirmPasswordError,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [
        step,
        email,
        codeDigits,
        resendSeconds,
        newPassword,
        confirmPassword,
        emailError,
        newPasswordError,
        confirmPasswordError,
        completed,
      ];
}

class PasswordResetBloc extends Cubit<PasswordResetState> {
  PasswordResetBloc()
      : super(
          PasswordResetState(email: NacarUser.michaelDev.email),
        );

  Timer? _timer;

  void reset() {
    _timer?.cancel();
    emit(PasswordResetState(email: NacarUser.michaelDev.email));
  }

  void updateEmail(String email) {
    emit(state.copyWith(email: email, emailError: false));
  }

  bool submitEmail() {
    if (!Validators.isValidEmail(state.email)) {
      emit(state.copyWith(emailError: true));
      return false;
    }
    emit(
      state.copyWith(
        step: 2,
        codeDigits: const ['', '', '', ''],
        resendSeconds: 30,
        emailError: false,
      ),
    );
    _startResendTimer();
    return true;
  }

  void updateCodeDigit(int index, String value) {
    if (index < 0 || index >= 4) return;
    final clean = Validators.digitsOnly(value);
    final digit = clean.isEmpty ? '' : clean[clean.length - 1];
    final nextDigits = List<String>.from(state.codeDigits);
    nextDigits[index] = digit;
    emit(state.copyWith(codeDigits: nextDigits));
  }

  void resendCode() {
    if (state.resendSeconds > 0) return;
    emit(state.copyWith(resendSeconds: 30));
    _startResendTimer();
  }

  void verifyCode() {
    if (!state.isCodeComplete) return;
    _timer?.cancel();
    emit(state.copyWith(step: 3));
  }

  void updateNewPassword(String value) {
    emit(state.copyWith(newPassword: value, newPasswordError: false));
  }

  void updateConfirmPassword(String value) {
    emit(state.copyWith(confirmPassword: value, confirmPasswordError: false));
  }

  /// Returns `null` on success, `'strength'` if password < 3 levels, `'mismatch'` if mismatch.
  String? saveNewPassword() {
    if (Validators.passwordStrength(state.newPassword) < 3) {
      emit(state.copyWith(newPasswordError: true));
      return 'strength';
    }
    if (state.newPassword != state.confirmPassword) {
      emit(state.copyWith(confirmPasswordError: true));
      return 'mismatch';
    }
    emit(state.copyWith(completed: true));
    return null;
  }

  /// Returns true if handled internally (moved back a step), false if caller should pop screen.
  bool goBackStep() {
    if (state.step > 1) {
      _timer?.cancel();
      emit(state.copyWith(step: state.step - 1));
      return true;
    }
    return false;
  }

  void _startResendTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (isClosed) {
        t.cancel();
        return;
      }
      final next = state.resendSeconds - 1;
      if (next <= 0) {
        t.cancel();
        emit(state.copyWith(resendSeconds: 0));
      } else {
        emit(state.copyWith(resendSeconds: next));
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
