import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../core/utils/validators.dart';
import '../domain/auth_models.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

final class AuthOnboardingCompleted extends AuthEvent {
  const AuthOnboardingCompleted();
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class AuthSocialLoggedIn extends AuthEvent {
  const AuthSocialLoggedIn(this.provider);

  final String provider;

  @override
  List<Object?> get props => [provider];
}

final class AuthAccountCreated extends AuthEvent {
  const AuthAccountCreated(this.user);

  final NacarUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthExploreAsGuest extends AuthEvent {
  const AuthExploreAsGuest();
}

final class AuthGuestDetailsSaved extends AuthEvent {
  const AuthGuestDetailsSaved(this.guest);

  final Guest guest;

  @override
  List<Object?> get props => [guest];
}

final class AuthRedirectRequested extends AuthEvent {
  const AuthRedirectRequested(this.route);

  final String? route;

  @override
  List<Object?> get props => [route];
}

final class AuthRedirectConsumed extends AuthEvent {
  const AuthRedirectConsumed();
}

final class AuthLoggedOut extends AuthEvent {
  const AuthLoggedOut();
}

final class AuthSimulatedToggleSession extends AuthEvent {
  const AuthSimulatedToggleSession();
}

class AuthState extends Equatable {
  const AuthState({
    this.user = NacarUser.michaelDev,
    this.guest,
    this.onboardingSeen = false,
    this.redirectAfterLogin,
    this.loginEmailError = false,
    this.loginPasswordError = false,
  });

  final NacarUser? user;
  final Guest? guest;
  final bool onboardingSeen;
  final String? redirectAfterLogin;
  final bool loginEmailError;
  final bool loginPasswordError;

  bool get isLoggedIn => user != null;
  bool get hasGuestInfo => guest != null;
  bool get canIdentifyCustomer => user != null || guest != null;

  String get displayName =>
      user?.name ?? guest?.name ?? NacarUser.michaelDev.name;

  AuthState copyWith({
    NacarUser? Function()? user,
    Guest? Function()? guest,
    bool? onboardingSeen,
    String? Function()? redirectAfterLogin,
    bool? loginEmailError,
    bool? loginPasswordError,
  }) {
    return AuthState(
      user: user != null ? user() : this.user,
      guest: guest != null ? guest() : this.guest,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      redirectAfterLogin: redirectAfterLogin != null
          ? redirectAfterLogin()
          : this.redirectAfterLogin,
      loginEmailError: loginEmailError ?? this.loginEmailError,
      loginPasswordError: loginPasswordError ?? this.loginPasswordError,
    );
  }

  @override
  List<Object?> get props => [
        user,
        guest,
        onboardingSeen,
        redirectAfterLogin,
        loginEmailError,
        loginPasswordError,
      ];
}

class AuthBloc extends HydratedBloc<AuthEvent, AuthState> {
  AuthBloc({AuthState? initialState}) : super(initialState ?? const AuthState()) {
    on<AuthOnboardingCompleted>((event, emit) {
      emit(state.copyWith(onboardingSeen: true));
    });

    on<AuthLoginSubmitted>((event, emit) {
      final validEmail = Validators.isValidEmail(event.email);
      final validPass = event.password.length >= 6;
      if (!validEmail || !validPass) {
        emit(
          state.copyWith(
            loginEmailError: !validEmail,
            loginPasswordError: !validPass,
          ),
        );
        return;
      }
      final loggedUser = NacarUser(
        name: NacarUser.michaelDev.name,
        email: event.email.trim(),
        phone: NacarUser.michaelDev.phone,
      );
      emit(
        state.copyWith(
          user: () => loggedUser,
          guest: () => null,
          onboardingSeen: true,
          loginEmailError: false,
          loginPasswordError: false,
        ),
      );
    });

    on<AuthSocialLoggedIn>((event, emit) {
      emit(
        state.copyWith(
          user: () => NacarUser.michaelDev,
          guest: () => null,
          onboardingSeen: true,
          loginEmailError: false,
          loginPasswordError: false,
        ),
      );
    });

    on<AuthAccountCreated>((event, emit) {
      emit(
        state.copyWith(
          user: () => event.user,
          guest: () => null,
          onboardingSeen: true,
          loginEmailError: false,
          loginPasswordError: false,
        ),
      );
    });

    on<AuthExploreAsGuest>((event, emit) {
      emit(
        state.copyWith(
          user: () => null,
          onboardingSeen: true,
          redirectAfterLogin: () => null,
          loginEmailError: false,
          loginPasswordError: false,
        ),
      );
    });

    on<AuthGuestDetailsSaved>((event, emit) {
      emit(
        state.copyWith(
          guest: () => event.guest,
        ),
      );
    });

    on<AuthRedirectRequested>((event, emit) {
      emit(
        state.copyWith(
          redirectAfterLogin: () => event.route,
        ),
      );
    });

    on<AuthRedirectConsumed>((event, emit) {
      emit(
        state.copyWith(
          redirectAfterLogin: () => null,
        ),
      );
    });

    on<AuthLoggedOut>((event, emit) {
      emit(
        state.copyWith(
          user: () => null,
          guest: () => null,
          redirectAfterLogin: () => null,
        ),
      );
    });

    on<AuthSimulatedToggleSession>((event, emit) {
      if (state.user != null) {
        emit(
          state.copyWith(
            user: () => null,
            guest: () => null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            user: () => NacarUser.michaelDev,
            guest: () => null,
          ),
        );
      }
    });
  }

  @override
  AuthState? fromJson(Map<String, dynamic> json) {
    try {
      final hasUser = json['hasUser'] as bool? ?? true;
      final userMap = json['user'] as Map<String, dynamic>?;
      final guestMap = json['guest'] as Map<String, dynamic>?;
      return AuthState(
        user: hasUser
            ? (userMap != null
                ? NacarUser.fromJson(userMap)
                : NacarUser.michaelDev)
            : null,
        guest: guestMap != null ? Guest.fromJson(guestMap) : null,
        onboardingSeen: json['onboardingSeen'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(AuthState state) {
    return {
      'hasUser': state.user != null,
      'user': state.user?.toJson(),
      'guest': state.guest?.toJson(),
      'onboardingSeen': state.onboardingSeen,
    };
  }
}
