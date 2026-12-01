import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../features/availability/domain/slot_policy.dart';
import '../../features/booking/presentation/booking_bloc.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../../features/payment/presentation/guarantee_cards_cubit.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import '../utils/money.dart';
import '../utils/nacar_dates.dart';
import '../utils/plurals.dart';
import '../utils/validators.dart';
import 'illustration_factory.dart';
import 'nacar_common_widgets.dart';
import 'nacar_icon.dart';

class BookingStepper extends StatelessWidget {
  const BookingStepper({
    super.key,
    required this.currentStep,
    this.visibleSteps = const [1, 2, 3, 4],
    required this.isStepCompleted,
    required this.canTapStep,
    required this.onStepTap,
  });

  final int currentStep;
  final List<int> visibleSteps;
  final bool Function(int step) isStepCompleted;
  final bool Function(int step) canTapStep;
  final ValueChanged<int> onStepTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final allSteps = [
      (1, 'i-scissors', l10n.step1Name),
      (2, 'i-user', l10n.step2Name),
      (3, 'i-cal', l10n.step3Name),
      (4, 'i-check', l10n.step4Name),
    ];
    final steps = [
      for (final s in allSteps)
        if (visibleSteps.contains(s.$1)) s,
    ];

    final visibleIndex = math.max(0, visibleSteps.indexOf(currentStep));
    final denom = math.max(1, visibleSteps.length - 1);
    final progress = (visibleIndex / denom).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(left: 6, right: 6, top: 4),
      child: Stack(
        children: [
          Positioned(
            left: 30,
            right: 30,
            top: 19,
            child: Container(
              height: 1.5,
              color: t.line,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 350),
                widthFactor: progress,
                child: Container(
                  height: 1.5,
                  color: t.rose,
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in steps)
                _StepCircle(
                  stepNumber: s.$1,
                  iconName: s.$2,
                  label: s.$3,
                  isCurrent: currentStep == s.$1,
                  isDone: isStepCompleted(s.$1),
                  canTap: canTapStep(s.$1),
                  onTap: () => onStepTap(s.$1),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.stepNumber,
    required this.iconName,
    required this.label,
    required this.isCurrent,
    required this.isDone,
    required this.canTap,
    required this.onTap,
  });

  final int stepNumber;
  final String iconName;
  final String label;
  final bool isCurrent;
  final bool isDone;
  final bool canTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final Color circleBg;
    final Color circleBorder;
    final Color iconColor;
    final Color labelColor;

    if (isCurrent) {
      circleBg = t.rose;
      circleBorder = t.rose;
      iconColor = t.white;
      labelColor = t.rose;
    } else if (isDone) {
      circleBg = t.card;
      circleBorder = t.rose;
      iconColor = t.rose;
      labelColor = t.ink2;
    } else {
      circleBg = t.bg;
      circleBorder = t.line;
      iconColor = t.ink3;
      labelColor = t.ink3;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canTap ? onTap : null,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleBg,
                border: Border.all(color: circleBorder, width: 1.5),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: t.rose.withValues(alpha: 0.12),
                          spreadRadius: 5,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: NacarIcon(
                isDone ? 'i-check' : iconName,
                size: 19,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NacarTypography.jost(
                size: 12.5,
                weight: FontWeight.w500,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.service,
    required this.illustrationFactory,
    this.inBookingFlow = false,
    this.isSelected = false,
    this.overridePriceLabel,
    this.highlightQuery = '',
    required this.onTap,
  });

  final Service service;
  final IllustrationFactory illustrationFactory;
  final bool inBookingFlow;
  final bool isSelected;
  final String? overridePriceLabel;
  final String highlightQuery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final priceLabel =
        overridePriceLabel ?? l10n.fromPrice(Money.sol(service.basePrice));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        decoration: BoxDecoration(
          color: isSelected ? t.selectedCardBg : t.card,
          borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
          border: Border.all(
            color: isSelected ? t.rose : t.transparent,
            width: 1.5,
          ),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(NacarTokens.serviceThumbRadius),
              child: Container(
                width: 84,
                height: 84,
                color: t.chip,
                child: illustrationFactory.serviceIllustration(
                  service.illustration,
                  fit: BoxFit.contain,
                  width: 84,
                  height: 84,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightedServiceName(
                    name: service.name,
                    query: highlightQuery,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      NacarIcon('i-clock', size: 14, color: t.ink2),
                      const SizedBox(width: 6),
                      Text(
                        NacarDates.formatDuration(service.durationMin),
                        style: NacarTypography.jost(
                          size: 13,
                          color: t.ink2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    priceLabel,
                    style: NacarTypography.jost(
                      size: 14.5,
                      weight: FontWeight.w500,
                      color: t.rose2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (inBookingFlow)
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? t.rose : t.transparent,
                  border: Border.all(
                    color: isSelected ? t.rose : t.line,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: isSelected
                    ? NacarIcon('i-check', size: 15, color: t.white)
                    : null,
              )
            else
              NacarIcon('i-chev', size: 22, color: t.ink3),
          ],
        ),
      ),
    );
  }
}

class _HighlightedServiceName extends StatelessWidget {
  const _HighlightedServiceName({
    required this.name,
    required this.query,
  });

  final String name;
  final String query;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final baseStyle = NacarTypography.cormorant(size: 19, height: 1.15);
    final q = SearchNormalizer.normalize(query.trim());
    if (q.isEmpty) {
      return Text(name, style: baseStyle);
    }
    final normName = SearchNormalizer.normalize(name);
    final idx = normName.indexOf(q);
    if (idx < 0 || idx + q.length > name.length) {
      return Text(name, style: baseStyle);
    }
    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          if (idx > 0) TextSpan(text: name.substring(0, idx)),
          TextSpan(
            text: name.substring(idx, idx + q.length),
            style: baseStyle.copyWith(color: t.rose),
          ),
          if (idx + q.length < name.length)
            TextSpan(text: name.substring(idx + q.length)),
        ],
      ),
    );
  }
}

class ExtraTile extends StatelessWidget {
  const ExtraTile({
    super.key,
    required this.extra,
    required this.isSelected,
    required this.onTap,
  });

