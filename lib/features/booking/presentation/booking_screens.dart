import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/theme/pearl_seal.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/booking_widgets.dart';
import '../../../core/widgets/illustration_factory.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../core/widgets/nacar_sheets.dart';
import '../../../core/widgets/slide_to_confirm.dart';
import '../../../l10n/l10n_ext.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../appointments/domain/cancel_policy.dart';
import '../../appointments/presentation/appointments_bloc.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../availability/data/availability_repository.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../payment/presentation/guarantee_cards_cubit.dart';
import '../../stylist/presentation/favorites_cubit.dart';
import '../domain/pricing_policy.dart';
import 'booking_bloc.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.catalog,
    required this.availability,
    required this.appointments,
    required this.pricing,
    required this.cancelPolicy,
    required this.illustrationFactory,
    required this.clock,
  });

  final CatalogRepository catalog;
  final AvailabilityRepository availability;
  final AppointmentRepository appointments;
  final PricingPolicy pricing;
  final CancelPolicy cancelPolicy;
  final IllustrationFactory illustrationFactory;
  final NacarClock clock;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _openGuestSheet(GuestSheetMode mode) {
    final authBloc = context.read<AuthBloc>();
    final cardsCubit = context.read<GuaranteeCardsCubit>();
    final toast = context.read<ToastCubit>();
    final l10n = context.l10n;

    showNacarSheet<void>(
      context: context,
      builder: (_) => GuestSheet(
        initialMode: mode,
        initialGuest: authBloc.state.guest,
        onLoginSelected: () {
          authBloc.add(const AuthRedirectRequested('booking/confirm'));
          toast.show(l10n.toastLoginToConfirm);
          GoRouter.maybeOf(context)?.push('/login');
        },
        onGuestSaved: (guest) {
          authBloc.add(AuthGuestDetailsSaved(guest));
          final hasCards =
              cardsCubit.state.cardsFor(isLoggedIn: false).isNotEmpty;
          if (!hasCards) {
            Future<void>.delayed(const Duration(milliseconds: 280), () {
              if (mounted) _openAddCardSheet();
            });
          }
        },
        onValidationError: toast.show,
      ),
    );
  }

  void _openAddCardSheet() {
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

  void _openPickOrAddCardSheet() {
    final authState = context.read<AuthBloc>().state;
    final cardsCubit = context.read<GuaranteeCardsCubit>();
    final toast = context.read<ToastCubit>();
    final l10n = context.l10n;
    final cards = cardsCubit.state.cardsFor(isLoggedIn: authState.isLoggedIn);

    if (cards.isEmpty) {
      _openAddCardSheet();
      return;
    }

    showNacarSheet<void>(
      context: context,
      builder: (_) => PickCardSheet(
        cards: cards,
        onSelectCardIndex: (idx) {
          cardsCubit.selectDefault(
            isLoggedIn: authState.isLoggedIn,
            index: idx,
          );
          toast.show(l10n.toastCardUpdated);
        },
        onAddAnotherCard: _openAddCardSheet,
      ),
    );
  }

  void _openSlotTakenSheet({
    required String takenTime,
    required String dateIso,
    required List<String> alternatives,
  }) {
    final bookingBloc = context.read<BookingBloc>();
    final toast = context.read<ToastCubit>();
    final l10n = context.l10n;

    showNacarSheet<void>(
      context: context,
      builder: (_) => SlotTakenSheet(
        takenTime: takenTime,
        dateIso: dateIso,
        alternatives: alternatives,
        onSelectAlternative: (newTime) {
          bookingBloc.add(BookingTimeSelected(newTime));
          toast.show(l10n.toastTimeChangedReviewConfirm(newTime));
        },
        onChooseAnotherDay: () {
          bookingBloc.add(const BookingStepRequested(3));
        },
      ),
    );
  }

  void _openRescheduleConfirmSheet(BookingState bookingState) {
    final apCode = bookingState.draft.appointmentId;
    if (apCode == null) return;
    final ap = widget.appointments.getByCode(apCode);
    if (ap == null) return;
    final service = widget.catalog.getServiceById(ap.serviceId);
    final stylist = widget.catalog.getStylistById(ap.stylistId);
    final isLate = widget.cancelPolicy.isAppointmentWithin24Hours(
      ap,
      widget.clock.now(),
    );
    final l10n = context.l10n;
    final toast = context.read<ToastCubit>();
    final bookingBloc = context.read<BookingBloc>();
    final apBloc = context.read<AppointmentsBloc>();

    showNacarSheet<void>(
      context: context,
      builder: (_) => RescheduleConfirmSheet(
        serviceName: service.name,
        stylistFirstName: stylist.firstName,
        oldDateIso: ap.date,
        oldTime: ap.time,
        newDateIso: bookingState.draft.date!,
        newTime: bookingState.draft.time!,
        isWithin24Hours: isLate,
        onTapNudge: () => toast.show(l10n.toastSlideToRightHint),
        onConfirmReschedule: () {
          bookingBloc.add(const BookingConfirmSlid());
          apBloc.add(const AppointmentsRefreshed());
          toast.show(
            l10n.toastAppointmentRescheduled(
              NacarDates.formatShort(bookingState.draft.date!),
              bookingState.draft.time!,
            ),
          );
          if (GoRouter.maybeOf(context)?.canPop() ?? false) {
            context.pop();
          } else {
            GoRouter.maybeOf(context)?.go('/appointments/$apCode');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return BlocConsumer<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state.submissionStatus ==
            BookingSubmissionStatus.openRescheduleReviewSheet) {
          context.read<BookingBloc>().add(const BookingSubmissionHandled());
          _openRescheduleConfirmSheet(state);
        } else if (state.submissionStatus ==
            BookingSubmissionStatus.needsCustomerIdentity) {
          context.read<BookingBloc>().add(const BookingSubmissionHandled());
          _openGuestSheet(GuestSheetMode.choice);
        } else if (state.submissionStatus ==
            BookingSubmissionStatus.needsGuaranteeCard) {
          context.read<BookingBloc>().add(const BookingSubmissionHandled());
          context.read<ToastCubit>().show(l10n.toastAddGuaranteeCardToConfirm);
          _openAddCardSheet();
        }
      },
      builder: (context, state) {
        final draft = state.draft;
        final isReschedule = draft.isReschedule;
        final service = draft.serviceId != null
            ? widget.catalog.getServiceById(draft.serviceId!)
            : null;

        if (_noteController.text != draft.note) {
          _noteController.value = TextEditingValue(
            text: draft.note,
            selection: TextSelection.collapsed(offset: draft.note.length),
          );
        }

        // Build summary subtitle bits
        var subtitleBits = '';
        if (service != null) {
          String who = '';
          if (draft.stylist != null) {
            if (draft.stylist!.isAny) {
              if (state.assignedStylistId != null && draft.time != null) {
                final asg =
                    widget.catalog.getStylistById(state.assignedStylistId!);
                who = l10n.withStylist(asg.firstName);
              } else {
                who = l10n.anyStylistLower;
              }
            } else {
              final st =
                  widget.catalog.getStylistById(draft.stylist!.stylistId!);
              who = l10n.withStylist(st.firstName);
            }
          }
          final parts = [
            if (who.isNotEmpty) who,
            if (draft.date != null) NacarDates.formatShort(draft.date!),
            if (draft.time != null) draft.time!,
          ];
          subtitleBits = parts.isNotEmpty
              ? parts.join(' · ')
              : NacarDates.formatDuration(state.durationMin);
        }

        return Scaffold(
          backgroundColor: t.bg,
          body: Stack(
            children: [
              // Main scrollable step body
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  22,
                  isReschedule ? 132 : 206,
                  22,
                  236,
                ),
                child: _buildStepBody(context, state),
              ),

              // Header with stepper
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 58, 18, 14),
                  decoration: BoxDecoration(
                    color: t.bg,
                    border: Border(bottom: BorderSide(color: t.line)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          NacarIconButton(
                            iconName: 'i-back',
                            semanticLabel: l10n.back,
                            onPressed: () {
                              if (!isReschedule && state.currentStep > 1) {
                                context
                                    .read<BookingBloc>()
                                    .add(const BookingBackPressed());
                              } else if (GoRouter.maybeOf(context)?.canPop() ??
                                  false) {
                                context.pop();
                              } else {
                                GoRouter.maybeOf(context)?.go('/home');
                              }
                            },
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const NacarWordmark(fontSize: 13.5),
                                const SizedBox(height: 6),
                                Text(
                                  isReschedule
                                      ? l10n.rescheduleFlowSubtitle
                                      : l10n.bookingFlowSubtitle,
                                  style: NacarTypography.jost(
                                    size: 13,
                                    color: t.ink2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          NacarIconButton(
                            iconName: 'i-x',
                            ghost: true,
                            semanticLabel: l10n.close,
                            onPressed: () {
                              if (GoRouter.maybeOf(context)?.canPop() ??
                                  false) {
                                context.pop();
                              } else {
                                GoRouter.maybeOf(context)?.go('/home');
                              }
                            },
                          ),
                        ],
                      ),
                      if (!isReschedule) ...[
                        const SizedBox(height: 14),
                        BookingStepper(
                          currentStep: state.currentStep,
                          visibleSteps: state.visibleSteps,
                          isStepCompleted: state.isStepCompleted,
                          canTapStep: state.canTapStep,
                          onStepTap: (step) => context
                              .read<BookingBloc>()
                              .add(BookingStepRequested(step)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom summary bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Builder(
                  builder: (context) {
                    final authState = context.watch<AuthBloc>().state;
                    final cardsState =
                        context.watch<GuaranteeCardsCubit>().state;
                    final userCards = cardsState.cardsFor(
                      isLoggedIn: authState.isLoggedIn,
                    );
                    final isStep4New =
                        state.currentStep == 4 && !draft.isReschedule;

                    return BookingSummaryBar(
                      service: service,
                      extrasCount: draft.extras.length,
                      subtitleBits: subtitleBits,
                      price: state.price,
                      hasStylistChosen: draft.stylist != null,
                      isStep4Confirm: isStep4New,
                      buttonLabel: state.stepState.buttonLabel(draft),
                      canContinue: state.canContinue,
                      illustrationFactory: widget.illustrationFactory,
                      onContinue: () => context
                          .read<BookingBloc>()
                          .add(const BookingNextPressed()),
                      slideWidget: isStep4New
                          ? SlideToConfirm(
                              label: l10n.slideToConfirmBooking(
                                Money.sol(state.price),
                              ),
                              loadingLabel: l10n.confirmingBooking,
                              doneLabel: l10n.bookingConfirmedFlash,
                              canStart: () =>
                                  authState.canIdentifyCustomer &&
                                  userCards.isNotEmpty,
                              onBlocked: () {
                                if (!authState.canIdentifyCustomer) {
                                  _openGuestSheet(GuestSheetMode.choice);
                                } else if (userCards.isEmpty) {
                                  context.read<ToastCubit>().show(
                                        l10n.toastAddGuaranteeCardToConfirm,
                                      );
                                  _openAddCardSheet();
                                }
                              },
                              onTapNudge: () => context
                                  .read<ToastCubit>()
                                  .show(l10n.toastSlideToRightHint),
                              shouldAbortBusy: () {
                                return widget.availability.simulateNextSlotTaken;
                              },
                              onAborted: () {
                                final prevTime = draft.time ?? '10:00';
                                final prevDate =
                                    draft.date ?? NacarDates.toIso(widget.clock.today);
                                final bookingBloc = context.read<BookingBloc>();
                                bookingBloc.add(
                                      BookingConfirmSlid(
                                        hasCustomerIdentity:
                                            authState.canIdentifyCustomer,
                                        hasGuaranteeCard: userCards.isNotEmpty,
                                      ),
                                    );
                                Future<void>.delayed(
                                  const Duration(milliseconds: 250),
                                  () {
                                    if (!mounted) return;
                                    final currentBookingState =
                                        bookingBloc.state;
                                    _openSlotTakenSheet(
                                      takenTime: prevTime,
                                      dateIso: prevDate,
                                      alternatives: currentBookingState
                                          .slotTakenAlternatives,
                                    );
                                  },
                                );
                              },
                              onConfirm: () {
                                context.read<BookingBloc>().add(
                                      BookingConfirmSlid(
                                        hasCustomerIdentity:
                                            authState.canIdentifyCustomer,
                                        hasGuaranteeCard: userCards.isNotEmpty,
                                      ),
                                    );
                                context
                                    .read<AppointmentsBloc>()
                                    .add(const AppointmentsRefreshed());
                                final created = context
                                    .read<BookingBloc>()
                                    .state
                                    .confirmedAppointment;
                                GoRouter.maybeOf(context)?.go(
                                  '/booking-done',
                                  extra: created?.code,
                                );
                              },
                            )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepBody(BuildContext context, BookingState state) {
    return switch (state.currentStep) {
      1 => _buildStep1(context, state),
      2 => _buildStep2(context, state),
      3 => _buildStep3(context, state),
      _ => _buildStep4(context, state),
    };
  }

  Widget _buildStep1(BuildContext context, BookingState state) {
    final t = context.tokens;
    final l10n = context.l10n;
    final draft = state.draft;
    final lockedStylist = draft.lockedStylistId != null
        ? widget.catalog.getStylistById(draft.lockedStylistId!)
        : null;

    final categories = widget.catalog.getCategories().where(
          (c) =>
              lockedStylist == null || lockedStylist.categories.contains(c.id),
        );
    final services = widget.catalog.getServices().where(
          (s) =>
              (lockedStylist == null ||
                  lockedStylist.categories.contains(s.category)) &&
              (draft.categoryFilter == 'all' ||
                  s.category == draft.categoryFilter),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(
          l10n.step1Title,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          lockedStylist != null
              ? l10n.step1LeadLocked(lockedStylist.firstName)
              : l10n.step1LeadDefault,
          style: NacarTypography.jost(size: 14, color: t.ink2),
        ),
        const SizedBox(height: 16),

        if (lockedStylist != null) ...[
          NacarChip(
            small: true,
            selected: true,
            leading: widget.illustrationFactory.stylistAvatar(
              lockedStylist.avatar,
              size: 24,
            ),
            label: l10n.withStylistChip(lockedStylist.firstName),
            trailingIcon: 'i-x',
            onTap: () => context
                .read<BookingBloc>()
                .add(const BookingStylistUnlocked()),
          ),
          const SizedBox(height: 12),
        ],

        // Category chips
        SizedBox(
          height: NacarTokens.chipSmallHeight,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              NacarChip(
                small: true,
                label: l10n.allCategories,
                selected: draft.categoryFilter == 'all',
                onTap: () => context
                    .read<BookingBloc>()
                    .add(const BookingCategoryFiltered('all')),
              ),
              for (final c in categories) ...[
                const SizedBox(width: 8),
                NacarChip(
                  small: true,
                  label: c.name,
                  selected: draft.categoryFilter == c.id,
                  onTap: () => context
                      .read<BookingBloc>()
                      .add(BookingCategoryFiltered(c.id)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Services list + indented extras for selected service
        for (final s in services) ...[
          ServiceTile(
            service: s,
            illustrationFactory: widget.illustrationFactory,
            inBookingFlow: true,
            isSelected: draft.serviceId == s.id,
            overridePriceLabel: lockedStylist != null
                ? Money.sol(
                    widget.pricing.priceForServiceAndStylist(
                      s,
                      StylistChoice.specific(lockedStylist.id),
                    ),
                  )
                : null,
            onTap: () => context
                .read<BookingBloc>()
                .add(BookingServiceSelected(s.id)),
          ),
          if (draft.serviceId == s.id)
            Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 0, 14),
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: t.roseSoft, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.addExtraOptional,
                    style: NacarTypography.jost(
                      size: 12.5,
                      color: t.ink2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final ext in widget.catalog.getExtrasForService(s))
                    ExtraTile(
                      extra: ext,
                      isSelected: draft.extras.contains(ext.id),
                      onTap: () => context
                          .read<BookingBloc>()
                          .add(BookingExtraToggled(ext.id)),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildStep2(BuildContext context, BookingState state) {
    final t = context.tokens;
    final l10n = context.l10n;
    final draft = state.draft;
    final service = widget.catalog.getServiceById(draft.serviceId!);
    final stylists = widget.catalog.getStylistsForService(service);
    final favIds = context.watch<FavoritesCubit>().state;
    final extrasTotal = widget.pricing.extrasTotal(draft.extras);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(
          l10n.step2Title,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.step2Lead(
            service.name,
            draft.extras.isNotEmpty ? l10n.withExtrasSuffix : '',
          ),
          style: NacarTypography.jost(size: 14, color: t.ink2),
        ),
        const SizedBox(height: 16),

        // Any stylist option
        StylistTile(
          choice: StylistChoice.any,
          isSelected: draft.stylist?.isAny ?? false,
          price: service.basePrice + extrasTotal,
          illustrationFactory: widget.illustrationFactory,
          onSelect: () => context
              .read<BookingBloc>()
              .add(const BookingStylistSelected(StylistChoice.any)),
        ),

        // Specific stylists
        for (final st in stylists)
          Builder(
            builder: (context) {
              final nf = widget.availability.nextFreeForStylist(
                st.id,
                durationMin: state.durationMin,
              );
              final nfLabel = widget.availability.formatNextFreeLabel(nf);
              final price = widget.pricing.priceForServiceAndStylist(
                    service,
                    StylistChoice.specific(st.id),
                  ) +
                  extrasTotal;

              return StylistTile(
                choice: StylistChoice.specific(st.id),
                stylist: st,
                isSelected: draft.stylist?.stylistId == st.id,
                price: price,
                nextFreeLabel: nfLabel,
                isFavorite: favIds.contains(st.id),
                illustrationFactory: widget.illustrationFactory,
                onSelect: () => context.read<BookingBloc>().add(
                      BookingStylistSelected(StylistChoice.specific(st.id)),
                    ),
                onViewProfile: () =>
                    GoRouter.maybeOf(context)?.push('/stylists/${st.id}'),
              );
            },
          ),
      ],
    );
  }

  Widget _buildStep3(BuildContext context, BookingState state) {
    final t = context.tokens;
    final l10n = context.l10n;
    final draft = state.draft;
    final service = widget.catalog.getServiceById(draft.serviceId!);
    final isAny = draft.stylist?.isAny ?? true;
    final selectedStylist = !isAny && draft.stylist?.stylistId != null
        ? widget.catalog.getStylistById(draft.stylist!.stylistId!)
        : null;

    final currentAp = draft.isReschedule && draft.appointmentId != null
        ? widget.appointments.getByCode(draft.appointmentId!)
        : null;
    final selectedDateObj = NacarDates.fromIso(
      draft.date ?? NacarDates.toIso(widget.clock.today),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        if (currentAp != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: t.goldSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                NacarIcon('i-cal', size: 18, color: t.goldBannerText),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: NacarTypography.jost(
                        size: 13.5,
                        color: t.goldBannerText,
                      ),
                      children: [
                        TextSpan(text: l10n.currentAppointmentBanner),
                        TextSpan(
                          text:
                              '${NacarDates.formatShort(currentAp.date)} · ${currentAp.time}',
                          style: NacarTypography.jost(
                            size: 13.5,
                            weight: FontWeight.w600,
                            color: t.goldBannerText,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' ${l10n.withStylist(widget.catalog.getStylistById(currentAp.stylistId).firstName)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        Text(
          l10n.step3Title,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          isAny
              ? l10n.step3LeadAny(NacarDates.formatDuration(state.durationMin))
              : l10n.step3LeadStylist(
                  selectedStylist!.firstName,
                  NacarDates.formatDuration(state.durationMin),
                ),
          style: NacarTypography.jost(size: 14, color: t.ink2),
        ),

        if (draft.isStylistLocked && selectedStylist != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              color: t.roseSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                widget.illustrationFactory.stylistAvatar(
                  selectedStylist.avatar,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.withStylistChip(selectedStylist.name),
                        style: NacarTypography.jost(
                          size: 15,
                          weight: FontWeight.w500,
                          color: t.ink,
                          height: 1.25,
                        ),
                      ),
                      Text(
                        selectedStylist.role,
                        style: NacarTypography.jost(
                          size: 12.5,
                          color: t.ink2,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => context
                      .read<BookingBloc>()
                      .add(const BookingStepRequested(2)),
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    decoration: BoxDecoration(
                      color: t.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.change,
                      style: NacarTypography.jost(
                        size: 13.5,
                        weight: FontWeight.w500,
                        color: t.rose2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Month header + Ver calendario button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              NacarDates.capitalize(
                NacarDates.formatMonthYear(selectedDateObj),
              ),
              style: NacarTypography.cormorant(size: 21),
            ),
            GestureDetector(
              onTap: () {
                final bookingBloc = context.read<BookingBloc>();
                showNacarSheet<String>(
                  context: context,
                  builder: (_) => MonthCalendarSheet(
                    initialDateIso:
                        draft.date ?? NacarDates.toIso(widget.clock.today),
                    today: widget.clock.today,
                    service: service,
                    stylistChoice: draft.stylist ?? StylistChoice.any,
                    durationMin: state.durationMin,
                    availability: widget.availability,
                    ignoreAppointmentCode:
                        draft.isReschedule ? draft.appointmentId : null,
                    onSelectDate: (iso) =>
                        bookingBloc.add(BookingDateSelected(iso)),
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NacarIcon('i-cal', size: 17, color: t.rose),
                  const SizedBox(width: 6),
                  Text(
                    l10n.seeCalendar,
                    style: NacarTypography.jost(
                      size: 14.5,
                      weight: FontWeight.w500,
                      color: t.rose,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Horizontal day strip (bleeds to edges with -22 margin effect)
        Transform.translate(
          offset: const Offset(-22, 0),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: DayStrip(
              days: state.dayStrip,
              selectedDateIso: draft.date,
              todayIso: NacarDates.toIso(widget.clock.today),
              onSelectDate: (iso) =>
                  context.read<BookingBloc>().add(BookingDateSelected(iso)),
            ),
          ),
        ),

        if (state.slots.isEmpty && draft.date != null)
          NoSlotsCard(
            dateIso: draft.date!,
            isAnyStylist: isAny,
            stylistFirstName: selectedStylist?.firstName,
            alternatives: state.alternativeDays,
            onSelectAlternativeDate: (iso) =>
                context.read<BookingBloc>().add(BookingDateSelected(iso)),
            onSwitchToAnyStylist: !isAny
                ? () {
                    context
                        .read<BookingBloc>()
                        .add(const BookingStylistSelected(StylistChoice.any));
                    context
                        .read<ToastCubit>()
                        .show(l10n.toastNowSeeingAllTeamSlots);
                  }
                : null,
            onOpenWaitlist: () {
              final toast = context.read<ToastCubit>();
              showNacarSheet<void>(
                context: context,
                builder: (_) => WaitlistSheet(
                  dateIso: draft.date!,
                  stylistFirstName: selectedStylist?.firstName,
                  onJoined: () => toast.show(l10n.toastWaitlistJoined),
                ),
              );
            },
          )
        else
          SlotGrid(
            morningSlots: state.morningSlots,
            afternoonSlots: state.afternoonSlots,
            eveningSlots: state.eveningSlots,
            selectedTime: draft.time,
            onSelectTime: (hhmm) =>
                context.read<BookingBloc>().add(BookingTimeSelected(hhmm)),
          ),
      ],
    );
  }

  Widget _buildStep4(BuildContext context, BookingState state) {
    final t = context.tokens;
    final l10n = context.l10n;
    final draft = state.draft;
    final service = widget.catalog.getServiceById(draft.serviceId!);
    final assignedId = state.assignedStylistId ??
        draft.stylist?.stylistId ??
        widget.catalog.getStylistsForService(service).first.id;
    final stylist = widget.catalog.getStylistById(assignedId);
    final extrasNames = [
      for (final id in draft.extras) widget.catalog.getExtraById(id).name,
    ];

    final authState = context.watch<AuthBloc>().state;
    final cardsState = context.watch<GuaranteeCardsCubit>().state;
    final defaultCard = cardsState.defaultCardFor(
      isLoggedIn: authState.isLoggedIn,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NacarIcon('i-checkc', size: 20, color: t.success),
            const SizedBox(width: 8),
            Text(
              l10n.almostThereBanner,
              style: NacarTypography.jost(
                size: 14,
                color: t.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        ReviewCard(
          service: service,
          extrasNames: extrasNames,
          stylist: stylist,
          isAssignedFromAny: draft.stylist?.isAny ?? false,
          dateIso: draft.date!,
          startTime: draft.time!,
          durationMin: state.durationMin,
          totalPrice: state.price,
          illustrationFactory: widget.illustrationFactory,
          onChangeStylist: () =>
              context.read<BookingBloc>().add(const BookingStepRequested(2)),
          onChangeDate: () =>
              context.read<BookingBloc>().add(const BookingStepRequested(3)),
        ),

        // Editable Guest tile if guest is set and not logged in
        if (!authState.isLoggedIn && authState.guest != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openGuestSheet(GuestSheetMode.form),
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
                boxShadow: NacarTokens.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: t.roseSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    alignment: Alignment.center,
                    child: NacarIcon('i-user', size: 22, color: t.rose),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authState.guest!.name,
                          style: NacarTypography.jost(
                            size: 15,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.phonePrefix} ${authState.guest!.phone} · ${authState.guest!.email}',
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  NacarIcon('i-edit', size: 22, color: t.ink3),
                ],
              ),
            ),
          ),

        // Note for stylist
        const SizedBox(height: 22),
        RichText(
          text: TextSpan(
            style: NacarTypography.cormorant(size: 19),
            children: [
              TextSpan(text: '${l10n.noteForStylistTitle(stylist.firstName)} '),
              TextSpan(
                text: l10n.optionalTag,
                style: NacarTypography.jost(
                  size: 13,
                  color: t.ink3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.line),
          ),
          child: TextField(
            controller: _noteController,
            maxLines: 3,
            onChanged: (val) =>
                context.read<BookingBloc>().add(BookingNoteChanged(val)),
            style: NacarTypography.jost(size: 14.5, color: t.ink, height: 1.4),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: l10n.notePlaceholder,
              hintStyle: NacarTypography.jost(
                size: 14.5,
                color: t.ink3,
                height: 1.4,
              ),
            ),
          ),
        ),

        // Guarantee Card tile
        GuaranteeCardTile(
          card: defaultCard,
          onTap: _openPickOrAddCardSheet,
        ),

        // Guarantee lockbox note
        GuaranteeNote(
          onViewPolicyTap: () {
            showNacarSheet<void>(
              context: context,
              builder: (_) => const PolicySheet(),
            );
          },
        ),

        const SizedBox(height: 22),
        Center(
          child: Text(
            l10n.weAwaitYou,
            style: NacarTypography.script(size: 24),
          ),
        ),
      ],
    );
  }
}

class BookingDoneScreen extends StatelessWidget {
  const BookingDoneScreen({
    super.key,
    this.appointmentCode,
    required this.catalog,
    required this.appointments,
    required this.illustrationFactory,
  });

  final String? appointmentCode;
  final CatalogRepository catalog;
  final AppointmentRepository appointments;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    return _BookingDoneView(
      appointmentCode: appointmentCode,
      catalog: catalog,
      appointments: appointments,
      illustrationFactory: illustrationFactory,
    );
  }
}

class _BookingDoneView extends StatelessWidget {
  const _BookingDoneView({
    required this.appointmentCode,
    required this.catalog,
    required this.appointments,
    required this.illustrationFactory,
  });

  final String? appointmentCode;
  final CatalogRepository catalog;
  final AppointmentRepository appointments;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final all = appointments.getAll();
    final ap = (appointmentCode != null
            ? appointments.getByCode(appointmentCode!)
            : null) ??
        all.last;
    final service = catalog.getServiceById(ap.serviceId);
    final stylist = catalog.getStylistById(ap.stylistId);
    final startMin = NacarDates.toMin(ap.time);
    final endTime = NacarDates.hm(startMin + ap.durationMin);

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 96, 22, 40),
            child: Column(
              children: [
                const NacarWordmark(fontSize: 14),
                const SizedBox(height: 22),
                Text(
                  l10n.bookingDoneTitle,
                  textAlign: TextAlign.center,
                  style: NacarTypography.cormorant(size: 40),
                ),
                const SizedBox(height: 18),
                const PearlSeal(size: 132),
                const SizedBox(height: 18),
                Text(
                  l10n.bookingDoneSubtitle,
                  textAlign: TextAlign.center,
                  style: NacarTypography.jost(
                    size: 15.5,
                    color: t.ink2,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),

                // Summary card
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius:
                        BorderRadius.circular(NacarTokens.cardRadius),
                    boxShadow: NacarTokens.cardShadow,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                NacarTokens.serviceThumbRadius,
                              ),
                              child: Container(
                                width: 76,
                                height: 76,
                                color: t.chip,
                                child: illustrationFactory.serviceIllustration(
                                  service.illustration,
                                  width: 76,
                                  height: 76,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name,
                                    style: NacarTypography.cormorant(
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      illustrationFactory.stylistAvatar(
                                        stylist.avatar,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${l10n.withStylist(stylist.name)}${ap.assigned ? ' (${l10n.assignedBadge})' : ''}',
                                          style: NacarTypography.jost(
                                            size: 13.5,
                                            color: t.ink2,
                                          ),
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
                      Divider(height: 1, color: t.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: Column(
                          children: [
                            _DoneRow(
                              icon: 'i-cal',
                              label: l10n.dateLabel,
                              value: NacarDates.capitalize(
                                NacarDates.formatLong(ap.date),
                              ),
                            ),
                            Divider(height: 1, color: t.line),
                            _DoneRow(
                              icon: 'i-clock',
                              label: l10n.timeLabel,
                              value: '${ap.time} – $endTime',
                            ),
                            Divider(height: 1, color: t.line),
                            _DoneRow(
                              icon: 'i-pin',
                              label: l10n.placeLabel,
                              value: l10n.salonLocationShort,
                            ),
                            Divider(height: 1, color: t.line),
                            _DoneRow(
                              icon: 'i-tag',
                              label: l10n.payAtSalonLabel,
                              value: Money.sol(ap.price),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                NacarButton(
                  label: l10n.addToCalendarAction,
                  leadingIcon: 'i-calp',
                  onPressed: () => context
                      .read<ToastCubit>()
                      .show(l10n.toastAddedToCalendar),
                ),
                const SizedBox(height: 12),
                NacarButton(
                  label: l10n.viewOrRescheduleAction,
                  style: NacarButtonStyle.line,
                  onPressed: () {
                    GoRouter.maybeOf(context)
                        ?.push('/appointments/${ap.code}');
                  },
                ),
                const SizedBox(height: 12),
                NacarButton(
                  label: l10n.backToHomeAction,
                  style: NacarButtonStyle.soft,
                  leadingIcon: 'i-home',
                  onPressed: () => GoRouter.maybeOf(context)?.go('/home'),
                ),

                const SizedBox(height: 16),
                Text(
                  l10n.weAwaitYou,
                  style: NacarTypography.script(size: 24),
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

class _DoneRow extends StatelessWidget {
  const _DoneRow({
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
