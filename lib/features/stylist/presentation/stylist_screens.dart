import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/nacar_tokens.dart';
import '../../../core/theme/nacar_typography.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/illustration_factory.dart';
import '../../../core/widgets/nacar_common_widgets.dart';
import '../../../core/widgets/nacar_icon.dart';
import '../../../core/widgets/nacar_sheets.dart';
import '../../../l10n/l10n_ext.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../availability/data/availability_repository.dart';
import '../../booking/domain/booking_draft.dart';
import '../../booking/presentation/booking_bloc.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';
import 'favorites_cubit.dart';
import 'stylist_profile_cubit.dart';

class StylistProfileScreen extends StatelessWidget {
  const StylistProfileScreen({
    super.key,
    required this.stylistId,
    required this.catalog,
    required this.availability,
    required this.appointments,
    required this.illustrationFactory,
  });

  final String stylistId;
  final CatalogRepository catalog;
  final AvailabilityRepository availability;
  final AppointmentRepository appointments;
  final IllustrationFactory illustrationFactory;

  void _toggleFavorite(BuildContext context, Stylist stylist) {
    final l10n = context.l10n;
    final favCubit = context.read<FavoritesCubit>();
    final toastCubit = context.read<ToastCubit>();
    final added = favCubit.toggle(stylist.id);
    if (added) {
      toastCubit.show(l10n.toastFavoriteAdded(stylist.firstName));
    } else {
      toastCubit.show(
        l10n.toastFavoriteRemoved(stylist.firstName),
        action: ToastAction(
          label: l10n.undo,
          onPressed: () => favCubit.add(stylist.id),
        ),
      );
    }
  }