  final Extra extra;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? t.selectedCardBg : t.card,
          borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
          border: Border.all(
            color: isSelected ? t.rose : t.transparent,
            width: 1.5,
          ),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    extra.name,
                    style: NacarTypography.jost(
                      size: 15,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+${NacarDates.formatDuration(extra.durationMin)}',
                    style: NacarTypography.jost(
                      size: 12.5,
                      color: t.ink2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '+${Money.sol(extra.price)}',
              style: NacarTypography.jost(
                size: 14.5,
                weight: FontWeight.w500,
                color: t.rose2,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? t.rose : t.transparent,
                border: Border.all(
                  color: isSelected ? t.rose : t.line,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: isSelected ? 0.125 : 0.0, // 45 deg
                child: NacarIcon(
                  'i-plus',
                  size: 16,
                  color: isSelected ? t.white : t.ink2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StylistTile extends StatelessWidget {
  const StylistTile({
    super.key,
    required this.choice,
    this.stylist,
    required this.isSelected,
    required this.price,
    this.nextFreeLabel,
    this.isFavorite = false,
    required this.illustrationFactory,
    required this.onSelect,
    this.onViewProfile,
  });

  final StylistChoice choice;
  final Stylist? stylist;
  final bool isSelected;
  final int price;
  final String? nextFreeLabel;
  final bool isFavorite;
  final IllustrationFactory illustrationFactory;
  final VoidCallback onSelect;
  final VoidCallback? onViewProfile;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final isAny = choice.isAny || stylist == null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelect,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? t.selectedCardBg : t.card,
          borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
          border: Border.all(
            color: isSelected ? t.rose : t.transparent,
            width: 1.5,
          ),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? t.rose : t.transparent,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isAny
                  ? Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: t.pearl,
                        border: Border.all(color: t.line),
                      ),
                      alignment: Alignment.center,
                      child: NacarIcon('i-users', size: 22, color: t.rose),
                    )
                  : illustrationFactory.stylistAvatar(
                      stylist!.avatar,
                      size: 50,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: isAny
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.anyStylistTitle,
                          style: NacarTypography.cormorant(
                            size: 19,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.anyStylistSubtitle,
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stylist!.name,
                          style: NacarTypography.cormorant(
                            size: 19,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stylist!.role,
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                NacarIcon(
                                  'i-star',
                                  size: 13,
                                  color: t.gold,
                                  filled: true,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  stylist!.rating.toStringAsFixed(1),
                                  style: NacarTypography.jost(
                                    size: 12.5,
                                    color: t.ink,
                                  ),
                                ),
                              ],
                            ),
                            if (nextFreeLabel != null)
                              Text(
                                l10n.freeAtSlot(nextFreeLabel!.toLowerCase()),
                                style: NacarTypography.jost(
                                  size: 12.5,
                                  color: t.ink2,
                                ),
                              ),
                            if (isFavorite)
                              NacarTag(
                                label: l10n.favoriteTag,
                                variant: NacarTagVariant.rose,
                              ),
                          ],
                        ),
                        if (onViewProfile != null) ...[
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: onViewProfile,
                            child: Text(
                              l10n.viewProfile,
                              style: NacarTypography.jost(
                                size: 12.5,
                                weight: FontWeight.w500,
                                color: t.rose,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.sol(price),
                  style: NacarTypography.jost(
                    size: 14,
                    weight: FontWeight.w500,
                    color: t.rose2,
                  ),
                ),
                if (!isAny && stylist!.isSenior)
                  Text(
                    l10n.seniorLabel,
                    style: NacarTypography.jost(
                      size: 11.5,
                      color: t.ink3,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DayStrip extends StatefulWidget {
  const DayStrip({
    super.key,
    required this.days,
    required this.selectedDateIso,
    required this.todayIso,
    required this.onSelectDate,
  });

  final List<DayStripItem> days;
  final String? selectedDateIso;
  final String todayIso;
  final ValueChanged<String> onSelectDate;

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(covariant DayStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDateIso != widget.selectedDateIso) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  void _scrollToSelected() {
    if (!mounted || !_scrollController.hasClients) return;
    final idx =
        widget.days.indexWhere((d) => d.isoDate == widget.selectedDateIso);
    if (idx < 0) return;
    const itemSpan = NacarTokens.dayStripWidth + 8.0;
    final viewport = _scrollController.position.viewportDimension;
    final target = math.max(
      0.0,
      math.min(
        _scrollController.position.maxScrollExtent,
        idx * itemSpan - viewport / 2 + NacarTokens.dayStripWidth / 2 + 22,
      ),
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: NacarTokens.dayStripHeight + 10,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 6),
        itemCount: widget.days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = widget.days[index];
          final dateObj = NacarDates.fromIso(item.isoDate);
          final isToday = item.isoDate == widget.todayIso;
          final isSelected = item.isoDate == widget.selectedDateIso;
          final dowLabel = isToday
              ? l10n.todayLabel
              : NacarDates.capitalize(NacarDates.dowShortFor(dateObj));

          return _DayStripCell(
            item: item,
            dowLabel: dowLabel,
            dayNumber: dateObj.day,
            isSelected: isSelected,
            onTap: item.isClosed
                ? null
                : () => widget.onSelectDate(item.isoDate),
          );
        },
      ),
    );
  }
}

class _DayStripCell extends StatelessWidget {
  const _DayStripCell({
    required this.item,
    required this.dowLabel,
    required this.dayNumber,
    required this.isSelected,
    this.onTap,
  });

  final DayStripItem item;
  final String dowLabel;
  final int dayNumber;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final Color? dotColor = switch (item.dot) {
      DayAvailabilityDot.none => null,
      DayAvailabilityDot.low => isSelected ? t.white : t.warn,
      DayAvailabilityDot.normal => isSelected ? t.white : t.rose,
    };

    final child = Container(
      width: NacarTokens.dayStripWidth,
      height: NacarTokens.dayStripHeight,
      decoration: BoxDecoration(
        color: item.isClosed
            ? t.transparent
            : isSelected
                ? t.rose
                : t.card,
        borderRadius: BorderRadius.circular(NacarTokens.dayStripRadius),
        border: item.isClosed
            ? null
            : Border.all(
                color: isSelected ? t.rose : t.line,
              ),
        boxShadow: isSelected ? NacarTokens.primaryButtonShadow : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            dowLabel,
            style: NacarTypography.jost(
              size: 12,
              color: item.isClosed
                  ? t.ink3
                  : isSelected
                      ? t.white.withValues(alpha: 0.85)
                      : t.ink2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$dayNumber',
            style: NacarTypography.cormorant(
              size: 23,
              color: item.isClosed || item.isFull
                  ? (isSelected ? t.white : t.ink3)
                  : isSelected
                      ? t.white
                      : t.ink,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor ?? t.transparent,
            ),
          ),
        ],
      ),
    );

    final wrapped = item.isClosed
        ? CustomPaint(
            painter: _DashedRRectPainter(
              color: t.line,
              radius: NacarTokens.dayStripRadius,
            ),
            child: child,
          )
        : child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: wrapped,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final next = math.min(d + 4.0, metric.length);
        canvas.drawPath(metric.extractPath(d, next), paint);
        d += 8.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.morningSlots,
    required this.afternoonSlots,
    required this.eveningSlots,
    required this.selectedTime,
    required this.onSelectTime,
  });

  final List<TimeSlotInfo> morningSlots;
  final List<TimeSlotInfo> afternoonSlots;
  final List<TimeSlotInfo> eveningSlots;
  final String? selectedTime;
  final ValueChanged<String> onSelectTime;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final groups = [
      (l10n.morningTitle, 'i-sun', morningSlots),
      (l10n.afternoonTitle, 'i-sunset', afternoonSlots),
      (l10n.eveningTitle, 'i-moon', eveningSlots),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final g in groups)
          if (g.$3.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                NacarIcon(g.$2, size: 17, color: t.gold),
                const SizedBox(width: 8),
                Text(
                  g.$1,
                  style: NacarTypography.jost(
                    size: 13.5,
                    weight: FontWeight.w500,
                    color: t.ink2,
                  ),
                ),
                const Spacer(),
                Text(
                  Plurals.hours(g.$3.length),
                  style: NacarTypography.jost(
                    size: 13.5,
                    color: t.ink3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ThreeColumnSlotWrap(
              slots: g.$3,
              selectedTime: selectedTime,
              onSelectTime: onSelectTime,
            ),
          ],
        const SizedBox(height: 14),
        Row(
          children: [
            _LegendDot(color: t.gold, label: l10n.legendMostRequested),
            const SizedBox(width: 16),
            _LegendDot(color: t.warn, label: l10n.legendLastSpot),
          ],
        ),
      ],
    );
  }
}

class _ThreeColumnSlotWrap extends StatelessWidget {
  const _ThreeColumnSlotWrap({
    required this.slots,
    required this.selectedTime,
    required this.onSelectTime,
  });

