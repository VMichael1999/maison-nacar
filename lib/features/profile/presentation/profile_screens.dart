import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../core/widgets/nacar_sheets.dart';
import '../../../l10n/l10n_ext.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../appointments/presentation/appointments_bloc.dart';
import '../../auth/domain/auth_models.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../notifications/presentation/notifications_cubit.dart';
import '../../payment/presentation/guarantee_cards_cubit.dart';
import '../../stylist/presentation/favorites_cubit.dart';
import 'profile_cubits.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openUserDataSheet(BuildContext context, NacarUser user) {
    final t = context.tokens;
    final l10n = context.l10n;
    showNacarSheet<void>(
      context: context,
      builder: (_) => InfoSheet(
        title: l10n.myDataRow,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
                boxShadow: NacarTokens.cardShadow,
              ),
              child: Column(
                children: [
                  _DataRow(
                    icon: 'i-user',
                    label: l10n.nameLabel,
                    value: user.name,
                  ),
                  Divider(height: 1, color: t.line),
                  _DataRow(
                    icon: 'i-phone',
                    label: l10n.phonePlaceholder,
                    value: '${l10n.phonePrefix} ${user.phone}',
                  ),
                  Divider(height: 1, color: t.line),
                  _DataRow(
                    icon: 'i-mail',
                    label: l10n.emailPlaceholder,
                    value: user.email,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: NacarIcon('i-info', size: 17, color: t.ink3),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.phoneChangeVerificationNote,
                    style: NacarTypography.jost(size: 13, color: t.ink2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final toast = context.read<ToastCubit>();

    final authState = context.watch<AuthBloc>().state;
    final apState = context.watch<AppointmentsBloc>().state;
    final favs = context.watch<FavoritesCubit>().state;
    final cardsState = context.watch<GuaranteeCardsCubit>().state;
    final remState = context.watch<ReminderPrefsCubit>().state;

    final user = authState.user;
    final defaultCard =
        cardsState.defaultCardFor(isLoggedIn: authState.isLoggedIn);

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 54, 0, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: Text(
                    l10n.profileTitle,
                    style: NacarTypography.cormorant(size: 34),
                  ),
                ),

                // Profile header
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: t.pearl,
                          border: Border.all(color: t.line),
                        ),
                        alignment: Alignment.center,
                        child: user != null
                            ? Text(
                                user.initials,
                                style: NacarTypography.cormorant(
                                  size: 30,
                                  color: t.rose2,
                                ),
                              )
                            : NacarIcon('i-user', size: 28, color: t.rose2),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: user != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: NacarTypography.cormorant(size: 26),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${l10n.phonePrefix} ${user.phone}\n${user.email}',
                                    style: NacarTypography.jost(
                                      size: 13.5,
                                      color: t.ink2,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.guestLabel,
                                    style: NacarTypography.cormorant(size: 26),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.guestProfileSubtitle,
                                    style: NacarTypography.jost(
                                      size: 13.5,
                                      color: t.ink2,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),

                // Stats or Guest Login CTA
                if (user != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            value: '${apState.activeCount}',
                            label: l10n.statAppointments,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            value: '${favs.length}',
                            label: l10n.statFavorites,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            value: '${apState.ratedCount}',
                            label: l10n.statReviews,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Account menu list
                  _ProfileMenuCard(
                    children: [
                      _ProfileMenuRow(
                        icon: 'i-user',
                        title: l10n.myDataRow,
                        onTap: () => _openUserDataSheet(context, user),
                      ),
                      _ProfileMenuRow(
                        icon: 'i-heart',
                        title: l10n.favoriteStylistsRow,
                        trailingValue: '${favs.length}',
                        onTap: () =>
                            GoRouter.maybeOf(context)?.push('/favorites'),
                      ),
                      _ProfileMenuRow(
                        icon: 'i-card',
                        title: l10n.guaranteeCardsRow,
                        trailingValue: defaultCard != null
                            ? '${defaultCard.brand} •••• ${defaultCard.last4}'
                            : l10n.noneLabel,
                        onTap: () => GoRouter.maybeOf(context)?.push('/cards'),
                      ),
                    ],
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Column(
                      children: [
                        NacarButton(
                          label: l10n.loginAction,
                          onPressed: () =>
                              GoRouter.maybeOf(context)?.push('/login'),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () =>
                              GoRouter.maybeOf(context)?.push('/signup'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              l10n.createAccountAction,
                              style: NacarTypography.jost(
                                size: 14.5,
                                weight: FontWeight.w500,
                                color: t.rose,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Reminder toggles card
                _ProfileMenuCard(
                  children: [
                    _ProfileToggleRow(
                      icon: 'i-bell',
                      title: l10n.reminder1DayTitle,
                      subtitle: l10n.reminder1DaySubtitle,
                      value: remState.dayBefore,
                      onToggle: () {
                        final on = context
                            .read<ReminderPrefsCubit>()
                            .toggleDayBefore();
                        toast.show(
                          on ? l10n.toastEnabled : l10n.toastDisabled,
                        );
                      },
                    ),
                    _ProfileToggleRow(
                      icon: 'i-bell',
                      title: l10n.reminder2HoursTitle,
                      subtitle: l10n.reminder2HoursSubtitle,
                      value: remState.twoHoursBefore,
                      onToggle: () {
                        final on = context
                            .read<ReminderPrefsCubit>()
                            .toggleTwoHoursBefore();
                        toast.show(
                          on ? l10n.toastEnabled : l10n.toastDisabled,
                        );
                      },
                    ),
                    _ProfileToggleRow(
                      icon: 'i-gift',
                      title: l10n.promotionsPrefTitle,
                      subtitle: l10n.promotionsPrefSubtitle,
                      value: remState.promotions,
                      onToggle: () {
                        final on = context
                            .read<ReminderPrefsCubit>()
                            .togglePromotions();
                        toast.show(
                          on ? l10n.toastEnabled : l10n.toastDisabled,
                        );
                      },
                    ),
                  ],
                ),

                // Salon & policy card
                _ProfileMenuCard(
                  children: [
                    _ProfileMenuRow(
                      icon: 'i-store',
                      title: l10n.theSalonRow,
                      subtitle: l10n.theSalonSubtitle,
                      onTap: () => GoRouter.maybeOf(context)?.push('/salon'),
                    ),
                    _ProfileMenuRow(
                      icon: 'i-shield',
                      title: l10n.cancellationPolicyRow,
                      onTap: () {
                        showNacarSheet<void>(
                          context: context,
                          builder: (_) => const PolicySheet(),
                        );
                      },
                    ),
                    _ProfileMenuRow(
                      icon: 'i-chat',
                      title: l10n.whatsappHelpRow,
                      onTap: () => toast.show(l10n.toastOpeningWhatsapp),
                    ),
                  ],
                ),

                // Logout card
                if (user != null)
                  _ProfileMenuCard(
                    children: [
                      _ProfileMenuRow(
                        icon: 'i-logout',
                        title: l10n.logoutRow,
                        isDanger: true,
                        showChevron: false,
                        onTap: () {
                          context.read<AuthBloc>().add(const AuthLoggedOut());
                          toast.show(l10n.toastLoggedOut);
                          GoRouter.maybeOf(context)?.go('/login');
                        },
                      ),
                    ],
                  ),

                const SizedBox(height: 18),
                Center(
                  child: Text(
                    l10n.versionFooter,
                    style: NacarTypography.jost(
                      size: 12,
                      color: t.ink3,
                    ),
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

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
      child: Row(
        children: [
          NacarIcon(icon, size: 20, color: t.ink2),
          const SizedBox(width: 12),
          Text(
            label,
            style: NacarTypography.jost(size: 14.5, color: t.ink2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: NacarTypography.jost(size: 14.5, weight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: NacarTypography.cormorant(size: 26, height: 1.0),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: NacarTypography.jost(size: 12.5, color: t.ink2),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuCard extends StatelessWidget {
  const _ProfileMenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 18, 22, 0),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.isDanger = false,
    this.showChevron = true,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final bool isDanger;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final iconBg = isDanger ? t.dangerSoft : t.roseSoft;
    final iconColor = isDanger ? t.danger : t.rose;
    final textColor = isDanger ? t.danger : t.ink;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: NacarIcon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NacarTypography.jost(size: 15, color: textColor),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: NacarTypography.jost(size: 12.5, color: t.ink2),
                    ),
                ],
              ),
            ),
            if (trailingValue != null) ...[
              Text(
                trailingValue!,
                style: NacarTypography.jost(size: 13.5, color: t.ink2),
              ),
              const SizedBox(width: 8),
            ],
            if (showChevron) NacarIcon('i-chev', size: 20, color: t.ink3),
          ],
        ),
      ),
    );
  }
}

class _ProfileToggleRow extends StatelessWidget {
  const _ProfileToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onToggle,
  });

  final String icon;
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: t.roseSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: NacarIcon(icon, size: 19, color: t.rose),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NacarTypography.jost(size: 15),
                ),
                Text(
                  subtitle,
                  style: NacarTypography.jost(size: 12.5, color: t.ink2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? t.rose : t.toggleOffBg,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GuaranteeCardsScreen extends StatelessWidget {
  const GuaranteeCardsScreen({super.key});

  void _openAddCard(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final cardsCubit = context.read<GuaranteeCardsCubit>();
    final toast = context.read<ToastCubit>();
    final l10n = context.l10n;

    showNacarSheet<bool>(
      context: context,
      builder: (_) => AddCardSheet(
        initialHolderName: authState.user?.name ?? authState.guest?.name ?? '',
        onSubmit: (number, expiry, cvv, _) {
          final ok = cardsCubit.validateAndAddCard(
            isLoggedIn: authState.isLoggedIn,
            number: number,
            expiry: expiry,
            cvv: cvv,
          );
          if (ok) {
            toast.show(l10n.toastCardSaved);
          }
          return ok;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final authState = context.watch<AuthBloc>().state;
    final holderName = authState.displayName;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 116, 22, 60),
            child: BlocBuilder<GuaranteeCardsCubit, GuaranteeCardsState>(
              builder: (context, state) {
                final cards = state.cardsFor(isLoggedIn: authState.isLoggedIn);
                return Column(
                  children: [
                    if (cards.isEmpty)
                      EmptyState(
                        iconName: 'i-card',
                        title: l10n.noCardsTitle,
                        subtitle: l10n.noCardsSubtitle,
                      )
                    else
                      for (var i = 0; i < cards.length; i++)
                        _PaymentCardVisual(
                          card: cards[i],
                          holderName: holderName,
                          onTap: () {
                            context.read<GuaranteeCardsCubit>().selectDefault(
                                  isLoggedIn: authState.isLoggedIn,
                                  index: i,
                                );
                            context
                                .read<ToastCubit>()
                                .show(l10n.toastDefaultCardUpdated);
                          },
                        ),
                    const SizedBox(height: 6),
                    NacarButton(
                      label: l10n.addCardTitle,
                      style: NacarButtonStyle.soft,
                      leadingIcon: 'i-plus',
                      onPressed: () => _openAddCard(context),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: t.goldSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: NacarIcon(
                              'i-shield',
                              size: 20,
                              color: t.goldLockText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.cardsGuaranteeExplanation,
                              style: NacarTypography.jost(
                                size: 13.5,
                                color: t.goldLockText,
                                height: 1.45,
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
              title: l10n.cardsScreenTitle,
              onBack: () {
                if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                  context.pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/profile');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCardVisual extends StatelessWidget {
  const _PaymentCardVisual({
    required this.card,
    required this.holderName,
    required this.onTap,
  });

  final GuaranteeCard card;
  final String holderName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final gradient = card.isVisaStyle
        ? NacarTokens.visaCardGradient
        : NacarTokens.mastercardCardGradient;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 176,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        card.brand,
                        style: NacarTypography.jost(
                          size: 18,
                          weight: FontWeight.w600,
                          style: FontStyle.italic,
                          color: t.white,
                        ),
                      ),
                      Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: card.isDefault
                              ? t.white.withValues(alpha: 0.18)
                              : t.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: card.isDefault
                              ? null
                              : Border.all(
                                  color: t.white.withValues(alpha: 0.35),
                                ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          card.isDefault
                              ? l10n.defaultCardBadge
                              : l10n.useThisCardBadge,
                          style: NacarTypography.jost(
                            size: 11.5,
                            color: t.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '•••• •••• •••• ${card.last4}',
                    style: NacarTypography.jost(
                      size: 20,
                      weight: FontWeight.w500,
                      color: t.white,
                      letterSpacing: 2.8,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        holderName,
                        style: NacarTypography.jost(
                          size: 12.5,
                          color: t.white.withValues(alpha: 0.85),
                        ),
                      ),
                      Text(
                        l10n.expiresLabel(card.expiry),
                        style: NacarTypography.jost(
                          size: 12.5,
                          color: t.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.appointments,
  });

  final AppointmentRepository appointments;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 116, 22, 60),
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state.items.isEmpty) {
                  return EmptyState(
                    iconName: 'i-bell',
                    title: l10n.allCaughtUpTitle,
                    subtitle: l10n.allCaughtUpSubtitle,
                  );
                }

                return Column(
                  children: [
                    for (final n in state.items)
                      _NotificationTile(
                        notification: n,
                        onTap: () {
                          context.read<NotificationsCubit>().markAsRead(n.id);
                          switch (n.targetType) {
                            case NotificationTargetType.none:
                              break;
                            case NotificationTargetType.appointmentDetail:
                              if (n.targetId != null) {
                                GoRouter.maybeOf(context)
                                    ?.push('/appointments/${n.targetId}');
                              }
                            case NotificationTargetType.rateVisit:
                              if (n.targetId != null) {
                                final ap = appointments.getByCode(n.targetId!);
                                if (ap != null && ap.isRated) {
                                  GoRouter.maybeOf(context)
                                      ?.push('/appointments/${n.targetId}');
                                } else {
                                  GoRouter.maybeOf(context)
                                      ?.push('/rate/${n.targetId}');
                                }
                              }
                            case NotificationTargetType.serviceDetail:
                              if (n.targetId != null) {
                                GoRouter.maybeOf(context)
                                    ?.push('/services/${n.targetId}');
                              }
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
              title: l10n.notificationsTitle,
              onBack: () {
                if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                  context.pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/home');
                }
              },
              trailing: NacarIconButton(
                iconName: 'i-check',
                ghost: true,
                semanticLabel: l10n.markAllAsRead,
                onPressed: () {
                  context.read<NotificationsCubit>().markAllAsRead();
                  context.read<ToastCubit>().show(l10n.toastMarkedAllRead);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final NacarNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (iconBg, iconColor) = switch (notification.accent) {
      NotificationAccent.rose => (t.roseSoft, t.rose),
      NotificationAccent.gold => (t.goldSoft, t.gold),
      NotificationAccent.success => (t.successSoft, t.success),
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: NacarIcon(
                    notification.icon,
                    size: 22,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: NacarTypography.jost(
                            size: 14.5,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          notification.subtitle,
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          notification.when,
                          style: NacarTypography.jost(
                            size: 12,
                            color: t.ink3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (notification.unread)
              Positioned(
                top: 4,
                right: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.rose,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SalonScreen extends StatelessWidget {
  const SalonScreen({
    super.key,
    required this.clock,
  });

  final NacarClock clock;

  static const String _waveSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 440 300" preserveAspectRatio="none">'
      '<path d="M0 220 C 120 160, 260 280, 440 190 L440 300 L0 300Z" fill="#ffffff" opacity="0.5"/>'
      '<path d="M0 250 C 160 200, 280 300, 440 230 L440 300 L0 300Z" fill="#F1DDE2" opacity="0.6"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final toast = context.read<ToastCubit>();
    final today = clock.today;
    final isOpenToday = SalonInfo.isOpenOn(today);
    final rules = [
      l10n.salonRule1,
      l10n.salonRule2,
      l10n.salonRule3,
      l10n.salonRule4,
    ];

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 300px pearl header with wave
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: t.pearl,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(36),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.5,
                          child: SvgPicture.string(
                            _waveSvg,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const NacarWordmark(fontSize: 20),
                          const SizedBox(height: 10),
                          Text(
                            l10n.salonLocationShort,
                            style: NacarTypography.script(size: 24),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      SalonMap(
                        title: l10n.salonAddressShort,
                        subtitle: l10n.salonAddressRef,
                        onDirectionsTap: () =>
                            toast.show(l10n.toastOpeningMaps),
                      ),

                      // Schedule
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.scheduleTitle,
                            style: NacarTypography.cormorant(size: 22),
                          ),
                          NacarTag(
                            label: isOpenToday
                                ? l10n.openTodayBadge
                                : l10n.closedTodayBadge,
                            variant: isOpenToday
                                ? NacarTagVariant.ok
                                : NacarTagVariant.bad,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.card,
                          borderRadius: BorderRadius.circular(
                            NacarTokens.cardRadius,
                          ),
                          boxShadow: NacarTokens.cardShadow,
                        ),
                        child: Column(
                          children: [
                            for (var i = 0;
                                i < SalonInfo.schedule.length;
                                i++) ...[
                              if (i > 0) Divider(height: 1, color: t.line),
                              Builder(
                                builder: (context) {
                                  final row = SalonInfo.schedule[i];
                                  final isTodayRow = row.isToday(today);
                                  final style = NacarTypography.jost(
                                    size: 14.5,
                                    weight: isTodayRow
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: isTodayRow ? t.rose2 : t.ink,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(row.daysLabel, style: style),
                                        Text(row.hoursLabel, style: style),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Contact
                      const SizedBox(height: 28),
                      Text(
                        l10n.contactTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      const SizedBox(height: 12),
                      ActionTriplet(
                        firstIcon: 'i-chat',
                        firstLabel: l10n.whatsappAction,
                        onFirstTap: () => toast.show(l10n.toastOpeningWhatsapp),
                        secondIcon: 'i-phone',
                        secondLabel: l10n.callAction,
                        onSecondTap: () => toast.show(l10n.toastCallingSalon),
                        thirdIcon: 'i-mail',
                        thirdLabel: l10n.emailAction,
                        onThirdTap: () => toast.show(l10n.toastOpeningEmail),
                      ),

                      // Before your visit
                      const SizedBox(height: 28),
                      Text(
                        l10n.beforeYourVisitTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      const SizedBox(height: 10),
                      for (final rule in rules)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: NacarIcon(
                                  'i-spark',
                                  size: 18,
                                  color: t.gold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  rule,
                                  style: NacarTypography.jost(
                                    size: 14.5,
                                    color: t.ink2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const TopFade(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NacarTopBar(
              transparentBackground: true,
              onBack: () {
                if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                  context.pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/home');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
