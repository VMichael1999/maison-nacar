import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/availability/data/availability_repository.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../../features/payment/presentation/guarantee_cards_cubit.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import '../utils/nacar_dates.dart';
import '../utils/validators.dart';
import 'nacar_common_widgets.dart';
import 'nacar_icon.dart';
import 'slide_to_confirm.dart';

Future<T?> showNacarSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final t = context.tokens;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.bg,
    barrierColor: t.sheetScrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(NacarTokens.bottomSheetRadius),
      ),
    ),
    builder: (sheetCtx) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetCtx);
      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.88,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 34),
            child: builder(sheetCtx),
          ),
        ),
      );
    },
  );
}

class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Container(
        width: 42,
        height: 5,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: t.sheetGrabber,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class PolicySheet extends StatelessWidget {
  const PolicySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final rules = [
      ('i-check', l10n.policyRule1Bold, l10n.policyRule1Text),
      ('i-clock', l10n.policyRule2Bold, l10n.policyRule2Text),
      ('i-timer', l10n.policyRule3Bold, l10n.policyRule3Text),
      ('i-card', l10n.policyRule4Bold, l10n.policyRule4Text),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.policySheetTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.policySheetSubtitle,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < rules.length; i++) ...[
          if (i > 0) Divider(height: 1, color: t.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: NacarIcon(rules[i].$1, size: 20, color: t.rose),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: NacarTypography.jost(
                        size: 14.5,
                        color: t.ink,
                        height: 1.45,
                      ),
                      children: [
                        TextSpan(
                          text: rules[i].$2,
                          style: NacarTypography.jost(
                            size: 14.5,
                            weight: FontWeight.w500,
                            color: t.ink,
                            height: 1.45,
                          ),
                        ),
                        TextSpan(text: rules[i].$3),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        NacarButton(
          label: l10n.understood,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class MonthCalendarSheet extends StatefulWidget {
  const MonthCalendarSheet({
    super.key,
    required this.initialDateIso,
    required this.today,
    required this.service,
    required this.stylistChoice,
    required this.durationMin,
    required this.availability,
    this.ignoreAppointmentCode,
    required this.onSelectDate,
  });

  final String initialDateIso;
  final DateTime today;
  final Service service;
  final StylistChoice stylistChoice;
  final int durationMin;
  final AvailabilityRepository availability;
  final String? ignoreAppointmentCode;
  final ValueChanged<String> onSelectDate;

  @override
  State<MonthCalendarSheet> createState() => _MonthCalendarSheetState();
}

class _MonthCalendarSheetState extends State<MonthCalendarSheet> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final d = NacarDates.fromIso(widget.initialDateIso);
    _currentMonth = DateTime(d.year, d.month, 1);
  }

  bool get _canPrev =>
      !(_currentMonth.year == widget.today.year &&
          _currentMonth.month == widget.today.month);

  bool get _canNext {
    final nextMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    final limit = NacarDates.addDays(widget.today, 60);
    return !nextMonth.isAfter(limit);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final year = _currentMonth.year;
    final month = _currentMonth.month;
    final firstDay = DateTime(year, month, 1);
    // Monday as first day of week (0..6)
    final leadingEmpty = firstDay.weekday - 1;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final todayIso = NacarDates.toIso(widget.today);
    final maxIso = NacarDates.toIso(NacarDates.addDays(widget.today, 60));

    final weekdays = [
      l10n.dayMonShort,
      l10n.dayTueShort,
      l10n.dayWedShort,
      l10n.dayThuShort,
      l10n.dayFriShort,
      l10n.daySatShort,
      l10n.daySunShort,
    ];

    final cells = <Widget>[];
    for (var i = 0; i < leadingEmpty; i++) {
      cells.add(const SizedBox(height: 44));
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final iso = NacarDates.toIso(DateTime(year, month, d));
      final outOfBounds =
          iso.compareTo(todayIso) < 0 || iso.compareTo(maxIso) > 0;
      final slots = outOfBounds
          ? null
          : widget.availability.slotsFor(
              isoDate: iso,
              service: widget.service,
              stylistChoice: widget.stylistChoice,
              durationMin: widget.durationMin,
              ignoreAppointmentCode: widget.ignoreAppointmentCode,
            );
      final count = slots?.length ?? 0;
      final disabled = outOfBounds || slots == null || count == 0;
      final isSelected = iso == widget.initialDateIso;
      final isToday = iso == todayIso;

      cells.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: disabled
              ? null
              : () {
                  widget.onSelectDate(iso);
                  Navigator.of(context).pop(iso);
                },
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: isSelected ? t.rose : t.transparent,
              borderRadius: BorderRadius.circular(13),
              border: isToday && !isSelected
                  ? Border.all(color: t.line, width: 1.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$d',
                  style: NacarTypography.jost(
                    size: 15,
                    weight: FontWeight.w500,
                    color: disabled
                        ? t.ink3
                        : isSelected
                            ? t.white
                            : t.ink,
                    decoration:
                        disabled ? TextDecoration.lineThrough : null,
                    decorationColor: t.ink3.withValues(alpha: 0.6),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    bottom: 5,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? t.white
                            : count <= 4
                                ? t.warn
                                : t.rose,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.calendarSheetTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.calendarSheetSubtitle,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            NacarIconButton(
              iconName: 'i-back',
              onPressed: _canPrev
                  ? () => setState(() {
                        _currentMonth = DateTime(
                          _currentMonth.year,
                          _currentMonth.month - 1,
                          1,
                        );
                      })
                  : null,
            ),
            Text(
              NacarDates.capitalize(NacarDates.formatMonthYear(_currentMonth)),
              style: NacarTypography.cormorant(size: 21),
            ),
            NacarIconButton(
              iconName: 'i-chev',
              onPressed: _canNext
                  ? () => setState(() {
                        _currentMonth = DateTime(
                          _currentMonth.year,
                          _currentMonth.month + 1,
                          1,
                        );
                      })
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
            boxShadow: NacarTokens.cardShadow,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (final wd in weekdays)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Text(
                          wd,
                          textAlign: TextAlign.center,
                          style: NacarTypography.jost(
                            size: 12,
                            color: t.ink3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.0,
                children: cells,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _CalLegendItem(color: t.rose, label: l10n.legendFreeSlots),
            _CalLegendItem(color: t.warn, label: l10n.legendFewSlots),
            _CalLegendItem(color: t.line, label: l10n.legendClosedOrFull),
          ],
        ),
      ],
    );
  }
}

class _CalLegendItem extends StatelessWidget {
  const _CalLegendItem({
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
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: NacarTypography.jost(size: 12.5, color: t.ink2),
        ),
      ],
    );
  }
}

class WaitlistSheet extends StatefulWidget {
  const WaitlistSheet({
    super.key,
    required this.dateIso,
    this.stylistFirstName,
    required this.onJoined,
  });

  final String dateIso;
  final String? stylistFirstName;
  final VoidCallback onJoined;

  @override
  State<WaitlistSheet> createState() => _WaitlistSheetState();
}

class _WaitlistSheetState extends State<WaitlistSheet> {
  String _selectedPref = 'any';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final dateLong = NacarDates.formatLong(widget.dateIso);
    final prefs = [
      ('any', l10n.waitlistAnyTime),
      ('am', l10n.morningTitle),
      ('pm', l10n.afternoonTitle),
      ('ev', l10n.eveningTitle),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.waitlistTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          widget.stylistFirstName != null
              ? l10n.waitlistSubtitleStylist(dateLong, widget.stylistFirstName!)
              : l10n.waitlistSubtitleAny(dateLong),
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.waitlistQuestion,
          style: NacarTypography.jost(
            size: 13,
            weight: FontWeight.w500,
            color: t.ink2,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in prefs)
              NacarChip(
                small: true,
                label: p.$2,
                selected: _selectedPref == p.$1,
                onTap: () => setState(() => _selectedPref = p.$1),
              ),
          ],
        ),
        const SizedBox(height: 18),
        NacarButton(
          label: l10n.joinWaitlistAction,
          onPressed: () {
            Navigator.of(context).pop();
            widget.onJoined();
          },
        ),
        const SizedBox(height: 8),
        Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                l10n.notNow,
                style: NacarTypography.jost(
                  size: 14.5,
                  weight: FontWeight.w500,
                  color: t.ink2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum GuestSheetMode {
  choice,
  form,
}

class GuestSheet extends StatefulWidget {
  const GuestSheet({
    super.key,
    required this.initialMode,
    this.initialGuest,
    required this.onLoginSelected,
    required this.onGuestSaved,
    required this.onValidationError,
  });

  final GuestSheetMode initialMode;
  final Guest? initialGuest;
  final VoidCallback onLoginSelected;
  final ValueChanged<Guest> onGuestSaved;
  final ValueChanged<String> onValidationError;

  @override
  State<GuestSheet> createState() => _GuestSheetState();
}

class _GuestSheetState extends State<GuestSheet> {
  late GuestSheetMode _mode;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  bool _nameErr = false;
  bool _phoneErr = false;
  bool _emailErr = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _nameController =
        TextEditingController(text: widget.initialGuest?.name ?? '');
    _phoneController =
        TextEditingController(text: widget.initialGuest?.phone ?? '');
    _emailController =
        TextEditingController(text: widget.initialGuest?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveGuest() {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final phone = _phoneController.text;
    final email = _emailController.text.trim();

    final badName = !Validators.isValidFullName(name);
    final badPhone = !Validators.isValidPeruPhone(phone);
    final badEmail = !Validators.isValidEmail(email);

    setState(() {
      _nameErr = badName;
      _phoneErr = badPhone;
      _emailErr = badEmail;
    });

    if (badName || badPhone || badEmail) {
      widget.onValidationError(
        badPhone && !badName
            ? l10n.toastPhoneValidation
            : l10n.toastCompleteMarkedFields,
      );
      return;
    }

    final guest = Guest(
      name: name,
      phone: Validators.formatPeruPhone(phone),
      email: email,
    );
    Navigator.of(context).pop(guest);
    widget.onGuestSaved(guest);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    if (_mode == GuestSheetMode.choice) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetGrabber(),
          Text(
            l10n.howToContinueTitle,
            style: NacarTypography.cormorant(size: 26),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.howToContinueSubtitle,
            style: NacarTypography.jost(size: 14.5, color: t.ink2),
          ),
          const SizedBox(height: 18),
          NacarButton(
            label: l10n.loginAction,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onLoginSelected();
            },
          ),
          const SizedBox(height: 12),
          NacarButton(
            label: l10n.continueAsGuest,
            style: NacarButtonStyle.line,
            onPressed: () => setState(() => _mode = GuestSheetMode.form),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NacarIcon('i-info', size: 17, color: t.ink3),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.accountBenefitNote,
                  style: NacarTypography.jost(size: 13, color: t.ink2),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.yourDataTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.yourDataSubtitle,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 16),
        NacarTextField(
          controller: _nameController,
          hintText: l10n.fullNamePlaceholder,
          leadingIcon: 'i-user',
          hasError: _nameErr,
        ),
        NacarTextField(
          controller: _phoneController,
          hintText: l10n.phonePlaceholder,
          prefixText: l10n.phonePrefix,
          keyboardType: TextInputType.phone,
          hasError: _phoneErr,
        ),
        NacarTextField(
          controller: _emailController,
          hintText: l10n.emailPlaceholder,
          leadingIcon: 'i-mail',
          keyboardType: TextInputType.emailAddress,
          hasError: _emailErr,
        ),
        const SizedBox(height: 6),
        NacarButton(
          label: l10n.saveAndContinue,
          onPressed: _saveGuest,
        ),
      ],
    );
  }
}

class AddCardSheet extends StatefulWidget {
  const AddCardSheet({
    super.key,
    required this.initialHolderName,
    required this.onSubmit,
  });

  final String initialHolderName;
  final bool Function(String number, String expiry, String cvv, String holder)
      onSubmit;

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final TextEditingController _numController = TextEditingController();
  final TextEditingController _expController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  late final TextEditingController _nameController;

  bool _numErr = false;
  bool _expErr = false;
  bool _cvvErr = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialHolderName);
  }

  @override
  void dispose() {
    _numController.dispose();
    _expController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final number = _numController.text;
    final exp = _expController.text;
    final cvv = _cvvController.text;

    final okNum = Validators.isValidLuhn(number);
    final okExp = Validators.isValidExpiry(exp);
    final okCvv = Validators.isValidCvv(cvv);

    setState(() {
      _numErr = !okNum;
      _expErr = !okExp;
      _cvvErr = !okCvv;
    });

    if (!okNum || !okExp || !okCvv) return;

    final added = widget.onSubmit(
      number,
      exp,
      cvv,
      _nameController.text.trim(),
    );
    if (added && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.addCardTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.addCardSubtitle,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 16),
        NacarTextField(
          controller: _numController,
          hintText: l10n.cardNumberPlaceholder,
          leadingIcon: 'i-card',
          keyboardType: TextInputType.number,
          hasError: _numErr,
          onChanged: (val) {
            final formatted = Validators.formatCardNumberInput(val);
            if (formatted != val) {
              _numController.value = TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }
          },
        ),
        if (_numErr)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              l10n.cardNumberError,
              style: NacarTypography.jost(size: 12.5, color: t.danger),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: NacarTextField(
                controller: _expController,
                hintText: l10n.cardExpiryPlaceholder,
                keyboardType: TextInputType.number,
                hasError: _expErr,
                onChanged: (val) {
                  final formatted = Validators.formatExpiryInput(val);
                  if (formatted != val) {
                    _expController.value = TextEditingValue(
                      text: formatted,
                      selection:
                          TextSelection.collapsed(offset: formatted.length),
                    );
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NacarTextField(
                controller: _cvvController,
                hintText: l10n.cardCvvPlaceholder,
                keyboardType: TextInputType.number,
                hasError: _cvvErr,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
              ),
            ),
          ],
        ),
        if (_expErr || _cvvErr)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              _expErr ? l10n.cardExpiryError : l10n.cardCvvError,
              style: NacarTypography.jost(size: 12.5, color: t.danger),
            ),
          ),
        NacarTextField(
          controller: _nameController,
          hintText: l10n.cardHolderPlaceholder,
          leadingIcon: 'i-user',
        ),
        const SizedBox(height: 6),
        NacarButton(
          label: l10n.saveCardAction,
          onPressed: _handleSave,
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NacarIcon('i-lock', size: 15, color: t.ink3),
            const SizedBox(width: 7),
            Text(
              l10n.cardEncryptedNote,
              style: NacarTypography.jost(size: 12.5, color: t.ink3),
            ),
          ],
        ),
      ],
    );
  }
}

