import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/validators.dart';
import '../domain/auth_models.dart';

class SignUpState extends Equatable {
  const SignUpState({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.password = '',
    this.termsAccepted = false,
    this.obscurePassword = true,
    this.nameError = false,
    this.phoneError = false,
    this.emailError = false,
    this.passwordError = false,
  });

  final String name;
  final String phone;
  final String email;
  final String password;
  final bool termsAccepted;
  final bool obscurePassword;
  final bool nameError;
  final bool phoneError;
  final bool emailError;
  final bool passwordError;

  int get passwordLevel => Validators.passwordStrength(password);

  SignUpState copyWith({
    String? name,
    String? phone,
    String? email,
    String? password,
    bool? termsAccepted,
    bool? obscurePassword,
    bool? nameError,
    bool? phoneError,
    bool? emailError,
    bool? passwordError,
  }) {
    return SignUpState(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      nameError: nameError ?? this.nameError,
      phoneError: phoneError ?? this.phoneError,
      emailError: emailError ?? this.emailError,
      passwordError: passwordError ?? this.passwordError,
    );
  }

  @override
  List<Object?> get props => [
        name,
        phone,
        email,
        password,
        termsAccepted,
        obscurePassword,
        nameError,
        phoneError,
        emailError,
        passwordError,
      ];
}

enum SignUpValidationResult {
  valid,
  invalidPhoneOnly,
  invalidFields,
  missingTerms,
}

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(const SignUpState());

  void updateName(String value) =>
      emit(state.copyWith(name: value, nameError: false));

  void updatePhone(String value) =>
      emit(state.copyWith(phone: value, phoneError: false));

  void updateEmail(String value) =>
      emit(state.copyWith(email: value, emailError: false));

  void updatePassword(String value) =>
      emit(state.copyWith(password: value, passwordError: false));

  void toggleTerms() =>
      emit(state.copyWith(termsAccepted: !state.termsAccepted));

  void toggleObscurePassword() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  (SignUpValidationResult, NacarUser?) submit() {
    final badName = !Validators.isValidFullName(state.name);
    final badPhone = !Validators.isValidPeruPhone(state.phone);
    final badEmail = !Validators.isValidEmail(state.email);
    final badPass = state.passwordLevel < 2;

    emit(
      state.copyWith(
        nameError: badName,
        phoneError: badPhone,
        emailError: badEmail,
        passwordError: badPass,
      ),
    );

    if (badName || badPhone || badEmail || badPass) {
      if (badPhone && !badName) {
        return (SignUpValidationResult.invalidPhoneOnly, null);
      }
      return (SignUpValidationResult.invalidFields, null);
    }

    if (!state.termsAccepted) {
      return (SignUpValidationResult.missingTerms, null);
    }

    final user = NacarUser(
      name: state.name.trim(),
      email: state.email.trim(),
      phone: Validators.formatPeruPhone(state.phone),
    );
    return (SignUpValidationResult.valid, user);
  }
}
