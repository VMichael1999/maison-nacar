import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import 'nacar_common_widgets.dart';

class ToastAction {
  const ToastAction({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;
}

class ToastMessage extends Equatable {
  const ToastMessage({
    required this.id,
    required this.message,
    this.action,
  });

  final int id;
  final String message;
  final ToastAction? action;

  @override
  List<Object?> get props => [id, message, action?.label];
}

class ToastCubit extends Cubit<ToastMessage?> {
  ToastCubit() : super(null);

  Timer? _timer;
  int _seq = 0;

  void show(String message, {ToastAction? action}) {
    _timer?.cancel();
    final msg = ToastMessage(
      id: ++_seq,
      message: message,
      action: action,
    );
    emit(msg);
    final duration = action != null
        ? const Duration(milliseconds: 3800)
        : const Duration(milliseconds: 2600);
    _timer = Timer(duration, () {
      if (!isClosed && state?.id == msg.id) {
        emit(null);
      }
    });
  }

  void dismiss() {
    _timer?.cancel();
    if (!isClosed) {
      emit(null);
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

class AppToast extends StatelessWidget {
  const AppToast({
    super.key,
    required this.toast,
    required this.onDismiss,
  });

  final ToastMessage toast;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: t.ink,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: t.ink.withValues(alpha: 0.45),
                offset: const Offset(0, 16),
                blurRadius: 30,
                spreadRadius: -14,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  toast.message,
                  style: NacarTypography.jost(
                    size: 14,
                    color: t.white,
                  ),
                ),
              ),
              if (toast.action != null) ...[
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    final callback = toast.action!.onPressed;
                    onDismiss();
                    callback();
                  },
                  child: Text(
                    toast.action!.label,
                    style: NacarTypography.jost(
                      size: 14,
                      weight: FontWeight.w600,
                      color: t.toastActionColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppToastHost extends StatelessWidget {
  const AppToastHost({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ToastCubit, ToastMessage?>(
      builder: (context, toast) {
        if (toast == null) return const SizedBox.shrink();
        return Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: AppToast(
            toast: toast,
            onDismiss: () => context.read<ToastCubit>().dismiss(),
          ),
        );
      },
    );
  }
}

class ConnectivityState extends Equatable {
  const ConnectivityState({
    this.isOffline = false,
    this.isRetrying = false,
  });

  final bool isOffline;
  final bool isRetrying;

  ConnectivityState copyWith({
    bool? isOffline,
    bool? isRetrying,
  }) {
    return ConnectivityState(
      isOffline: isOffline ?? this.isOffline,
      isRetrying: isRetrying ?? this.isRetrying,
    );
  }

  @override
  List<Object?> get props => [isOffline, isRetrying];
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit() : super(const ConnectivityState());

  void setOffline(bool offline) {
    emit(state.copyWith(isOffline: offline, isRetrying: false));
  }

  void toggleOffline() => setOffline(!state.isOffline);

  Future<bool> retry() async {
    if (state.isRetrying) return !state.isOffline;
    emit(state.copyWith(isRetrying: true));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!isClosed) {
      emit(state.copyWith(isRetrying: false));
    }
    return !state.isOffline;
  }
}

class OfflineView extends StatelessWidget {
  const OfflineView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, state) {
        if (!state.isOffline) return const SizedBox.shrink();
        return Positioned.fill(
          child: ColoredBox(
            color: t.bg,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EmptyState(
                      iconName: 'i-wifi',
                      title: l10n.offlineTitle,
                      subtitle: l10n.offlineSubtitle,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: NacarButton(
                        label: l10n.retry,
                        isLoading: state.isRetrying,
                        onPressed: () async {
                          final toastCubit = context.read<ToastCubit>();
                          final stillOfflineMsg = l10n.toastStillOffline;
                          final online =
                              await context.read<ConnectivityCubit>().retry();
                          if (!online) {
                            toastCubit.show(stillOfflineMsg);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