  final List<TimeSlotInfo> slots;
  final String? selectedTime;
  final ValueChanged<String> onSelectTime;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth - 20) / 3.0;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final slot in slots)
              SizedBox(
                width: colWidth > 0 ? colWidth : 100,
                height: NacarTokens.slotHeight,
                child: _SlotButton(
                  slot: slot,
                  isSelected: selectedTime == slot.hhmm,
                  tokens: t,
                  onTap: () => onSelectTime(slot.hhmm),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SlotButton extends StatelessWidget {
  const _SlotButton({
    required this.slot,
    required this.isSelected,
    required this.tokens,
    required this.onTap,
  });

  final TimeSlotInfo slot;
  final bool isSelected;
  final NacarTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color? dotColor = switch (slot.mark) {
      SlotMark.none => null,
      SlotMark.popular => isSelected ? tokens.white : tokens.gold,
      SlotMark.lastSpot => isSelected ? tokens.white : tokens.warn,
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: NacarTokens.slotHeight,
        decoration: BoxDecoration(
          color: isSelected ? tokens.rose : tokens.card,
          borderRadius: BorderRadius.circular(NacarTokens.slotRadius),
          border: Border.all(
            color: isSelected ? tokens.rose : tokens.line,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              slot.hhmm,
              style: NacarTypography.jost(
                size: 16,
                weight: FontWeight.w500,
                color: isSelected ? tokens.white : tokens.ink,
              ),
            ),
            if (dotColor != null)
              Positioned(
                top: 6,
                right: 7,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: NacarTypography.jost(
            size: 12.5,
            color: t.ink2,
          ),
        ),
      ],
    );
  }
}

class NoSlotsCard extends StatelessWidget {
  const NoSlotsCard({
    super.key,
    required this.dateIso,
    required this.isAnyStylist,
    this.stylistFirstName,
    required this.alternatives,
    required this.onSelectAlternativeDate,
    this.onSwitchToAnyStylist,
    required this.onOpenWaitlist,
  });

  final String dateIso;
  final bool isAnyStylist;
  final String? stylistFirstName;
  final List<BookingAlternativeDay> alternatives;
  final ValueChanged<String> onSelectAlternativeDate;
  final VoidCallback? onSwitchToAnyStylist;
  final VoidCallback onOpenWaitlist;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final shortDate = NacarDates.formatShort(dateIso);

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.roseSoft,
            ),
            alignment: Alignment.center,
            child: NacarIcon('i-wait', size: 22, color: t.rose),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.noSlotsTitle(shortDate),
            textAlign: TextAlign.center,
            style: NacarTypography.cormorant(size: 21),
          ),
          const SizedBox(height: 4),
          Text(
            isAnyStylist
                ? l10n.noSlotsTeamSubtitle
                : l10n.noSlotsStylistSubtitle(stylistFirstName ?? ''),
            textAlign: TextAlign.center,
            style: NacarTypography.jost(
              size: 14,
              color: t.ink2,
            ),
          ),
          const SizedBox(height: 14),
          if (alternatives.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final alt in alternatives)
                  NacarChip(
                    small: true,
                    label: l10n.altDayChip(
                      NacarDates.capitalize(NacarDates.formatShort(alt.isoDate)),
                      alt.freeCount,
                    ),
                    onTap: () => onSelectAlternativeDate(alt.isoDate),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (!isAnyStylist && onSwitchToAnyStylist != null) ...[
            GestureDetector(
              onTap: onSwitchToAnyStylist,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  l10n.seeSlotsAnyStylist,
                  style: NacarTypography.jost(
                    size: 14.5,
                    weight: FontWeight.w500,
                    color: t.rose,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: NacarButton(
              label: l10n.notifyMeWaitlist,
              style: NacarButtonStyle.line,
              small: true,
              leadingIcon: 'i-bell',
              onPressed: onOpenWaitlist,
            ),
          ),
        ],
      ),
    );
  }
}