  void _openAllReviewsSheet(
    BuildContext context,
    Stylist stylist,
    List<StylistReviewSample> reviews,
  ) {
    final l10n = context.l10n;
    showNacarSheet<void>(
      context: context,
      builder: (_) => InfoSheet(
        title: l10n.stylistReviewsSheetTitle(stylist.firstName),
        child: Column(
          children: [
            for (final r in reviews) _ReviewItemCard(review: r),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StylistProfileCubit(
        catalog: catalog,
        availability: availability,
        appointments: appointments,
        initialStylistId: stylistId,
      ),
      child: BlocBuilder<StylistProfileCubit, StylistProfileState>(
        builder: (context, state) {
          final t = context.tokens;
          final l10n = context.l10n;
          final st = state.stylist;

          return Scaffold(
            backgroundColor: t.bg,
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 150),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header centered block
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 84, 22, 0),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: t.card,
                                  boxShadow: NacarTokens.cardShadow,
                                ),
                                child: illustrationFactory.stylistAvatar(
                                  st.avatar,
                                  size: 128,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              st.name,
                              textAlign: TextAlign.center,
                              style: NacarTypography.cormorant(size: 34),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              st.role,
                              textAlign: TextAlign.center,
                              style: NacarTypography.jost(
                                size: 14.5,
                                color: t.ink2,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 3 stats row
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: t.line),
                                      ),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            NacarIcon(
                                              'i-star',
                                              size: 16,
                                              color: t.gold,
                                              filled: true,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              st.rating.toStringAsFixed(1),
                                              style: NacarTypography.cormorant(
                                                size: 22,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          l10n.reviewsCount(st.reviewCount),
                                          style: NacarTypography.jost(
                                            size: 12.5,
                                            color: t.ink2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: t.line),
                                      ),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${st.years}',
                                          style: NacarTypography.cormorant(
                                            size: 22,
                                          ),
                                        ),
                                        Text(
                                          l10n.yearsExperience,
                                          style: NacarTypography.jost(
                                            size: 12.5,
                                            color: t.ink2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${state.completedVisitsWithUser}',
                                          style: NacarTypography.cormorant(
                                            size: 22,
                                          ),
                                        ),
                                        Text(
                                          l10n.visitsWithYou,
                                          style: NacarTypography.jost(
                                            size: 12.5,
                                            color: t.ink2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            Container(
                              height: 36,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: t.successSoft,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  NacarIcon(
                                    'i-clock',
                                    size: 17,
                                    color: t.success,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.nextFreeSlot(state.nextFreeLabel),
                                    style: NacarTypography.jost(
                                      size: 13.5,
                                      weight: FontWeight.w500,
                                      color: t.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Body content
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 28),
                            Text(
                              l10n.aboutStylistTitle(st.firstName),
                              style: NacarTypography.cormorant(size: 22),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              st.bio,
                              style: NacarTypography.jost(
                                size: 14.5,
                                color: t.ink2,
                                height: 1.55,
                              ),
                            ),

                            const SizedBox(height: 28),
                            Text(
                              l10n.specialtiesTitle,
                              style: NacarTypography.cormorant(size: 22),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final spec in st.specialties)
                                  NacarChip(
                                    small: true,
                                    label: spec,
                                  ),
                              ],
                            ),

                            const SizedBox(height: 28),
                            Text(
                              l10n.portfolioTitle,
                              style: NacarTypography.cormorant(size: 22),
                            ),
                            const SizedBox(height: 12),
                            _StylistPortfolioGrid(
                              portfolio: st.portfolio,
                              illustrationFactory: illustrationFactory,
                            ),

                            const SizedBox(height: 28),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.reviewsTitle,
                                  style: NacarTypography.cormorant(size: 22),
                                ),
                                GestureDetector(
                                  onTap: () => _openAllReviewsSheet(
                                    context,
                                    st,
                                    state.sampleReviews,
                                  ),
                                  child: Text(
                                    l10n.seeAllReviews(st.reviewCount),
                                    style: NacarTypography.jost(
                                      size: 14,
                                      weight: FontWeight.w500,
                                      color: t.rose,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (final rev in state.sampleReviews.take(2))
                              _ReviewItemCard(review: rev),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const TopFade(),

                // Top bar with back + favorite heart
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: BlocBuilder<FavoritesCubit, Set<String>>(
                    builder: (context, favs) {
                      final isFav = favs.contains(st.id);
                      return NacarTopBar(
                        transparentBackground: true,
                        onBack: () {
                          if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                            context.pop();
                          } else {
                            GoRouter.maybeOf(context)?.go('/home');
                          }
                        },
                        trailing: NacarIconButton(
                          iconName: 'i-heart',
                          semanticLabel: l10n.favoriteTag,
                          iconColor: isFav ? t.rose : t.ink,
                          filledIcon: isFav,
                          onPressed: () => _toggleFavorite(context, st),
                        ),
                      );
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
                    child: NacarButton(
                      label: l10n.bookWithStylist(st.firstName),
                      onPressed: () {
                        context.read<BookingBloc>().add(
                              BookingStarted(
                                BookingPrefill(
                                  stylist: StylistChoice.specific(st.id),
                                  lockedStylistId: st.id,
                                  initialStep: 1,
                                ),
                              ),
                            );
                        GoRouter.maybeOf(context)?.push('/booking');
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 3-column grid where the first item spans two rows (`grid-row: span 2`).
class _StylistPortfolioGrid extends StatelessWidget {
  const _StylistPortfolioGrid({
    required this.portfolio,
    required this.illustrationFactory,
  });

  final List<String> portfolio;
  final IllustrationFactory illustrationFactory;

  @override
  Widget build(BuildContext context) {
    if (portfolio.length < 5) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth - 16) / 3.0;
        final tallHeight = colWidth * 2 + 8;
        return SizedBox(
          height: tallHeight,
          child: Row(
            children: [
              SizedBox(
                width: colWidth,
                height: tallHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: illustrationFactory.serviceIllustration(
                    portfolio[0],
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: colWidth,
                height: tallHeight,
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: illustrationFactory.serviceIllustration(
                          portfolio[1],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: illustrationFactory.serviceIllustration(
                          portfolio[3],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: colWidth,
                height: tallHeight,
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: illustrationFactory.serviceIllustration(
                          portfolio[2],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: illustrationFactory.serviceIllustration(
                          portfolio[4],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewItemCard extends StatelessWidget {
  const _ReviewItemCard({required this.review});

  final StylistReviewSample review;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.roseSoft,
                ),
                alignment: Alignment.center,
                child: Text(
                  review.author[0],
                  style: NacarTypography.cormorant(
                    size: 16,
                    color: t.rose2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: NacarTypography.jost(
                        size: 14.5,
                        weight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      review.when,
                      style: NacarTypography.jost(
                        size: 12,
                        color: t.ink3,
                      ),
                    ),
                  ],
                ),
              ),
              StarRatingDisplay(rating: review.rating),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: NacarTypography.jost(
              size: 14,
              color: t.ink2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.catalog,
    required this.availability,
    required this.illustrationFactory,
  });

  final CatalogRepository catalog;
  final AvailabilityRepository availability;
  final IllustrationFactory illustrationFactory;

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
            child: BlocBuilder<FavoritesCubit, Set<String>>(
              builder: (context, favIds) {
                final favStylists = catalog
                    .getStylists()
                    .where((s) => favIds.contains(s.id))
                    .toList();

                if (favStylists.isEmpty) {
                  return EmptyState(
                    iconName: 'i-heart',
                    title: l10n.noFavoritesTitle,
                    subtitle: l10n.noFavoritesSubtitle,
                    actionLabel: l10n.meetTheTeamAction,
                    actionStyle: NacarButtonStyle.soft,
                    onAction: () =>
                        GoRouter.maybeOf(context)?.push('/stylists/sofia'),
                  );
                }

                return Column(
                  children: [
                    for (final st in favStylists)
                      Builder(
                        builder: (context) {
                          final nf = availability.nextFreeForStylist(st.id);
                          final nfLabel = availability
                              .formatNextFreeLabel(nf)
                              .toLowerCase();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: t.card,
                              borderRadius: BorderRadius.circular(
                                NacarTokens.cardRadius,
                              ),
                              boxShadow: NacarTokens.cardShadow,
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => GoRouter.maybeOf(context)
                                      ?.push('/stylists/${st.id}'),
                                  child: illustrationFactory.stylistAvatar(
                                    st.avatar,
                                    size: 50,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => GoRouter.maybeOf(context)
                                        ?.push('/stylists/${st.id}'),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          st.name,
                                          style: NacarTypography.cormorant(
                                            size: 19,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          st.role,
                                          style: NacarTypography.jost(
                                            size: 13,
                                            color: t.ink2,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Row(
                                          children: [
                                            NacarIcon(
                                              'i-star',
                                              size: 13,
                                              color: t.gold,
                                              filled: true,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              st.rating.toStringAsFixed(1),
                                              style: NacarTypography.jost(
                                                size: 12.5,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Flexible(
                                              child: Text(
                                                l10n.freeAtSlot(nfLabel),
                                                style: NacarTypography.jost(
                                                  size: 12.5,
                                                  color: t.ink2,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    NacarIconButton(
                                      iconName: 'i-heart',
                                      size: 36,
                                      ghost: true,
                                      iconColor: t.rose,
                                      filledIcon: true,
                                      onPressed: () {
                                        final favCubit =
                                            context.read<FavoritesCubit>();
                                        favCubit.remove(st.id);
                                        context.read<ToastCubit>().show(
                                              l10n.toastFavoriteRemoved(
                                                st.firstName,
                                              ),
                                              action: ToastAction(
                                                label: l10n.undo,
                                                onPressed: () =>
                                                    favCubit.add(st.id),
                                              ),
                                            );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    NacarChip(
                                      small: true,
                                      selected: true,
                                      label: l10n.bookAction,
                                      onTap: () {
                                        context.read<BookingBloc>().add(
                                              BookingStarted(
                                                BookingPrefill(
                                                  stylist:
                                                      StylistChoice.specific(
                                                    st.id,
                                                  ),
                                                  lockedStylistId: st.id,
                                                  initialStep: 1,
                                                ),
                                              ),
                                            );
                                        GoRouter.maybeOf(context)
                                            ?.push('/booking');
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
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
              title: l10n.favoritesScreenTitle,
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
