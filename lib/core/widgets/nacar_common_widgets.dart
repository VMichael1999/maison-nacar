import 'dart:io' show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import 'nacar_icon.dart';

class NacarWordmark extends StatelessWidget {
  const NacarWordmark({
    super.key,
    this.fontSize = 15,
    this.color,
  });

  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Text(
      l10n.brandWordmark,
      style: NacarTypography.wordmark(
        size: fontSize,
        color: color ?? context.tokens.ink,
      ),
    );
  }
}

class TopFade extends StatelessWidget {
  const TopFade({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 82,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 54.0 / 82.0, 1.0],
              colors: [
                t.bg,
                t.bg,
                t.bg.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NacarIconButton extends StatelessWidget {
  const NacarIconButton({
    super.key,
    required this.iconName,
    this.onPressed,
    this.ghost = false,
    this.showBadgeDot = false,
    this.iconColor,
    this.filledIcon = false,
    this.semanticLabel,
    this.size = 44,
  });

  final String iconName;
  final VoidCallback? onPressed;
  final bool ghost;
  final bool showBadgeDot;
  final Color? iconColor;
  final bool filledIcon;
  final String? semanticLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ghost ? t.transparent : t.card,
            boxShadow: ghost ? null : NacarTokens.cardShadow,
          ),
          alignment: Alignment.center,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              NacarIcon(
                iconName,
                size: 22,
                color: iconColor ?? t.ink,
                filled: filledIcon,
              ),
              if (showBadgeDot)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.rose,
                      border: Border.all(color: t.card, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NacarTopBar extends StatelessWidget {
  const NacarTopBar({
    super.key,
    this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.transparentBackground = false,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool transparentBackground;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 58, 18, 10),
      decoration: transparentBackground
          ? null
          : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.78, 1.0],
                colors: [
                  t.bg,
                  t.bg,
                  t.bg.withValues(alpha: 0.0),
                ],
              ),
            ),
      child: Row(
        children: [
          if (onBack != null)
            NacarIconButton(
              iconName: 'i-back',
              semanticLabel: l10n.back,
              onPressed: onBack,
            )
          else
            const SizedBox(width: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty)
                  Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: NacarTypography.cormorant(size: 21),
                  ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: NacarTypography.jost(
                      size: 12.5,
                      color: t.ink2,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}

enum NacarButtonStyle {
  primary,
  line,
  soft,
  dark,
  danger,
  dangerLine,
}

class NacarButton extends StatelessWidget {
  const NacarButton({
    super.key,
    required this.label,
    this.onPressed,
    this.style = NacarButtonStyle.primary,
    this.small = false,
    this.leadingIcon,
    this.withTrailingChevron = false,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final NacarButtonStyle style;
  final bool small;
  final String? leadingIcon;
  final bool withTrailingChevron;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onPressed != null && !isLoading;
    final height =
        small ? NacarTokens.buttonSmallHeight : NacarTokens.buttonHeight;
    final radius =
        small ? NacarTokens.buttonSmallRadius : NacarTokens.buttonRadius;

    Color bgColor;
    Color textColor;
    Border? border;
    List<BoxShadow>? shadow;

    if (!enabled && style == NacarButtonStyle.primary) {
      bgColor = t.disabledButtonBg;
      textColor = t.white.withValues(alpha: 0.92);
    } else {
      switch (style) {
        case NacarButtonStyle.primary:
          bgColor = t.rose;
          textColor = t.white;
          shadow = NacarTokens.primaryButtonShadow;
        case NacarButtonStyle.line:
          bgColor = t.transparent;
          textColor = t.rose;
          border = Border.all(color: t.rose, width: 1.5);
        case NacarButtonStyle.soft:
          bgColor = t.roseSoft;
          textColor = t.rose2;
        case NacarButtonStyle.dark:
          bgColor = t.ink;
          textColor = t.white;
        case NacarButtonStyle.danger:
          bgColor = t.danger;
          textColor = t.white;
        case NacarButtonStyle.dangerLine:
          bgColor = t.transparent;
          textColor = t.danger;
          border = Border.all(color: t.danger, width: 1.5);
      }
    }

    Widget content;
    if (isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    } else if (withTrailingChevron) {
      content = Padding(
        padding: const EdgeInsets.only(left: 24, right: 22),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: NacarTypography.jost(
                  size: small ? 15 : 16,
                  weight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            NacarIcon('i-chev', size: 20, color: textColor),
          ],
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              NacarIcon(leadingIcon!, size: 20, color: textColor),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NacarTypography.jost(
                  size: small ? 15 : 16,
                  weight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: Container(
          width: expand ? double.infinity : null,
          height: height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius),
            border: border,
            boxShadow: shadow,
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}

class NacarChip extends StatelessWidget {
  const NacarChip({
    super.key,
    required this.label,
    this.selected = false,
    this.small = false,
    this.leading,
    this.trailingIcon,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool small;
  final Widget? leading;
  final String? trailingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final height =
        small ? NacarTokens.chipSmallHeight : NacarTokens.chipHeight;
    final radius =
        small ? NacarTokens.chipSmallRadius : NacarTokens.chipRadius;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 18),
        decoration: BoxDecoration(
          color: selected ? t.rose : t.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: selected ? t.rose : t.line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: NacarTypography.jost(
                size: small ? 13 : 14,
                weight: FontWeight.w500,
                color: selected ? t.white : t.ink2,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 6),
              NacarIcon(
                trailingIcon!,
                size: 16,
                color: selected ? t.white : t.ink2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum NacarTagVariant {
  gold,
  rose,
  ok,
  bad,
  warn,
  muted,
}

class NacarTag extends StatelessWidget {
  const NacarTag({
    super.key,
    required this.label,
    this.variant = NacarTagVariant.gold,
  });

  final String label;
  final NacarTagVariant variant;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (variant) {
      NacarTagVariant.gold => (t.goldSoft, t.goldTagText),
      NacarTagVariant.rose => (t.roseSoft, t.rose2),
      NacarTagVariant.ok => (t.successSoft, t.success),
      NacarTagVariant.bad => (t.dangerSoft, t.danger),
      NacarTagVariant.warn => (t.warnSoft, t.warn),
      NacarTagVariant.muted => (t.chip, t.ink2),
    };

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: NacarTypography.jost(
          size: 11.5,
          weight: FontWeight.w500,
          color: fg,
          height: 1.0,
        ),
      ),
    );
  }
}

class NacarSkeleton extends StatefulWidget {
  const NacarSkeleton({
    super.key,
    this.height = 104,
    this.borderRadius = 22,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry margin;

  @override
  State<NacarSkeleton> createState() => _NacarSkeletonState();
}

class _NacarSkeletonState extends State<NacarSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Container(
      height: widget.height,
      margin: widget.margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        color: NacarTokens.skeletonGradientColors.first,
      ),
      clipBehavior: Clip.antiAlias,
      child: disableAnimations
          ? const SizedBox.expand()
          : AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final slide = _controller.value * 2.0 - 0.5;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(slide - 1.0, 0),
                      end: Alignment(slide + 1.0, 0),
                      colors: NacarTokens.skeletonGradientColors,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.iconName,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.actionStyle = NacarButtonStyle.primary,
    this.onAction,
    this.secondaryLinkLabel,
    this.onSecondaryLink,
  });

  final String iconName;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final NacarButtonStyle actionStyle;
  final VoidCallback? onAction;
  final String? secondaryLinkLabel;
  final VoidCallback? onSecondaryLink;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: t.pearl,
              border: Border.all(color: t.line),
            ),
            alignment: Alignment.center,
            child: NacarIcon(
              iconName,
              size: 34,
              color: t.rose,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: NacarTypography.cormorant(size: 24),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: NacarTypography.jost(
                size: 14.5,
                color: t.ink2,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: NacarButton(
                label: actionLabel!,
                style: actionStyle,
                onPressed: onAction,
              ),
            ),
          ],
          if (secondaryLinkLabel != null && onSecondaryLink != null) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onSecondaryLink,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  secondaryLinkLabel!,
                  style: NacarTypography.jost(
                    size: 14.5,
                    weight: FontWeight.w500,
                    color: t.rose,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NacarTabBar extends StatelessWidget {
  const NacarTabBar({
    super.key,
    required this.currentIndex,
    required this.upcomingAppointmentsCount,
    required this.onTap,
  });

  final int currentIndex;
  final int upcomingAppointmentsCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final items = [
      ('i-home', l10n.tabHome, 0),
      ('i-spark', l10n.tabServices, 0),
      ('i-cal', l10n.tabAppointments, upcomingAppointmentsCount),
      ('i-user', l10n.tabProfile, 0),
    ];

    return Container(
      height: NacarTokens.tabBarHeight,
      margin: const EdgeInsets.fromLTRB(
        NacarTokens.tabBarHorizontalMargin,
        0,
        NacarTokens.tabBarHorizontalMargin,
        NacarTokens.tabBarBottomMargin,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.tabBarRadius),
        boxShadow: NacarTokens.tabBarShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < items.length; i++)
            _TabBarButton(
              iconName: items[i].$1,
              label: items[i].$2,
              badgeCount: items[i].$3,
              isActive: currentIndex == i,
              onTap: () => onTap(i),
            ),
        ],
      ),
    );
  }
}

class _TabBarButton extends StatelessWidget {
  const _TabBarButton({
    required this.iconName,
    required this.label,
    required this.badgeCount,
    required this.isActive,
    required this.onTap,
  });

  final String iconName;
  final String label;
  final int badgeCount;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = isActive ? t.rose : t.ink3;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 78,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive ? t.roseSoft : t.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: NacarIcon(
                    iconName,
                    size: 22,
                    color: color,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: NacarTypography.jost(
                    size: 12,
                    weight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
            if (badgeCount > 0)
              Positioned(
                top: 8,
                right: 12,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: t.rose,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: t.card, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$badgeCount',
                    style: NacarTypography.jost(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: t.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.size = 14,
  });

  final num rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var k = 1; k <= 5; k++) ...[
          if (k > 1) const SizedBox(width: 2),
          NacarIcon(
            'i-star',
            size: size,
            color: rating >= k - 0.25 ? t.gold : t.starOffColor,
            filled: true,
          ),
        ],
      ],
    );
  }
}

class StarInput extends StatelessWidget {
  const StarInput({
    super.key,
    required this.selectedStars,
    required this.description,
    required this.onChanged,
  });

  final int selectedStars;
  final String description;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var k = 1; k <= 5; k++) ...[
              if (k > 1) const SizedBox(width: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(k),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: NacarIcon(
                    'i-star',
                    size: 42,
                    color: selectedStars >= k ? t.gold : t.starOffColor,
                    filled: true,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 20,
          child: Text(
            description,
            style: NacarTypography.jost(
              size: 13,
              weight: FontWeight.w500,
              color: t.ink2,
            ),
          ),
        ),
      ],
    );
  }
}

class SalonMap extends StatefulWidget {
  const SalonMap({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onDirectionsTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onDirectionsTap;

  static const LatLng salonLocation = LatLng(-12.1489, -77.0219);

  static String get googleMapsApiKey =>
      dotenv.maybeGet('EXPO_PUBLIC_GOOGLE_MAPS_API_KEY') ??
      dotenv.maybeGet('GOOGLE_MAPS_API_KEY') ??
      '';

  static const String _nacarMapStyleJson = '''
[
  {"elementType": "geometry", "stylers": [{"color": "#F3E9E4"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#7A6B70"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#F8F1ED"}]},
  {"featureType": "administrative", "elementType": "geometry.stroke", "stylers": [{"color": "#E6D6CF"}]},
  {"featureType": "poi", "stylers": [{"visibility": "off"}]},
  {"featureType": "poi.park", "stylers": [{"visibility": "on"}]},
  {"featureType": "poi.park", "elementType": "geometry", "stylers": [{"color": "#E3F1E9"}]},
  {"featureType": "poi.park", "elementType": "labels.text.fill", "stylers": [{"color": "#2E7D57"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#FFFFFF"}]},
  {"featureType": "road", "elementType": "geometry.stroke", "stylers": [{"color": "#EEE2DD"}]},
  {"featureType": "road.arterial", "elementType": "labels.text.fill", "stylers": [{"color": "#7A6B70"}]},
  {"featureType": "road.highway", "elementType": "geometry", "stylers": [{"color": "#F6EDE1"}]},
  {"featureType": "road.highway", "elementType": "geometry.stroke", "stylers": [{"color": "#E6D6CF"}]},
  {"featureType": "transit", "stylers": [{"visibility": "off"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#DCE6EA"}]},
  {"featureType": "water", "elementType": "labels.text.fill", "stylers": [{"color": "#7A6B70"}]}
]
''';

  static const String _fallbackMapSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 150">'
      '<rect width="400" height="150" fill="#F3E9E4"/>'
      '<path d="M0 118 C 80 108, 140 128, 220 112 S 340 96, 400 104 L400 150 L0 150Z" fill="#DCE6EA"/>'
      '<g stroke="#ffffff" stroke-width="9" fill="none" stroke-linecap="round">'
      '<path d="M-10 40 L410 62"/><path d="M120 -10 L150 160"/>'
      '<path d="M280 -10 L250 160"/><path d="M-10 92 L410 80"/></g>'
      '<g stroke="#ffffff" stroke-width="4" fill="none">'
      '<path d="M40 -10 L60 160"/><path d="M200 -10 L205 160"/>'
      '<path d="M340 -10 L330 160"/><path d="M-10 18 L410 30"/></g>'
      '<rect x="160" y="70" width="34" height="22" rx="4" fill="#E6D6CF"/>'
      '<rect x="290" y="34" width="30" height="20" rx="4" fill="#E6D6CF"/>'
      '<rect x="70" y="50" width="30" height="24" rx="4" fill="#E6D6CF"/>'
      '<circle cx="214" cy="66" r="18" fill="#9F4A5B" opacity="0.15"/>'
      '<path d="M214 72 s-11-9.5-11-18a11 11 0 0 1 22 0c0 8.5-11 18-11 18z" fill="#9F4A5B"/>'
      '<circle cx="214" cy="54" r="4" fill="#ffffff"/></svg>';

  @override
  State<SalonMap> createState() => _SalonMapState();
}

class _SalonMapState extends State<SalonMap> {
  BitmapDescriptor? _customMarkerIcon;

  bool get _isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    if (!_isFlutterTest) {
      _buildNacarMarkerIcon();
    }
  }

  Future<void> _buildNacarMarkerIcon() async {
    const t = NacarTokens.light;
    const width = 144.0;
    const height = 168.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    const cx = width / 2;
    const pinTopCenterY = 64.0;
    const pinRadius = 38.0;
    const pinTipY = 136.0;

    // 1. Soft rose outer halo
    canvas.drawCircle(
      const Offset(cx, pinTopCenterY + 6),
      56.0,
      Paint()..color = t.rose.withValues(alpha: 0.16),
    );

    // 2. Ground shadow ellipse under pin tip
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(cx, pinTipY + 4),
        width: 28,
        height: 9,
      ),
      Paint()..color = t.ink.withValues(alpha: 0.22),
    );

    // 3. Sculptural teardrop pin shape in Nacar rose (#9F4A5B)
    final pinPath = Path()
      ..moveTo(cx, pinTipY)
      ..cubicTo(
        cx - 18,
        pinTipY - 24,
        cx - pinRadius,
        pinTopCenterY + 20,
        cx - pinRadius,
        pinTopCenterY,
      )
      ..arcToPoint(
        const Offset(cx + pinRadius, pinTopCenterY),
        radius: const Radius.circular(pinRadius),
      )
      ..cubicTo(
        cx + pinRadius,
        pinTopCenterY + 20,
        cx + 18,
        pinTipY - 24,
        cx,
        pinTipY,
      )
      ..close();

    canvas.drawPath(
      pinPath,
      Paint()
        ..color = t.rose
        ..style = PaintingStyle.fill,
    );

    // Fine gold contour around the pin
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = t.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // 4. Inner pearl-white seal circle
    canvas.drawCircle(
      const Offset(cx, pinTopCenterY),
      23.0,
      Paint()..color = t.card,
    );
    canvas.drawCircle(
      const Offset(cx, pinTopCenterY),
      20.0,
      Paint()
        ..color = t.gold.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 5. Maison Nacar 'N' monogram in Cormorant Garamond
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'N',
        style: NacarTypography.cormorant(
          size: 27,
          weight: FontWeight.w600,
          color: t.rose,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        cx - textPainter.width / 2,
        pinTopCenterY - textPainter.height / 2,
      ),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null && mounted) {
      final bytes = Uint8List.view(byteData.buffer);
      setState(() {
        _customMarkerIcon = BitmapDescriptor.bytes(
          bytes,
          imagePixelRatio: 3.0,
        );
      });
    }
  }

  Future<void> _handleDirections() async {
    widget.onDirectionsTap();
    if (_isFlutterTest) return;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${SalonMap.salonLocation.latitude},${SalonMap.salonLocation.longitude}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final marker = Marker(
      markerId: const MarkerId('maison_nacar_barranco'),
      position: SalonMap.salonLocation,
      icon: _customMarkerIcon ?? BitmapDescriptor.defaultMarker,
      anchor: const Offset(0.5, 0.82),
      infoWindow: InfoWindow(
        title: widget.title,
        snippet: widget.subtitle,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.line),
            boxShadow: NacarTokens.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: _isFlutterTest
              ? SvgPicture.string(
                  SalonMap._fallbackMapSvg,
                  fit: BoxFit.cover,
                )
              : Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: const CameraPosition(
                        target: SalonMap.salonLocation,
                        zoom: 15.8,
                      ),
                      style: SalonMap._nacarMapStyleJson,
                      markers: {marker},
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      compassEnabled: false,
                      liteModeEnabled: false,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.card.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: t.line),
                          boxShadow: NacarTokens.cardShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: t.rose,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.appName,
                              style: NacarTypography.jost(
                                size: 11.5,
                                weight: FontWeight.w600,
                                color: t.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: NacarTypography.jost(
                        size: 15,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: NacarTypography.jost(
                        size: 13,
                        color: t.ink2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              NacarButton(
                label: l10n.directionsAction,
                style: NacarButtonStyle.soft,
                small: true,
                expand: false,
                leadingIcon: 'i-nav',
                onPressed: _handleDirections,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ActionTriplet extends StatelessWidget {
  const ActionTriplet({
    super.key,
    required this.firstIcon,
    required this.firstLabel,
    required this.onFirstTap,
    required this.secondIcon,
    required this.secondLabel,
    required this.onSecondTap,
    required this.thirdIcon,
    required this.thirdLabel,
    required this.onThirdTap,
  });

  final String firstIcon;
  final String firstLabel;
  final VoidCallback onFirstTap;
  final String secondIcon;
  final String secondLabel;
  final VoidCallback onSecondTap;
  final String thirdIcon;
  final String thirdLabel;
  final VoidCallback onThirdTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: firstIcon,
            label: firstLabel,
            onTap: onFirstTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionTile(
            icon: secondIcon,
            label: secondLabel,
            onTap: onSecondTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionTile(
            icon: thirdIcon,
            label: thirdLabel,
            onTap: onThirdTap,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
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
        height: 72,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: NacarTokens.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NacarIcon(icon, size: 22, color: t.rose),
            const SizedBox(height: 6),
            Text(
              label,
              style: NacarTypography.jost(
                size: 12.5,
                weight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