class BookingSummaryBar extends StatelessWidget {
  const BookingSummaryBar({
    super.key,
    required this.service,
    required this.extrasCount,
    required this.subtitleBits,
    required this.price,
    required this.hasStylistChosen,
    required this.isStep4Confirm,
    required this.buttonLabel,
    required this.canContinue,
    required this.illustrationFactory,
    required this.onContinue,
    this.slideWidget,
  });

  final Service? service;
  final int extrasCount;
  final String subtitleBits;
  final int price;
  final bool hasStylistChosen;
  final bool isStep4Confirm;
  final String buttonLabel;
  final bool canContinue;
  final IllustrationFactory illustrationFactory;
  final VoidCallback onContinue;
  final Widget? slideWidget;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.26, 1.0],
          colors: [
            t.bg.withValues(alpha: 0.0),
            t.bg,
            t.bg,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (service != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: NacarTokens.cardShadow,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 38,
                      height: 38,
                      color: t.chip,
                      child: illustrationFactory.serviceIllustration(
                        service!.illustration,
                        width: 38,
                        height: 38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          extrasCount > 0
                              ? '${service!.name} + ${Plurals.extras(extrasCount)}'
                              : service!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NacarTypography.jost(
                            size: 14,
                            weight: FontWeight.w500,
                            color: t.ink,
                          ),
                        ),
                        Text(
                          subtitleBits,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NacarTypography.jost(
                            size: 13.5,
                            color: t.ink2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasStylistChosen
                        ? Money.sol(price)
                        : l10n.fromPriceLower(Money.sol(price)),
                    style: NacarTypography.jost(
                      size: 15,
                      weight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isStep4Confirm && slideWidget != null)
            slideWidget!
          else
            NacarButton(
              label: buttonLabel,
              withTrailingChevron: true,
              onPressed: canContinue ? onContinue : null,
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NacarIcon('i-lock', size: 15, color: t.ink3),
              const SizedBox(width: 7),
              Text(
                l10n.noChargesNowTrust,
                style: NacarTypography.jost(
                  size: 12.5,
                  color: t.ink3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.service,
    required this.extrasNames,
    required this.stylist,
    required this.isAssignedFromAny,
    required this.dateIso,
    required this.startTime,
    required this.durationMin,
    required this.totalPrice,
    required this.illustrationFactory,
    required this.onChangeStylist,
    required this.onChangeDate,
  });

  final Service service;
  final List<String> extrasNames;
  final Stylist stylist;
  final bool isAssignedFromAny;
  final String dateIso;
  final String startTime;
  final int durationMin;
  final int totalPrice;
  final IllustrationFactory illustrationFactory;
  final VoidCallback onChangeStylist;
  final VoidCallback onChangeDate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final startMin = NacarDates.toMin(startTime);
    final endTime = NacarDates.hm(startMin + durationMin);
    final subline = extrasNames.isNotEmpty
        ? extrasNames.join(' · ')
        : service.shortDescription;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(NacarTokens.serviceThumbRadius),
                  child: Container(
                    width: 92,
                    height: 92,
                    color: t.chip,
                    child: illustrationFactory.serviceIllustration(
                      service.illustration,
                      width: 92,
                      height: 92,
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
                        style: NacarTypography.cormorant(size: 23),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subline,
                        style: NacarTypography.jost(
                          size: 13,
                          color: t.ink2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Money.sol(totalPrice),
                        style: NacarTypography.jost(
                          size: 15,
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
          Divider(height: 1, color: t.line),
          _ReviewRow(
            icon: 'i-user',
            label: l10n.stylistLabel,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                illustrationFactory.stylistAvatar(stylist.avatar, size: 26),
                const SizedBox(width: 8),
                Text(
                  stylist.firstName,
                  style: NacarTypography.jost(
                    size: 14.5,
                    weight: FontWeight.w500,
                  ),
                ),
                if (isAssignedFromAny) ...[
                  const SizedBox(width: 6),
                  NacarTag(
                    label: l10n.assignedBadge,
                    variant: NacarTagVariant.muted,
                  ),
                ],
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onChangeStylist,
                  child: Text(
                    l10n.change,
                    style: NacarTypography.jost(
                      size: 13,
                      weight: FontWeight.w500,
                      color: t.rose,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.line),
          _ReviewRow(
            icon: 'i-cal',
            label: l10n.dateLabel,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    NacarDates.capitalize(NacarDates.formatLong(dateIso)),
                    style: NacarTypography.jost(
                      size: 14.5,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onChangeDate,
                  child: Text(
                    l10n.change,
                    style: NacarTypography.jost(
                      size: 13,
                      weight: FontWeight.w500,
                      color: t.rose,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.line),
          _ReviewRow(
            icon: 'i-clock',
            label: l10n.timeLabel,
            trailing: Text(
              '$startTime – $endTime',
              style: NacarTypography.jost(
                size: 14.5,
                weight: FontWeight.w500,
              ),
            ),
          ),
          Divider(height: 1, color: t.line),
          _ReviewRow(
            icon: 'i-timer',
            label: l10n.durationLabel,
            trailing: Text(
              NacarDates.formatDuration(durationMin),
              style: NacarTypography.jost(
                size: 14.5,
                weight: FontWeight.w500,
              ),
            ),
          ),
          Divider(height: 1, color: t.line),
          _ReviewRow(
            icon: 'i-tag',
            label: l10n.totalToPayAtSalon,
            trailing: Text(
              Money.sol(totalPrice),
              style: NacarTypography.jost(
                size: 18,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.icon,
    required this.label,
    required this.trailing,
  });

  final String icon;
  final String label;
  final Widget trailing;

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
            style: NacarTypography.jost(
              size: 14.5,
              color: t.ink2,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing,
            ),
          ),
        ],
      ),
    );
  }
}

class GuaranteeCardTile extends StatelessWidget {
  const GuaranteeCardTile({
    super.key,
    this.card,
    required this.onTap,
  });

  final GuaranteeCard? card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final hasCard = card != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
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
              child: NacarIcon('i-card', size: 22, color: t.rose),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.guaranteeCardTitle,
                    style: NacarTypography.jost(
                      size: 15,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasCard
                        ? l10n.guaranteeCardSubSelected(
                            card!.brand,
                            card!.last4,
                          )
                        : l10n.guaranteeCardSubEmpty,
                    style: NacarTypography.jost(
                      size: 13,
                      color: t.ink2,
                    ),
                  ),
                ],
              ),
            ),
            NacarIcon(
              hasCard ? 'i-chev' : 'i-plus',
              size: 22,
              color: t.ink3,
            ),
          ],
        ),
      ),
    );
  }
}

class GuaranteeNote extends StatelessWidget {
  const GuaranteeNote({
    super.key,
    required this.onViewPolicyTap,
  });

  final VoidCallback onViewPolicyTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.only(top: 12),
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
            child: NacarIcon('i-lock', size: 20, color: t.goldLockText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              children: [
                Text(
                  l10n.guaranteeLockNote,
                  style: NacarTypography.jost(
                    size: 13.5,
                    color: t.goldLockText,
                    height: 1.45,
                  ),
                ),
                GestureDetector(
                  onTap: onViewPolicyTap,
                  child: Text(
                    l10n.viewPolicyLink,
                    style: NacarTypography.jost(
                      size: 13.5,
                      weight: FontWeight.w500,
                      color: t.rose2,
                      decoration: TextDecoration.underline,
                      decorationColor: t.rose2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
