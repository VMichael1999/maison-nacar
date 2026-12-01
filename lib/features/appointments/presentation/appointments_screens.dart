import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/appointment_widgets.dart';
import '../../../core/widgets/illustration_factory.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../core/widgets/nacar_sheets.dart';
import '../../../l10n/l10n_ext.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../booking/domain/booking_draft.dart';
import '../../booking/presentation/booking_bloc.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../data/appointment_repository.dart';
import '../domain/appointment.dart';
import '../domain/appointment_use_cases.dart';
import '../domain/cancel_policy.dart';
import 'appointment_detail_cubit.dart';
import 'appointments_bloc.dart';
import 'review_cubit.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({
    super.key,
    required this.catalog,
    required this.illustrationFactory,
  });

  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  void _repeatAppointment(BuildContext context, Appointment ap) {
    final prefill = ap.status == AppointmentStatus.cancelled
        ? BookingPrefill(serviceId: ap.serviceId, initialStep: 2)
        : BookingPrefill(
            serviceId: ap.serviceId,
            extras: ap.extras,
            stylist: StylistChoice.specific(ap.stylistId),
            initialStep: 3,
          );
    context.read<BookingBloc>().add(BookingStarted(prefill));
    GoRouter.maybeOf(context)?.push('/booking');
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
            padding: const EdgeInsets.fromLTRB(0, 62, 0, 130),
            child: BlocBuilder<AppointmentsBloc, AppointmentsState>(
              builder: (context, state) {
                final authState = context.watch<AuthBloc>().state;
                final isUpcomingTab = state.tab == AppointmentsTab.upcoming;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
                      child: Text(
                        l10n.myAppointmentsTitle,
                        style: NacarTypography.cormorant(size: 34),
                      ),
                    ),

                    // Segmented control
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 22),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: t.chip,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SegmentButton(
                              label: l10n.upcomingTab,
                              isSelected: isUpcomingTab,
                              onTap: () => context
                                  .read<AppointmentsBloc>()
                                  .add(
                                    const AppointmentsTabChanged(
                                      AppointmentsTab.upcoming,
                                    ),
                                  ),
                            ),
                          ),
                          Expanded(
                            child: _SegmentButton(
                              label: l10n.pastTab,
                              isSelected: !isUpcomingTab,
                              onTap: () => context
                                  .read<AppointmentsBloc>()
                                  .add(
                                    const AppointmentsTabChanged(
                                      AppointmentsTab.past,
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: state.isLoading
                          ? Column(
                              children: List.generate(
                                3,
                                (_) => const NacarSkeleton(height: 110),
                              ),
                            )
                          : state.currentList.isEmpty
                              ? (isUpcomingTab
                                  ? EmptyState(
                                      iconName: 'i-cal',
                                      title: l10n.noUpcomingTitle,
                                      subtitle: authState.canIdentifyCustomer
                                          ? l10n.noUpcomingSubLogged
                                          : l10n.noUpcomingSubGuest,
                                      actionLabel: l10n.bookAppointmentAction,
                                      onAction: () {
                                        context.read<BookingBloc>().add(
                                              const BookingStarted(),
                                            );
                                        GoRouter.maybeOf(context)
                                            ?.push('/booking');
                                      },
                                      secondaryLinkLabel: !authState.isLoggedIn
                                          ? l10n.loginAction
                                          : null,
                                      onSecondaryLink: !authState.isLoggedIn
                                          ? () => GoRouter.maybeOf(context)
                                              ?.push('/login')
                                          : null,
                                    )
                                  : EmptyState(
                                      iconName: 'i-clock',
                                      title: l10n.noPastTitle,
                                      subtitle: l10n.noPastSubtitle,
                                    ))
                              : Column(
                                  children: [
                                    for (final ap in state.currentList)
                                      AppointmentTile(
                                        appointment: ap,
                                        service: catalog
                                            .getServiceById(ap.serviceId),
                                        stylist: catalog
                                            .getStylistById(ap.stylistId),
                                        isUpcoming: isUpcomingTab,
                                        illustrationFactory:
                                            illustrationFactory,
                                        onTap: () => GoRouter.maybeOf(context)
                                            ?.push('/appointments/${ap.code}'),
                                        onRateTap: () =>
                                            GoRouter.maybeOf(context)
                                                ?.push('/rate/${ap.code}'),
                                        onRepeatTap: () =>
                                            _repeatAppointment(context, ap),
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
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: isSelected ? t.card : t.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: isSelected ? NacarTokens.cardShadow : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: NacarTypography.jost(
            size: 14.5,
            weight: FontWeight.w500,
            color: isSelected ? t.ink : t.ink2,
          ),
        ),
      ),
    );
  }
}

class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.appointmentCode,
    required this.catalog,
    required this.appointments,
    required this.cancelPolicy,
    required this.cancelAppointmentUseCase,
    required this.illustrationFactory,
    required this.clock,
  });

  final String appointmentCode;
  final CatalogRepository catalog;
  final AppointmentRepository appointments;
  final CancelPolicy cancelPolicy;
  final CancelAppointmentUseCase cancelAppointmentUseCase;
  final IllustrationFactory illustrationFactory;
  final NacarClock clock;

  void _startReschedule(BuildContext context, Appointment ap) {
    context.read<BookingBloc>().add(
          BookingStarted(
            BookingPrefill(
              mode: BookingMode.reschedule,
              appointmentId: ap.code,
              serviceId: ap.serviceId,
              extras: ap.extras,
              stylist: StylistChoice.specific(ap.stylistId),
              date: ap.date,
              initialStep: 3,
            ),
          ),
        );
    GoRouter.maybeOf(context)?.push('/booking');
  }

  void _openCancelSheet(
    BuildContext context,
    AppointmentDetailCubit detailCubit,
    Appointment ap,
    bool isWithin24Hours,
  ) {
    final l10n = context.l10n;
    final toast = context.read<ToastCubit>();
    final apBloc = context.read<AppointmentsBloc>();
    final bookingBloc = context.read<BookingBloc>();
    final service = catalog.getServiceById(ap.serviceId);
    final stylist = catalog.getStylistById(ap.stylistId);

    showNacarSheet<void>(
      context: context,
      builder: (_) => CancelAppointmentSheet(
        serviceName: service.name,
        stylistFirstName: stylist.firstName,
        dateIso: ap.date,
        time: ap.time,
        isWithin24Hours: isWithin24Hours,
        onTapNudge: () => toast.show(l10n.toastSlideToRightHint),
        onRescheduleInstead: () => _startReschedule(context, ap),
        onConfirmCancel: () {
          cancelAppointmentUseCase.execute(ap.code);
          detailCubit.refresh();
          apBloc.add(const AppointmentsRefreshed());
          toast.show(
            l10n.toastAppointmentCancelled,
            action: ToastAction(
              label: l10n.toastBookAnotherAction,
              onPressed: () {
                bookingBloc.add(
                  BookingStarted(
                    BookingPrefill(
                      serviceId: ap.serviceId,
                      initialStep: 2,
                    ),
                  ),
                );
                GoRouter.maybeOf(context)?.push('/booking');
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppointmentDetailCubit(
        repository: appointments,
        cancelPolicy: cancelPolicy,
        clock: clock,
        initialCode: appointmentCode,
      ),
      child: BlocListener<AppointmentsBloc, AppointmentsState>(
        listener: (context, _) {
          context.read<AppointmentDetailCubit>().refresh();
        },
        child: BlocBuilder<AppointmentDetailCubit, AppointmentDetailState>(
          builder: (context, state) {
            final t = context.tokens;
            final l10n = context.l10n;
            final toast = context.read<ToastCubit>();
            final ap = state.appointment;
            final service = catalog.getServiceById(ap.serviceId);
            final stylist = catalog.getStylistById(ap.stylistId);
            final startMin = NacarDates.toMin(ap.time);
            final endTime = NacarDates.hm(startMin + ap.durationMin);

            final (statusLabel, tagVariant) = switch (ap.status) {
              AppointmentStatus.confirmed => (
                  l10n.statusConfirmed,
                  NacarTagVariant.ok,
                ),
              AppointmentStatus.rescheduled => (
                  l10n.statusRescheduled,
                  NacarTagVariant.gold,
                ),
              AppointmentStatus.cancelled => (
                  l10n.statusCancelled,
                  NacarTagVariant.bad,
                ),
              AppointmentStatus.completed => (
                  l10n.statusCompleted,
                  NacarTagVariant.muted,
                ),
            };

            return Scaffold(
              backgroundColor: t.bg,
              body: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 116, 22, 60),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Centered header
                        Center(
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Container(
                                  width: 96,
                                  height: 96,
                                  color: t.chip,
                                  child: illustrationFactory
                                      .serviceIllustration(
                                    service.illustration,
                                    width: 96,
                                    height: 96,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              NacarTag(
                                label: statusLabel,
                                variant: tagVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                service.name,
                                textAlign: TextAlign.center,
                                style: NacarTypography.cormorant(size: 32),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  illustrationFactory.stylistAvatar(
                                    stylist.avatar,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${l10n.withStylist(stylist.name)}${ap.assigned ? ' (${l10n.assignedBadge})' : ''}',
                                    style: NacarTypography.jost(
                                      size: 14.5,
                                      color: t.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Detail rows card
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
                              _DetailRow(
                                icon: 'i-cal',
                                label: l10n.dateLabel,
                                value: NacarDates.capitalize(
                                  NacarDates.formatLong(ap.date),
                                ),
                              ),
                              Divider(height: 1, color: t.line),
                              _DetailRow(
                                icon: 'i-clock',
                                label: l10n.timeLabel,
                                value: '${ap.time} – $endTime',
                              ),
                              if (ap.extras.isNotEmpty) ...[
                                Divider(height: 1, color: t.line),
                                _DetailRow(
                                  icon: 'i-plus',
                                  label: l10n.extrasLabel,
                                  value: ap.extras
                                      .map((k) => catalog.getExtraById(k).name)
                                      .join(', '),
                                ),
                              ],
                              Divider(height: 1, color: t.line),
                              _DetailRow(
                                icon: 'i-tag',
                                label: l10n.payAtSalonLabel,
                                value: Money.sol(ap.price),
                              ),
                              Divider(height: 1, color: t.line),
                              _DetailRow(
                                icon: 'i-note',
                                label: l10n.codeLabel,
                                value: ap.code,
                              ),
                            ],
                          ),
                        ),

                        if (ap.note.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: NacarIcon(
                                  'i-note',
                                  size: 17,
                                  color: t.ink3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.yourNoteLabel(ap.note),
                                  style: NacarTypography.jost(
                                    size: 13,
                                    color: t.ink2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 12),

                        // Salon Map
                        SalonMap(
                          title: l10n.appName,
                          subtitle: l10n.salonAddressFull,
                          onDirectionsTap: () =>
                              toast.show(l10n.toastOpeningMaps),
                        ),

                        const SizedBox(height: 14),

                        // ActionTriplet
                        ActionTriplet(
                          firstIcon: 'i-calp',
                          firstLabel: l10n.calendarAction,
                          onFirstTap: () =>
                              toast.show(l10n.toastAddedToCalendar),
                          secondIcon: 'i-chat',
                          secondLabel: l10n.whatsappAction,
                          onSecondTap: () =>
                              toast.show(l10n.toastOpeningWhatsapp),
                          thirdIcon: 'i-phone',
                          thirdLabel: l10n.callAction,
                          onThirdTap: () => toast.show(l10n.toastCallingSalon),
                        ),

                        const SizedBox(height: 20),

                        // Status-dependent actions
                        if (state.actionSet ==
                            AppointmentActionSet.upcoming) ...[
                          NacarButton(
                            label: l10n.rescheduleAction,
                            leadingIcon: 'i-cal',
                            onPressed: () => _startReschedule(context, ap),
                          ),
                          const SizedBox(height: 12),
                          NacarButton(
                            label: l10n.cancelAppointmentAction,
                            style: NacarButtonStyle.dangerLine,
                            onPressed: () => _openCancelSheet(
                              context,
                              context.read<AppointmentDetailCubit>(),
                              ap,
                              state.isWithin24Hours,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: NacarIcon(
                                  state.isWithin24Hours
                                      ? 'i-info'
                                      : 'i-shield',
                                  size: 17,
                                  color: t.ink3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  state.isWithin24Hours
                                      ? l10n.cancelPolicyLateNote
                                      : l10n.cancelPolicyFreeUntil(
                                          NacarDates.formatShort(
                                            state.freeDeadlineDateIso,
                                          ),
                                          ap.time,
                                        ),
                                  style: NacarTypography.jost(
                                    size: 13,
                                    color: t.ink2,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else if (state.actionSet ==
                            AppointmentActionSet.completed) ...[
                          if (ap.isRated)
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: t.card,
                                borderRadius: BorderRadius.circular(
                                  NacarTokens.cardRadius,
                                ),
                                boxShadow: NacarTokens.cardShadow,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.yourRatingLabel,
                                      style: NacarTypography.jost(
                                        size: 14,
                                        color: t.ink2,
                                      ),
                                    ),
                                  ),
                                  StarRatingDisplay(
                                    rating: ap.rating!,
                                    size: 18,
                                  ),
                                ],
                              ),
                            )
                          else
                            NacarButton(
                              label: l10n.rateVisitAction,
                              leadingIcon: 'i-star',
                              onPressed: () => GoRouter.maybeOf(context)
                                  ?.push('/rate/${ap.code}'),
                            ),
                          const SizedBox(height: 12),
                          NacarButton(
                            label: l10n.repeatThisAppointmentAction,
                            style: NacarButtonStyle.line,
                            leadingIcon: 'i-repeat',
                            onPressed: () {
                              context.read<BookingBloc>().add(
                                    BookingStarted(
                                      BookingPrefill(
                                        serviceId: ap.serviceId,
                                        extras: ap.extras,
                                        stylist: StylistChoice.specific(
                                          ap.stylistId,
                                        ),
                                        initialStep: 3,
                                      ),
                                    ),
                                  );
                              GoRouter.maybeOf(context)?.push('/booking');
                            },
                          ),
                        ] else ...[
                          NacarButton(
                            label: l10n.bookAgainAction,
                            leadingIcon: 'i-repeat',
                            onPressed: () {
                              context.read<BookingBloc>().add(
                                    BookingStarted(
                                      BookingPrefill(
                                        serviceId: ap.serviceId,
                                        initialStep: 2,
                                      ),
                                    ),
                                  );
                              GoRouter.maybeOf(context)?.push('/booking');
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const TopFade(),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: NacarTopBar(
                      title: l10n.yourAppointmentTitle,
                      onBack: () {
                        if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                          context.pop();
                        } else {
                          GoRouter.maybeOf(context)?.go('/appointments');
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
              style: NacarTypography.jost(
                size: 14.5,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RateVisitScreen extends StatelessWidget {
  const RateVisitScreen({
    super.key,
    required this.appointmentCode,
    required this.catalog,
    required this.appointments,
    required this.submitReviewUseCase,
    required this.illustrationFactory,
  });

  final String appointmentCode;
  final CatalogRepository catalog;
  final AppointmentRepository appointments;
  final SubmitReviewUseCase submitReviewUseCase;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final ap = appointments.getByCode(appointmentCode) ??
        appointments
            .getAll()
            .firstWhere(
              (a) => a.status == AppointmentStatus.completed,
              orElse: () => appointments.getAll().first,
            );

    return BlocProvider(
      create: (_) => ReviewCubit(
        submitReviewUseCase: submitReviewUseCase,
        initialAppointmentCode: ap.code,
      )..startForAppointment(ap.code, initialStars: ap.rating ?? 0),
      child: _RateVisitView(
        appointment: ap,
        catalog: catalog,
        illustrationFactory: illustrationFactory,
      ),
    );
  }
}

class _RateVisitView extends StatelessWidget {
  const _RateVisitView({
    required this.appointment,
    required this.catalog,
    required this.illustrationFactory,
  });

  final Appointment appointment;
  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final service = catalog.getServiceById(appointment.serviceId);
    final stylist = catalog.getStylistById(appointment.stylistId);

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 116, 22, 60),
            child: BlocBuilder<ReviewCubit, ReviewState>(
              builder: (context, state) {
                final cubit = context.read<ReviewCubit>();
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: t.card,
                        boxShadow: NacarTokens.cardShadow,
                      ),
                      child: illustrationFactory.stylistAvatar(
                        stylist.avatar,
                        size: 96,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.howWasItWith(stylist.firstName),
                      textAlign: TextAlign.center,
                      style: NacarTypography.cormorant(size: 30),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${service.name} · ${NacarDates.formatShort(appointment.date)}',
                      textAlign: TextAlign.center,
                      style: NacarTypography.jost(size: 14.5, color: t.ink2),
                    ),
                    const SizedBox(height: 22),

                    StarInput(
                      selectedStars: state.stars,
                      description: state.currentDescription,
                      onChanged: cubit.setStars,
                    ),

                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.whatWouldYouHighlight,
                        style: NacarTypography.jost(
                          size: 13,
                          weight: FontWeight.w500,
                          color: t.ink2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tag in ReviewState.availableTags)
                            NacarChip(
                              small: true,
                              label: tag,
                              selected: state.selectedTags.contains(tag),
                              onTap: () => cubit.toggleTag(tag),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      constraints: const BoxConstraints(minHeight: 84),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: t.line),
                      ),
                      child: TextField(
                        maxLines: 3,
                        onChanged: cubit.updateComment,
                        style: NacarTypography.jost(
                          size: 14.5,
                          color: t.ink,
                          height: 1.4,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: l10n.tellUsMoreOptional,
                          hintStyle: NacarTypography.jost(
                            size: 14.5,
                            color: t.ink3,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    NacarButton(
                      label: l10n.submitRatingAction,
                      onPressed: state.canSubmit
                          ? () {
                              if (cubit.submit()) {
                                context.read<AppointmentsBloc>().add(
                                      const AppointmentsTabChanged(
                                        AppointmentsTab.past,
                                        withSkeleton: false,
                                      ),
                                    );
                                context.read<ToastCubit>().show(
                                      l10n.toastReviewSubmitted(
                                        stylist.firstName,
                                      ),
                                    );
                                GoRouter.maybeOf(context)?.go('/appointments');
                              }
                            }
                          : null,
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
              title: l10n.rateScreenTitle,
              onBack: () {
                if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                  context.pop();
                } else {
                  GoRouter.maybeOf(context)?.go('/appointments');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