class PickCardSheet extends StatelessWidget {
  const PickCardSheet({
    super.key,
    required this.cards,
    required this.onSelectCardIndex,
    required this.onAddAnotherCard,
  });

  final List<GuaranteeCard> cards;
  final ValueChanged<int> onSelectCardIndex;
  final VoidCallback onAddAnotherCard;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.guaranteeCardTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.pickCardSubtitle,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < cards.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.of(context).pop();
              onSelectCardIndex(i);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
                border: Border.all(
                  color: cards[i].isDefault ? t.rose : t.transparent,
                  width: 1.5,
                ),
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
                          '${cards[i].brand} •••• ${cards[i].last4}',
                          style: NacarTypography.jost(
                            size: 15,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.expiresLabel(cards[i].expiry),
                          style: NacarTypography.jost(
                            size: 13,
                            color: t.ink2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cards[i].isDefault)
                    NacarTag(
                      label: l10n.selectedBadge,
                      variant: NacarTagVariant.rose,
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 6),
        NacarButton(
          label: l10n.addAnotherCard,
          style: NacarButtonStyle.soft,
          leadingIcon: 'i-plus',
          onPressed: () {
            Navigator.of(context).pop();
            onAddAnotherCard();
          },
        ),
        const SizedBox(height: 12),
        NacarButton(
          label: l10n.done,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class SlotTakenSheet extends StatelessWidget {
  const SlotTakenSheet({
    super.key,
    required this.takenTime,
    required this.dateIso,
    required this.alternatives,
    required this.onSelectAlternative,
    required this.onChooseAnotherDay,
  });

  final String takenTime;
  final String dateIso;
  final List<String> alternatives;
  final ValueChanged<String> onSelectAlternative;
  final VoidCallback onChooseAnotherDay;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final shortDate = NacarDates.formatShort(dateIso);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetGrabber(),
        Container(
          width: 64,
          height: 64,
          margin: const EdgeInsets.only(top: 4, bottom: 12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.warnSoft,
          ),
          alignment: Alignment.center,
          child: NacarIcon('i-clock', size: 30, color: t.warn),
        ),
        Text(
          l10n.slotTakenTitle,
          textAlign: TextAlign.center,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          alternatives.isNotEmpty
              ? l10n.slotTakenWithAlts(takenTime, shortDate)
              : l10n.slotTakenNoAlts(takenTime, shortDate),
          textAlign: TextAlign.center,
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        if (alternatives.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < alternatives.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectAlternative(alternatives[i]);
                    },
                    child: Container(
                      height: NacarTokens.slotHeight,
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius:
                            BorderRadius.circular(NacarTokens.slotRadius),
                        border: Border.all(color: t.line),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        alternatives[i],
                        style: NacarTypography.jost(
                          size: 16,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 18),
        NacarButton(
          label: alternatives.isNotEmpty
              ? l10n.chooseAnotherDayOrTime
              : l10n.chooseAnotherDay,
          style: NacarButtonStyle.line,
          onPressed: () {
            Navigator.of(context).pop();
            onChooseAnotherDay();
          },
        ),
      ],
    );
  }
}

class RescheduleConfirmSheet extends StatelessWidget {
  const RescheduleConfirmSheet({
    super.key,
    required this.serviceName,
    required this.stylistFirstName,
    required this.oldDateIso,
    required this.oldTime,
    required this.newDateIso,
    required this.newTime,
    required this.isWithin24Hours,
    required this.onConfirmReschedule,
    required this.onTapNudge,
  });

  final String serviceName;
  final String stylistFirstName;
  final String oldDateIso;
  final String oldTime;
  final String newDateIso;
  final String newTime;
  final bool isWithin24Hours;
  final VoidCallback onConfirmReschedule;
  final VoidCallback onTapNudge;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          l10n.rescheduleSheetTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          '$serviceName ${l10n.withStylist(stylistFirstName)}',
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(NacarTokens.cardRadius),
            boxShadow: NacarTokens.cardShadow,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    NacarIcon('i-cancel', size: 20, color: t.ink2),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.beforeLabel,
                        style: NacarTypography.jost(size: 14.5, color: t.ink2),
                      ),
                    ),
                    Text(
                      '${NacarDates.capitalize(NacarDates.formatShort(oldDateIso))} · $oldTime',
                      style: NacarTypography.jost(
                        size: 14.5,
                        weight: FontWeight.w500,
                        color: t.ink3,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: t.ink3,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: t.line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    NacarIcon('i-checkc', size: 20, color: t.ink2),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.nowLabel,
                        style: NacarTypography.jost(size: 14.5, color: t.ink2),
                      ),
                    ),
                    Text(
                      '${NacarDates.capitalize(NacarDates.formatShort(newDateIso))} · $newTime',
                      style: NacarTypography.jost(
                        size: 14.5,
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
        const SizedBox(height: 12),
        PolicyStatusBanner(
          isWarning: isWithin24Hours,
          text: isWithin24Hours
              ? l10n.rescheduleLateWarning
              : l10n.rescheduleFreeOk,
        ),
        const SizedBox(height: 18),
        SlideToConfirm(
          label: l10n.slideToConfirmReschedule,
          loadingLabel: l10n.savingChange,
          doneLabel: l10n.appointmentRescheduledFlash,
          loadingDuration: const Duration(milliseconds: 1100),
          onTapNudge: onTapNudge,
          onConfirm: () {
            Navigator.of(context).pop();
            onConfirmReschedule();
          },
        ),
        const SizedBox(height: 8),
        Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                l10n.chooseAnotherTime,
                style: NacarTypography.jost(
                  size: 14.5,
                  weight: FontWeight.w500,
                  color: t.ink2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CancelAppointmentSheet extends StatefulWidget {
  const CancelAppointmentSheet({
    super.key,
    required this.serviceName,
    required this.stylistFirstName,
    required this.dateIso,
    required this.time,
    required this.isWithin24Hours,
    required this.onConfirmCancel,
    required this.onRescheduleInstead,
    required this.onTapNudge,
  });

  final String serviceName;
  final String stylistFirstName;
  final String dateIso;
  final String time;
  final bool isWithin24Hours;
  final VoidCallback onConfirmCancel;
  final VoidCallback onRescheduleInstead;
  final VoidCallback onTapNudge;

  @override
  State<CancelAppointmentSheet> createState() => _CancelAppointmentSheetState();
}

class _CancelAppointmentSheetState extends State<CancelAppointmentSheet> {
  String _selectedReason = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final reasons = [
      l10n.cancelReason1,
      l10n.cancelReason2,
      l10n.cancelReason3,
      l10n.cancelReason4,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            const SheetGrabber(),
            Positioned(
              right: 0,
              top: 0,
              child: NacarIconButton(
                iconName: 'i-x',
                size: 38,
                semanticLabel: l10n.close,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
        Text(
          l10n.cancelSheetTitle,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.serviceName} ${l10n.withStylist(widget.stylistFirstName)}, ${NacarDates.formatShort(widget.dateIso)} a las ${widget.time}.',
          style: NacarTypography.jost(size: 14.5, color: t.ink2),
        ),
        const SizedBox(height: 14),
        PolicyStatusBanner(
          isWarning: widget.isWithin24Hours,
          text: widget.isWithin24Hours
              ? l10n.cancelLateWarning
              : l10n.cancelFreeOk,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.cancelReasonQuestion,
          style: NacarTypography.jost(
            size: 13,
            weight: FontWeight.w500,
            color: t.ink2,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in reasons)
              NacarChip(
                small: true,
                label: r,
                selected: _selectedReason == r,
                onTap: () => setState(() {
                  _selectedReason = _selectedReason == r ? '' : r;
                }),
              ),
          ],
        ),
        const SizedBox(height: 18),
        SlideToConfirm(
          label: l10n.slideToConfirmCancel,
          loadingLabel: l10n.cancellingAppointment,
          doneLabel: l10n.appointmentCancelledFlash,
          variant: SlideToConfirmVariant.danger,
          loadingDuration: const Duration(milliseconds: 1100),
          onTapNudge: widget.onTapNudge,
          onConfirm: () {
            Navigator.of(context).pop();
            widget.onConfirmCancel();
          },
        ),
        const SizedBox(height: 12),
        NacarButton(
          label: widget.isWithin24Hours
              ? l10n.betterRescheduleAction
              : l10n.keepMyAppointmentAction,
          style: NacarButtonStyle.line,
          onPressed: () {
            Navigator.of(context).pop();
            if (widget.isWithin24Hours) {
              widget.onRescheduleInstead();
            }
          },
        ),
      ],
    );
  }
}

class PolicyStatusBanner extends StatelessWidget {
  const PolicyStatusBanner({
    super.key,
    required this.isWarning,
    required this.text,
  });

  final bool isWarning;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bg = isWarning ? t.warnSoft : t.successSoft;
    final fg = isWarning ? t.warnBoxText : t.successBoxText;
    final icon = isWarning ? 'i-info' : 'i-shield';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: NacarIcon(icon, size: 19, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: NacarTypography.jost(
                size: 13.5,
                color: fg,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoSheet extends StatelessWidget {
  const InfoSheet({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetGrabber(),
        Text(
          title,
          style: NacarTypography.cormorant(size: 26),
        ),
        const SizedBox(height: 14),
        child,
        const SizedBox(height: 18),
        NacarButton(
          label: l10n.done,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class NacarTextField extends StatelessWidget {
  const NacarTextField({
    super.key,
    this.controller,
    required this.hintText,
    this.leadingIcon,
    this.prefixText,
    this.trailing,
    this.obscureText = false,
    this.hasError = false,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String hintText;
  final String? leadingIcon;
  final String? prefixText;
  final Widget? trailing;
  final bool obscureText;
  final bool hasError;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: NacarTokens.fieldHeight,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(NacarTokens.fieldRadius),
        border: Border.all(
          color: hasError ? t.danger : t.transparent,
          width: 1.5,
        ),
        boxShadow: NacarTokens.cardShadow,
      ),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            NacarIcon(leadingIcon!, size: 22, color: t.ink3),
            const SizedBox(width: 12),
          ],
          if (prefixText != null) ...[
            Container(
              padding: const EdgeInsets.only(right: 10),
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: t.line)),
              ),
              child: Text(
                prefixText!,
                style: NacarTypography.jost(size: 15, color: t.ink2),
              ),
            ),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              style: NacarTypography.jost(size: 15.5, color: t.ink),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: NacarTypography.jost(size: 15.5, color: t.ink3),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
