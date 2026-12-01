import 'package:material_ui/material_ui.dart';
import '../../features/appointments/domain/appointment.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import '../theme/pearl_card.dart';
import '../utils/money.dart';
import '../utils/nacar_dates.dart';
import 'illustration_factory.dart';
import 'nacar_common_widgets.dart';
import 'nacar_icon.dart';

class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({
    super.key,
    required this.appointment,
    required this.service,
    required this.stylist,
    required this.today,
    required this.illustrationFactory,
    required this.onTap,
  });

  final Appointment appointment;
  final Service service;
  final Stylist stylist;
  final DateTime today;
  final IllustrationFactory illustrationFactory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final dateObj = NacarDates.fromIso(appointment.date);
    final relLabel = NacarDates.capitalize(
      NacarDates.relativeLabel(appointment.date, today),
    );

    return PearlCard(
      withSheen: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.nextAppointmentTitle,
                style: NacarTypography.jost(
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: t.ink2,
                ),
              ),
              NacarTag(
                label: relLabel,
                variant: NacarTagVariant.rose,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 62,
                height: 70,
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      NacarDates.dowShortFor(dateObj).toUpperCase(),
                      style: NacarTypography.jost(
                        size: 11.5,
                        weight: FontWeight.w500,
                        color: t.rose,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${dateObj.day}',
                      style: NacarTypography.cormorant(
                        size: 30,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: NacarTypography.cormorant(size: 22),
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
                            l10n.withStylistAt(
                              stylist.firstName,
                              appointment.time,
                            ),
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
        ],
      ),
    );
  }
}

class AppointmentTile extends StatelessWidget {
  const AppointmentTile({
    super.key,
    required this.appointment,
    required this.service,
    required this.stylist,
    required this.isUpcoming,
    required this.illustrationFactory,
    required this.onTap,
    this.onRateTap,
    this.onRepeatTap,
  });

  final Appointment appointment;
  final Service service;
  final Stylist stylist;
  final bool isUpcoming;
  final IllustrationFactory illustrationFactory;
  final VoidCallback onTap;
  final VoidCallback? onRateTap;
  final VoidCallback? onRepeatTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final d = NacarDates.fromIso(appointment.date);

    final (statusLabel, tagVariant) = switch (appointment.status) {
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

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 66,
              decoration: BoxDecoration(
                color: isUpcoming ? t.roseSoft : t.chip,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    NacarDates.monthShortFor(d).toUpperCase(),
                    style: NacarTypography.jost(
                      size: 11,
                      weight: FontWeight.w500,
                      color: isUpcoming ? t.rose2 : t.ink2,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${d.day}',
                    style: NacarTypography.cormorant(
                      size: 27,
                      height: 1.0,
                      color: isUpcoming ? t.rose2 : t.ink2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: NacarTypography.cormorant(size: 19, height: 1.15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      illustrationFactory.stylistAvatar(
                        stylist.avatar,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${stylist.firstName} · ${NacarDates.dowShortFor(d)} ${appointment.time}',
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      NacarIcon('i-clock', size: 14, color: t.ink2),
                      const SizedBox(width: 6),
                      Text(
                        '${NacarDates.formatDuration(appointment.durationMin)} · ${Money.sol(appointment.price)}',
                        style: NacarTypography.jost(
                          size: 13,
                          color: t.ink2,
                        ),
                      ),
                    ],
                  ),
                  if (!isUpcoming) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (appointment.status == AppointmentStatus.completed) ...[
                          if (appointment.isRated)
                            Container(
                              height: 32,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: t.chip,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              alignment: Alignment.center,
                              child: StarRatingDisplay(
                                rating: appointment.rating!,
                                size: 12,
                              ),
                            )
                          else if (onRateTap != null)
                            _ActionPill(
                              icon: 'i-star',
                              label: l10n.rateAction,
                              onTap: onRateTap!,
                            ),
                          if (onRepeatTap != null)
                            _ActionPill(
                              icon: 'i-repeat',
                              label: l10n.repeatAction,
                              onTap: onRepeatTap!,
                            ),
                        ] else if (onRepeatTap != null)
                          _ActionPill(
                            icon: 'i-repeat',
                            label: l10n.bookAgainAction,
                            onTap: onRepeatTap!,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            NacarTag(
              label: statusLabel,
              variant: tagVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: t.roseSoft,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NacarIcon(icon, size: 15, color: t.rose2),
            const SizedBox(width: 5),
            Text(
              label,
              style: NacarTypography.jost(
                size: 13,
                weight: FontWeight.w500,
                color: t.rose2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
