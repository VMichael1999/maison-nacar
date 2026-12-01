import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/utils/plurals.dart';
import '../../../core/widgets/appointment_widgets.dart';
import '../../../core/widgets/booking_widgets.dart';
import '../../../core/widgets/illustration_factory.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../l10n/l10n_ext.dart';
import '../../appointments/domain/appointment.dart';
import '../../appointments/presentation/appointments_bloc.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../booking/domain/booking_draft.dart';
import '../../booking/presentation/booking_bloc.dart';
import '../../notifications/presentation/notifications_cubit.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_models.dart';
import 'home_cubit.dart';
import 'service_search_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.catalog,
    required this.illustrationFactory,
    required this.clock,
  });

  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;
  final NacarClock clock;

  void _openBooking(BuildContext context, [BookingPrefill? prefill]) {
    context.read<BookingBloc>().add(BookingStarted(prefill));
    GoRouter.maybeOf(context)?.push('/booking');
  }

  void _repeatAppointment(BuildContext context, Appointment ap) {
    _openBooking(
      context,
      BookingPrefill(
        serviceId: ap.serviceId,
        extras: ap.extras,
        stylist: StylistChoice.specific(ap.stylistId),
        initialStep: 3,
      ),
    );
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
            padding: const EdgeInsets.only(bottom: 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 58, 18, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      NacarIconButton(
                        iconName: 'i-store',
                        semanticLabel: l10n.theSalonRow,
                        onPressed: () =>
                            GoRouter.maybeOf(context)?.push('/salon'),
                      ),
                      const NacarWordmark(fontSize: 15),
                      BlocBuilder<NotificationsCubit, NotificationsState>(
                        builder: (context, notifState) {
                          return NacarIconButton(
                            iconName: 'i-bell',
                            semanticLabel: l10n.notificationsTitle,
                            showBadgeDot: notifState.hasUnread,
                            onPressed: () => GoRouter.maybeOf(context)
                                ?.push('/notifications'),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Greeting
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      final user = authState.user;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user != null
                                ? l10n.homeGreetingUser(user.firstName)
                                : l10n.homeGreetingGuest,
                            style: NacarTypography.cormorant(size: 36),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user != null
                                ? l10n.homeSubtitleUser
                                : l10n.homeSubtitleGuest,
                            style: NacarTypography.jost(
                              size: 14.5,
                              color: t.ink2,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Next Appointment & Book CTA
                BlocBuilder<AppointmentsBloc, AppointmentsState>(
                  builder: (context, apState) {
                    final nx = apState.nextUpcoming;
                    return Column(
                      children: [
                        if (nx != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                            child: NextAppointmentCard(
                              appointment: nx,
                              service: catalog.getServiceById(nx.serviceId),
                              stylist: catalog.getStylistById(nx.stylistId),
                              today: clock.today,
                              illustrationFactory: illustrationFactory,
                              onTap: () => GoRouter.maybeOf(context)
                                  ?.push('/appointments/${nx.code}'),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _openBooking(context),
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: t.rose,
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: NacarTokens.primaryButtonShadow,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nx != null
                                              ? l10n.bookAnotherCta
                                              : l10n.bookYourCta,
                                          style: NacarTypography.cormorant(
                                            size: 26,
                                            color: t.white,
                                            height: 1.05,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.bookCtaSubtitle,
                                          style: NacarTypography.jost(
                                            size: 13.5,
                                            color: t.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: t.white.withValues(alpha: 0.16),
                                    ),
                                    alignment: Alignment.center,
                                    child: NacarIcon(
                                      'i-calp',
                                      size: 22,
                                      color: t.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                // Categories (70x70 circles)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                  child: Text(
                    l10n.categoriesTitle,
                    style: NacarTypography.cormorant(size: 22),
                  ),
                ),
                BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, homeState) {
                    return SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        itemCount: homeState.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final cat = homeState.categories[index];
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              final searchCubit =
                                  context.read<ServiceSearchCubit>();
                              searchCubit
                                ..clearQuery()
                                ..selectCategory(cat.id);
                              GoRouter.maybeOf(context)?.go('/services');
                            },
                            child: SizedBox(
                              width: 72,
                              child: Column(
                                children: [
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: t.line),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: illustrationFactory
                                        .serviceIllustration(
                                      cat.illustration,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    cat.name.replaceAll(' y ', '\ny '),
                                    textAlign: TextAlign.center,
                                    style: NacarTypography.jost(
                                      size: 13,
                                      weight: FontWeight.w500,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                // Most requested (170 width cards)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.mostRequestedTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      GestureDetector(
                        onTap: () => GoRouter.maybeOf(context)?.go('/services'),
                        child: Text(
                          l10n.seeAll,
                          style: NacarTypography.jost(
                            size: 14,
                            weight: FontWeight.w500,
                            color: t.rose,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, homeState) {
                    return SizedBox(
                      height: 204,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(22, 2, 22, 6),
                        itemCount: homeState.popularServices.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final s = homeState.popularServices[index];
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => GoRouter.maybeOf(context)
                                ?.push('/services/${s.id}'),
                            child: Container(
                              width: 170,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: t.card,
                                borderRadius: BorderRadius.circular(
                                  NacarTokens.cardRadius,
                                ),
                                boxShadow: NacarTokens.cardShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: SizedBox(
                                      height: 128,
                                      width: double.infinity,
                                      child: illustrationFactory
                                          .serviceIllustration(
                                        s.illustration,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      s.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: NacarTypography.cormorant(
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      '${NacarDates.formatDuration(s.durationMin)} · ${l10n.fromPriceLower(Money.sol(s.basePrice))}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: NacarTypography.jost(
                                        size: 12.5,
                                        color: t.ink2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                // Repeat last visit
                BlocBuilder<AppointmentsBloc, AppointmentsState>(
                  builder: (context, apState) {
                    final last = apState.lastCompleted;
                    if (last == null) return const SizedBox.shrink();
                    final svc = catalog.getServiceById(last.serviceId);
                    final sty = catalog.getStylistById(last.stylistId);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 22),
                          Text(
                            l10n.repeatLastVisitTitle,
                            style: NacarTypography.cormorant(size: 22),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _repeatAppointment(context, last),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: t.card,
                                borderRadius: BorderRadius.circular(
                                  NacarTokens.cardRadius,
                                ),
                                boxShadow: NacarTokens.cardShadow,
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      color: t.chip,
                                      child: illustrationFactory
                                          .serviceIllustration(
                                        svc.illustration,
                                        width: 56,
                                        height: 56,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          svc.name,
                                          style: NacarTypography.cormorant(
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${l10n.withStylist(sty.firstName)} · ${NacarDates.relativeLabel(last.date, clock.today)}',
                                          style: NacarTypography.jost(
                                            size: 13,
                                            color: t.ink2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: 38,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.roseSoft,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        NacarIcon(
                                          'i-repeat',
                                          size: 16,
                                          color: t.rose2,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          l10n.repeatAction,
                                          style: NacarTypography.jost(
                                            size: 13.5,
                                            weight: FontWeight.w500,
                                            color: t.rose2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Our team (68x68 avatars)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                  child: Text(
                    l10n.ourTeamTitle,
                    style: NacarTypography.cormorant(size: 22),
                  ),
                ),
                BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, homeState) {
                    return SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        itemCount: homeState.team.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final sty = homeState.team[index];
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => GoRouter.maybeOf(context)
                                ?.push('/stylists/${sty.id}'),
                            child: SizedBox(
                              width: 74,
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: t.line,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: illustrationFactory.stylistAvatar(
                                      sty.avatar,
                                      size: 62,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    sty.firstName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: NacarTypography.jost(
                                      size: 13.5,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    sty.shortRole,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: NacarTypography.jost(
                                      size: 11.5,
                                      color: t.ink3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                // Dark Promo card
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: t.ink,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned(
                          right: -18,
                          bottom: -18,
                          child: Opacity(
                            opacity: 0.9,
                            child: ClipOval(
                              child: SizedBox(
                                width: 150,
                                height: 150,
                                child: illustrationFactory.serviceIllustration(
                                  'assets/services/balayage.svg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: NacarTypography.cormorant(
                                    size: 25,
                                    color: t.white,
                                    height: 1.05,
                                  ),
                                  children: [
                                    TextSpan(text: l10n.promoTitlePrefix),
                                    TextSpan(
                                      text: l10n.promoTitleAccent,
                                      style: NacarTypography.cormorant(
                                        size: 25,
                                        style: FontStyle.italic,
                                        color: t.promoAccentText,
                                        height: 1.05,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 210),
                                child: Text(
                                  l10n.promoSubtitle,
                                  style: NacarTypography.jost(
                                    size: 13.5,
                                    color: t.white.withValues(alpha: 0.75),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 30,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: t.white.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.promoBadge,
                                      style: NacarTypography.jost(
                                        size: 12.5,
                                        color: t.white,
                                        letterSpacing: 0.8,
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

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    required this.catalog,
    required this.illustrationFactory,
  });

  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final categories = widget.catalog.getCategories();

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          BlocBuilder<ServiceSearchCubit, ServiceSearchState>(
            builder: (context, state) {
              if (_searchController.text != state.query) {
                _searchController.value = TextEditingValue(
                  text: state.query,
                  selection:
                      TextSelection.collapsed(offset: state.query.length),
                );
              }
              final cubit = context.read<ServiceSearchCubit>();

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 62, 22, 130),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.servicesTitle,
                      style: NacarTypography.cormorant(size: 34),
                    ),
                    const SizedBox(height: 16),

                    // Search bar
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: NacarTokens.cardShadow,
                      ),
                      child: Row(
                        children: [
                          NacarIcon('i-search', size: 22, color: t.ink3),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: cubit.updateQuery,
                              style:
                                  NacarTypography.jost(size: 15, color: t.ink),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: l10n.searchServicesHint,
                                hintStyle: NacarTypography.jost(
                                  size: 15,
                                  color: t.ink3,
                                ),
                              ),
                            ),
                          ),
                          if (state.query.isNotEmpty)
                            GestureDetector(
                              onTap: cubit.clearQuery,
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: NacarIcon(
                                  'i-x',
                                  size: 20,
                                  color: t.ink3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Category chips
                    SizedBox(
                      height: NacarTokens.chipHeight,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          NacarChip(
                            label: l10n.allCategories,
                            selected: state.selectedCategory == 'all',
                            onTap: () => cubit.selectCategory('all'),
                          ),
                          for (final c in categories) ...[
                            const SizedBox(width: 8),
                            NacarChip(
                              label: c.name,
                              selected: state.selectedCategory == c.id,
                              onTap: () => cubit.selectCategory(c.id),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (state.results.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(left: 2, bottom: 10),
                        child: Text(
                          Plurals.services(state.results.length),
                          style: NacarTypography.jost(
                            size: 13,
                            weight: FontWeight.w500,
                            color: t.ink2,
                          ),
                        ),
                      ),
                    ],

                    if (state.isLoading)
                      Column(
                        children: List.generate(
                          4,
                          (_) => const NacarSkeleton(height: 104),
                        ),
                      )
                    else if (state.results.isEmpty)
                      EmptyState(
                        iconName: 'i-search',
                        title: l10n.noResultsTitle(state.query),
                        subtitle: l10n.noResultsSubtitle,
                        actionLabel: l10n.seeAllServices,
                        actionStyle: NacarButtonStyle.soft,
                        onAction: cubit.resetAll,
                      )
                    else
                      Column(
                        children: [
                          for (final s in state.results)
                            ServiceTile(
                              service: s,
                              illustrationFactory: widget.illustrationFactory,
                              highlightQuery: state.query,
                              onTap: () => GoRouter.maybeOf(context)
                                  ?.push('/services/${s.id}'),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
          const TopFade(),
        ],
      ),
    );
  }
}

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({
    super.key,
    required this.serviceId,
    required this.catalog,
    required this.illustrationFactory,
  });

  final String serviceId;
  final CatalogRepository catalog;
  final IllustrationFactory illustrationFactory;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final Set<String> _selectedExtras = {};

  void _toggleExtra(String id) {
    setState(() {
      if (_selectedExtras.contains(id)) {
        _selectedExtras.remove(id);
      } else {
        _selectedExtras.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final service = widget.catalog.getServiceById(widget.serviceId);
    final category = widget.catalog.getCategoryById(service.category);
    final extras = widget.catalog.getExtrasForService(service);
    final stylists = widget.catalog.getStylistsForService(service);

    final extrasSum = _selectedExtras.fold<int>(
      0,
      (sum, id) => sum + widget.catalog.getExtraById(id).price,
    );
    final totalFromPrice = service.basePrice + extrasSum;
    final bottomLabel = _selectedExtras.isEmpty
        ? l10n.fromLabel
        : _selectedExtras.length == 1
            ? l10n.fromWithOneExtra
            : l10n.fromWithManyExtras(_selectedExtras.length);

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 330px cover illustration with bottom radius 36
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                  child: SizedBox(
                    height: 330,
                    width: double.infinity,
                    child: widget.illustrationFactory.serviceIllustration(
                      service.illustration,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NacarTag(
                        label: category.name,
                        variant: NacarTagVariant.rose,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        service.name,
                        style: NacarTypography.cormorant(size: 36),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              NacarIcon('i-clock', size: 17, color: t.ink2),
                              const SizedBox(width: 6),
                              Text(
                                NacarDates.formatDuration(service.durationMin),
                                style: NacarTypography.jost(
                                  size: 14,
                                  color: t.ink2,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              NacarIcon('i-tag', size: 17, color: t.ink2),
                              const SizedBox(width: 6),
                              Text(
                                l10n.fromPrice(Money.sol(service.basePrice)),
                                style: NacarTypography.jost(
                                  size: 16,
                                  weight: FontWeight.w500,
                                  color: t.rose2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        service.description,
                        style: NacarTypography.jost(
                          size: 14.5,
                          color: t.ink2,
                          height: 1.55,
                        ),
                      ),

                      // Includes
                      const SizedBox(height: 28),
                      Text(
                        l10n.includesTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      const SizedBox(height: 10),
                      for (final item in service.includes)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: NacarIcon(
                                  'i-check',
                                  size: 18,
                                  color: t.rose,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: NacarTypography.jost(size: 14.5),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Extras
                      const SizedBox(height: 24),
                      Text(
                        l10n.addExtraTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      const SizedBox(height: 12),
                      for (final ext in extras)
                        ExtraTile(
                          extra: ext,
                          isSelected: _selectedExtras.contains(ext.id),
                          onTap: () => _toggleExtra(ext.id),
                        ),

                      // Who performs
                      const SizedBox(height: 22),
                      Text(
                        l10n.whoPerformsTitle,
                        style: NacarTypography.cormorant(size: 22),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final st in stylists)
                            GestureDetector(
                              onTap: () => GoRouter.maybeOf(context)
                                  ?.push('/stylists/${st.id}'),
                              child: Container(
                                height: 44,
                                padding:
                                    const EdgeInsets.fromLTRB(5, 0, 14, 0),
                                decoration: BoxDecoration(
                                  color: t.card,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: t.line),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    widget.illustrationFactory.stylistAvatar(
                                      st.avatar,
                                      size: 34,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      st.firstName,
                                      style: NacarTypography.jost(
                                        size: 13.5,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                    if (st.isSenior) ...[
                                      const SizedBox(width: 6),
                                      NacarTag(
                                        label: '+${st.extraPercent} %',
                                        variant: NacarTagVariant.gold,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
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
                              l10n.finalPriceNote,
                              style: NacarTypography.jost(
                                size: 13,
                                color: t.ink2,
                                height: 1.45,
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

          const TopFade(),

          // Floating back button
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
                  GoRouter.maybeOf(context)?.go('/services');
                }
              },
            ),
          ),

          // Fixed bottom bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 34),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: NacarTokens.tabBarShadow,
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        bottomLabel,
                        style: NacarTypography.jost(
                          size: 12.5,
                          color: t.ink2,
                        ),
                      ),
                      Text(
                        Money.sol(totalFromPrice),
                        style: NacarTypography.jost(
                          size: 21,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: NacarButton(
                      label: l10n.bookAction,
                      onPressed: () {
                        context.read<BookingBloc>().add(
                              BookingStarted(
                                BookingPrefill(
                                  serviceId: service.id,
                                  extras: _selectedExtras.toList(),
                                  initialStep: 2,
                                ),
                              ),
                            );
                        GoRouter.maybeOf(context)?.push('/booking');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
