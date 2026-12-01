import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CountdownState extends Equatable {
  const CountdownState({
    required this.secondsRemaining,
    this.isStopped = false,
    this.shouldNavigateHome = false,
  });

  static const int initialSeconds = 8;

  final int secondsRemaining;
  final bool isStopped;
  final bool shouldNavigateHome;

  double get progress => secondsRemaining / initialSeconds;

  CountdownState copyWith({
    int? secondsRemaining,
    bool? isStopped,
    bool? shouldNavigateHome,
  }) {
    return CountdownState(
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isStopped: isStopped ?? this.isStopped,
      shouldNavigateHome: shouldNavigateHome ?? this.shouldNavigateHome,
    );
  }

  @override
  List<Object?> get props => [
        secondsRemaining,
        isStopped,
        shouldNavigateHome,
      ];
}

class CountdownCubit extends Cubit<CountdownState> {
  CountdownCubit({this.autoStart = true})
      : super(
          const CountdownState(
            secondsRemaining: CountdownState.initialSeconds,
          ),
        ) {
    if (autoStart) {
      start();
    }
  }

  final bool autoStart;
  StreamSubscription<int>? _subscription;

  void start() {
    _subscription?.cancel();
    emit(
      const CountdownState(
        secondsRemaining: CountdownState.initialSeconds,
        isStopped: false,
        shouldNavigateHome: false,
      ),
    );
    _subscription = Stream<int>.periodic(
      const Duration(seconds: 1),
      (tick) => CountdownState.initialSeconds - 1 - tick,
    ).take(CountdownState.initialSeconds).listen((remaining) {
      if (isClosed || state.isStopped) return;
      if (remaining <= 0) {
        _subscription?.cancel();
        emit(
          state.copyWith(
            secondsRemaining: 0,
            shouldNavigateHome: true,
          ),
        );
      } else {
        emit(state.copyWith(secondsRemaining: remaining));
      }
    });
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    if (!isClosed) {
      emit(
        state.copyWith(
          isStopped: true,
          shouldNavigateHome: false,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _subscription = null;
    return super.close();
  }
}
