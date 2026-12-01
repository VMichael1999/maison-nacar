import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../core/widgets/nacar_sheets.dart';
import '../../../l10n/l10n_ext.dart';
import '../domain/auth_models.dart';
import 'auth_bloc.dart';
import 'password_reset_bloc.dart';
import 'sign_up_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController =
      TextEditingController(text: NacarUser.michaelDev.email);
  final TextEditingController _passwordController =
      TextEditingController(text: 'nacar2026');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _completeAfterAuth(String baseMessage) {
    final authBloc = context.read<AuthBloc>();
    final toast = context.read<ToastCubit>();
    final l10n = context.l10n;
    final redirect = authBloc.state.redirectAfterLogin;
    if (redirect == 'booking/confirm') {
      authBloc.add(const AuthRedirectConsumed());
      toast.show(l10n.toastLoggedInConfirmBooking);
      GoRouter.maybeOf(context)?.go('/booking');
    } else {
      toast.show(baseMessage);
      GoRouter.maybeOf(context)?.go('/home');
    }
  }

  void _submitLogin() {
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    final authBloc = context.read<AuthBloc>();
    authBloc.add(AuthLoginSubmitted(email: email, password: pass));

    if (!Validators.isValidEmail(email) || pass.length < 6) {
      context.read<ToastCubit>().show(l10n.toastLoginCheckCredentials);
      return;
    }
    _completeAfterAuth(l10n.toastLoggedIn);
  }

  void _socialLogin(String provider) {
    final l10n = context.l10n;
    context.read<AuthBloc>().add(AuthSocialLoggedIn(provider));
    _completeAfterAuth(l10n.toastLoggedInWithProvider(provider));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pearl header (height 300, bottom radius 40)
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: t.pearl,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: -50,
                        top: -40,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: NacarTokens.loginOrb1,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -30,
                        bottom: -20,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: NacarTokens.loginOrb2,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const NacarWordmark(fontSize: 19),
                          const SizedBox(height: 8),
                          Text(
                            l10n.loginTagline,
                            style: NacarTypography.script(size: 22),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Form body
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.loginTitle,
                            style: NacarTypography.cormorant(size: 34),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.loginSubtitle,
                            style: NacarTypography.jost(
                              size: 14.5,
                              color: t.ink2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          NacarTextField(
                            controller: _emailController,
                            hintText: l10n.emailPlaceholder,
                            leadingIcon: 'i-mail',
                            keyboardType: TextInputType.emailAddress,
                            hasError: authState.loginEmailError,
                          ),
                          NacarTextField(
                            controller: _passwordController,
                            hintText: l10n.passwordPlaceholder,
                            leadingIcon: 'i-lock',
                            obscureText: _obscurePassword,
                            hasError: authState.loginPasswordError,
                            trailing: GestureDetector(
                              onTap: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: NacarIcon(
                                  _obscurePassword ? 'i-eye' : 'i-eyeoff',
                                  size: 22,
                                  color: t.ink3,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () =>
                                  GoRouter.maybeOf(context)?.push('/forgot'),
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(top: 2, bottom: 14),
                                child: Text(
                                  l10n.forgotPasswordQuestion,
                                  style: NacarTypography.jost(
                                    size: 14.5,
                                    weight: FontWeight.w500,
                                    color: t.rose,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          NacarButton(
                            label: l10n.loginAction,
                            onPressed: _submitLogin,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(child: Divider(color: t.line)),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  l10n.orContinueWith,
                                  style: NacarTypography.jost(
                                    size: 13,
                                    color: t.ink3,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: t.line)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _SocialButton(
                                  iconAsset: 'assets/logo/google.png',
                                  label: l10n.google,
                                  onTap: () => _socialLogin(l10n.google),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SocialButton(
                                  iconAsset: 'assets/logo/apple.png',
                                  label: l10n.apple,
                                  onTap: () => _socialLogin(l10n.apple),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${l10n.noAccountQuestion} ',
                                  style: NacarTypography.jost(
                                    size: 14,
                                    color: t.ink2,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => GoRouter.maybeOf(context)
                                      ?.push('/signup'),
                                  child: Text(
                                    l10n.registerAction,
                                    style: NacarTypography.jost(
                                      size: 14.5,
                                      weight: FontWeight.w500,
                                      color: t.rose,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                context
                                    .read<AuthBloc>()
                                    .add(const AuthExploreAsGuest());
                                GoRouter.maybeOf(context)?.go('/home');
                              },
                              child: Text(
                                l10n.exploreAsGuest,
                                style: NacarTypography.jost(
                                  size: 14.5,
                                  weight: FontWeight.w500,
                                  color: t.ink2,
                                  decoration: TextDecoration.underline,
                                  decorationColor: t.ink2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const TopFade(),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.line),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconAsset,
              width: 18,
              height: 18,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: NacarTypography.jost(
                size: 14.5,
                weight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatelessWidget {
  const _SignUpView();

  void _handleCreate(BuildContext context) {
    final l10n = context.l10n;
    final toast = context.read<ToastCubit>();
    final (res, user) = context.read<SignUpCubit>().submit();
    switch (res) {
      case SignUpValidationResult.invalidPhoneOnly:
        toast.show(l10n.toastPhoneValidation);
      case SignUpValidationResult.invalidFields:
        toast.show(l10n.toastCompleteMarkedFields);
      case SignUpValidationResult.missingTerms:
        toast.show(l10n.toastAcceptTerms);
      case SignUpValidationResult.valid:
        final authBloc = context.read<AuthBloc>();
        final redirect = authBloc.state.redirectAfterLogin;
        authBloc.add(AuthAccountCreated(user!));
        if (redirect == 'booking/confirm') {
          authBloc.add(const AuthRedirectConsumed());
          toast.show(l10n.toastLoggedInConfirmBooking);
          GoRouter.maybeOf(context)?.go('/booking');
        } else {
          toast.show(l10n.toastAccountCreated(user.firstName));
          GoRouter.maybeOf(context)?.go('/home');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 120, 22, 40),
            child: BlocBuilder<SignUpCubit, SignUpState>(
              builder: (context, state) {
                final cubit = context.read<SignUpCubit>();
                final level = state.passwordLevel;
                final meterColor = switch (level) {
                  1 => t.danger,
                  2 => t.warn,
                  3 => t.success,
                  _ => t.line,
                };
                final meterText = state.password.isEmpty
                    ? ''
                    : switch (level) {
                        0 || 1 => l10n.passwordWeak,
                        2 => l10n.passwordMedium,
                        _ => l10n.passwordStrong,
                      };

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.signupTitle,
                      style: NacarTypography.cormorant(size: 34),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.signupSubtitle,
                      style: NacarTypography.jost(size: 14.5, color: t.ink2),
                    ),
                    const SizedBox(height: 20),
                    NacarTextField(
                      hintText: l10n.fullNamePlaceholder,
                      leadingIcon: 'i-user',
                      hasError: state.nameError,
                      onChanged: cubit.updateName,
                    ),
                    NacarTextField(
                      hintText: l10n.phonePlaceholder,
                      prefixText: l10n.phonePrefix,
                      keyboardType: TextInputType.phone,
                      hasError: state.phoneError,
                      onChanged: cubit.updatePhone,
                    ),
                    NacarTextField(
                      hintText: l10n.emailPlaceholder,
                      leadingIcon: 'i-mail',
                      keyboardType: TextInputType.emailAddress,
                      hasError: state.emailError,
                      onChanged: cubit.updateEmail,
                    ),
                    NacarTextField(
                      hintText: l10n.passwordPlaceholder,
                      leadingIcon: 'i-lock',
                      obscureText: state.obscurePassword,
                      hasError: state.passwordError,
                      onChanged: cubit.updatePassword,
                      trailing: GestureDetector(
                        onTap: cubit.toggleObscurePassword,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: NacarIcon(
                            state.obscurePassword ? 'i-eye' : 'i-eyeoff',
                            size: 22,
                            color: t.ink3,
                          ),
                        ),
                      ),
                    ),
                    // 3-level password meter
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                      child: Row(
                        children: [
                          for (var k = 0; k < 3; k++) ...[
                            if (k > 0) const SizedBox(width: 6),
                            Expanded(
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: k < level ? meterColor : t.line,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 60,
                            child: Text(
                              meterText,
                              textAlign: TextAlign.right,
                              style: NacarTypography.jost(
                                size: 12,
                                color: t.ink2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Terms checkbox
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: cubit.toggleTerms,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(2, 4, 2, 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: state.termsAccepted
                                    ? t.rose
                                    : t.transparent,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: state.termsAccepted ? t.rose : t.ink3,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: state.termsAccepted
                                  ? NacarIcon(
                                      'i-check',
                                      size: 15,
                                      color: t.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.termsText,
                                style: NacarTypography.jost(
                                  size: 13,
                                  color: t.ink2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    NacarButton(
                      label: l10n.createAccountAction,
                      onPressed: () => _handleCreate(context),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${l10n.hasAccountQuestion} ',
                            style: NacarTypography.jost(
                              size: 14,
                              color: t.ink2,
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                GoRouter.maybeOf(context)?.go('/login'),
                            child: Text(
                              l10n.loginAction,
                              style: NacarTypography.jost(
                                size: 14.5,
                                weight: FontWeight.w500,
                                color: t.rose,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const TopFade(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NacarTopBar(
              onBack: () {
                if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                  context.pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/login');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PasswordResetBloc(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final TextEditingController _emailController =
      TextEditingController(text: NacarUser.michaelDev.email);
  final List<TextEditingController> _digitControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _digitFocusNodes = List.generate(4, (_) => FocusNode());
  final TextEditingController _p1Controller = TextEditingController();
  final TextEditingController _p2Controller = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _digitFocusNodes) {
      f.dispose();
    }
    _p1Controller.dispose();
    _p2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 120, 22, 40),
            child: BlocBuilder<PasswordResetBloc, PasswordResetState>(
              builder: (context, state) {
                final bloc = context.read<PasswordResetBloc>();
                final toast = context.read<ToastCubit>();

                if (state.step == 1) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.forgotStep1Title,
                        style: NacarTypography.cormorant(size: 34),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.forgotStep1Subtitle,
                        style: NacarTypography.jost(size: 14.5, color: t.ink2),
                      ),
                      const SizedBox(height: 20),
                      NacarTextField(
                        controller: _emailController,
                        hintText: l10n.emailPlaceholder,
                        leadingIcon: 'i-mail',
                        keyboardType: TextInputType.emailAddress,
                        hasError: state.emailError,
                        onChanged: bloc.updateEmail,
                      ),
                      const SizedBox(height: 6),
                      NacarButton(
                        label: l10n.sendCodeAction,
                        onPressed: () {
                          bloc.updateEmail(_emailController.text);
                          if (!bloc.submitEmail()) {
                            toast.show(l10n.toastValidEmail);
                          }
                        },
                      ),
                    ],
                  );
                }

                if (state.step == 2) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.forgotStep2Title,
                        style: NacarTypography.cormorant(size: 34),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: NacarTypography.jost(
                            size: 14.5,
                            color: t.ink2,
                          ),
                          children: [
                            TextSpan(text: l10n.forgotStep2SubtitlePrefix),
                            TextSpan(
                              text: state.email,
                              style: NacarTypography.jost(
                                size: 14.5,
                                weight: FontWeight.w500,
                                color: t.ink,
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var k = 0; k < 4; k++) ...[
                            if (k > 0) const SizedBox(width: 12),
                            SizedBox(
                              width: 60,
                              height: 66,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: t.card,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: t.line, width: 1.5),
                                ),
                                alignment: Alignment.center,
                                child: TextField(
                                  controller: _digitControllers[k],
                                  focusNode: _digitFocusNodes[k],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  maxLength: 1,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: NacarTypography.cormorant(size: 26),
                                  decoration: const InputDecoration(
                                    counterText: '',
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (val) {
                                    bloc.updateCodeDigit(k, val);
                                    if (val.isNotEmpty && k < 3) {
                                      _digitFocusNodes[k + 1].requestFocus();
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 22),
                      NacarButton(
                        label: l10n.verifyAction,
                        onPressed:
                            state.isCodeComplete ? bloc.verifyCode : null,
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: GestureDetector(
                          onTap: state.resendSeconds > 0
                              ? null
                              : () {
                                  bloc.resendCode();
                                  toast.show(l10n.toastNewCodeSent);
                                },
                          child: Text(
                            state.resendSeconds > 0
                                ? l10n.resendCodeIn(state.resendSeconds)
                                : l10n.resendCode,
                            style: NacarTypography.jost(
                              size: 14.5,
                              weight: FontWeight.w500,
                              color: state.resendSeconds > 0 ? t.ink3 : t.rose,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.forgotStep3Title,
                      style: NacarTypography.cormorant(size: 34),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.forgotStep3Subtitle,
                      style: NacarTypography.jost(size: 14.5, color: t.ink2),
                    ),
                    const SizedBox(height: 20),
                    NacarTextField(
                      controller: _p1Controller,
                      hintText: l10n.newPasswordPlaceholder,
                      leadingIcon: 'i-lock',
                      obscureText: true,
                      hasError: state.newPasswordError,
                      onChanged: bloc.updateNewPassword,
                    ),
                    NacarTextField(
                      controller: _p2Controller,
                      hintText: l10n.repeatPasswordPlaceholder,
                      leadingIcon: 'i-lock',
                      obscureText: true,
                      hasError: state.confirmPasswordError,
                      onChanged: bloc.updateConfirmPassword,
                    ),
                    const SizedBox(height: 6),
                    NacarButton(
                      label: l10n.savePasswordAction,
                      onPressed: () {
                        final err = bloc.saveNewPassword();
                        if (err == 'strength') {
                          toast.show(l10n.toastPasswordRequirements);
                        } else if (err == 'mismatch') {
                          toast.show(l10n.toastPasswordsMismatch);
                        } else {
                          toast.show(l10n.toastPasswordUpdated);
                          GoRouter.maybeOf(context)?.go('/login');
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          const TopFade(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NacarTopBar(
              onBack: () {
                final handled = context.read<PasswordResetBloc>().goBackStep();
                if (!handled) {
                  if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                    context.pop();
                  } else {
                    GoRouter.maybeOf(context)?.go('/login');
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
