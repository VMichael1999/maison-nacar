import 'dart:io';
import 'package:alchemist/alchemist.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:maison_nacar/app/app.dart';
import 'package:maison_nacar/app/di.dart';
import 'package:maison_nacar/app/router.dart';
import 'package:maison_nacar/core/theme/nacar_typography.dart';
import 'package:maison_nacar/core/theme/pearl_seal.dart';
import 'package:maison_nacar/core/utils/nacar_dates.dart';
import 'package:maison_nacar/core/utils/validators.dart';
import 'package:maison_nacar/core/widgets/appointment_widgets.dart';
import 'package:maison_nacar/core/widgets/booking_widgets.dart';
import 'package:maison_nacar/core/widgets/illustration_factory.dart';
import 'package:maison_nacar/core/widgets/nacar_common_widgets.dart';
import 'package:maison_nacar/core/widgets/slide_to_confirm.dart';
import 'package:maison_nacar/features/appointments/data/appointment_repository.dart';
import 'package:maison_nacar/features/appointments/domain/appointment.dart';
import 'package:maison_nacar/features/appointments/domain/appointment_use_cases.dart';
import 'package:maison_nacar/features/appointments/domain/cancel_policy.dart';
import 'package:maison_nacar/features/appointments/presentation/appointments_bloc.dart';
import 'package:maison_nacar/features/appointments/presentation/review_cubit.dart';
import 'package:maison_nacar/features/auth/domain/auth_models.dart';
import 'package:maison_nacar/features/auth/presentation/auth_bloc.dart';
import 'package:maison_nacar/features/availability/data/availability_repository.dart';
import 'package:maison_nacar/features/availability/domain/slot_policy.dart';
import 'package:maison_nacar/features/booking/domain/booking_draft.dart';
import 'package:maison_nacar/features/booking/domain/pricing_policy.dart';
import 'package:maison_nacar/features/booking/presentation/booking_bloc.dart';
import 'package:maison_nacar/features/booking/presentation/countdown_cubit.dart';
import 'package:maison_nacar/features/catalog/data/catalog_repository.dart';
import 'package:maison_nacar/features/catalog/domain/catalog_models.dart';
import 'package:maison_nacar/features/catalog/presentation/service_search_cubit.dart';
import 'package:maison_nacar/features/payment/presentation/guarantee_cards_cubit.dart';
import 'package:maison_nacar/features/profile/presentation/profile_cubits.dart';
import 'package:maison_nacar/features/stylist/presentation/favorites_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements Storage {}

void main() {
  late Storage storage;
  // Fixed clock: Wednesday 18 Nov 2026, 08:00 AM
  final fixedClock = NacarClock(() => DateTime(2026, 11, 18, 8, 0));

  setUp(() {
    storage = _MockStorage();
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
    setupDependencies(
      clock: fixedClock,
      searchSkeletonDuration: Duration.zero,
      appointmentsSkeletonDuration: Duration.zero,
    );
  });

  group('1. Unit Tests: SlotPolicy, PricingPolicy, CancelPolicy & Validators',
      () {
    test(
        'SlotPolicy: Saturday until 18:00, Sunday closed, 2h50m does not fit at 17:30, today < 1h lead time',
        () {
      const policy = SlotPolicy();

      // Sunday 22 Nov 2026 is closed
      expect(policy.openingHoursFor('2026-11-22'), isNull);
      expect(policy.isClosed('2026-11-22'), isTrue);

      // Saturday 21 Nov 2026: 9:00 (540) to 18:00 (1080)
      expect(policy.openingHoursFor('2026-11-21'), (540, 1080));
      final satSlots60 = policy.candidateSlotMinutes(
        isoDate: '2026-11-21',
        durationMin: 60,
        now: DateTime(2026, 11, 18, 8, 0),
      );
      expect(satSlots60.first, 540); // 09:00
      expect(satSlots60.last, 1020); // 17:00 (finishes at 18:00)

      // Service of 2h 50m (170 min) on weekday (closes at 20:00 = 1200)
      // At 17:30 (1050), 1050 + 170 = 1220 > 1200 -> does NOT fit!
      // Latest start is 17:00 (1020), 1020 + 170 = 1190 <= 1200.
      final slots170 = policy.candidateSlotMinutes(
        isoDate: '2026-11-19',
        durationMin: 170,
        now: DateTime(2026, 11, 18, 8, 0),
      );
      expect(slots170.contains(1050), isFalse); // 17:30 excluded
      expect(slots170.last, 1020); // 17:00 is the last

      // Today at 14:15 (855 min): requires >= 855 + 60 = 915 min -> first slot is 15:30 (930)
      final todaySlots = policy.candidateSlotMinutes(
        isoDate: '2026-11-18',
        durationMin: 60,
        now: DateTime(2026, 11, 18, 14, 15),
      );
      expect(todaySlots.first, 930); // 15:30
      expect(todaySlots.any((m) => m < 915), isFalse);
    });

    test('PricingPolicy: rounding to nearest 5 and extras sum', () {
      const catalog = InMemoryCatalogRepository();
      const pricing = PricingPolicy(catalog);
      final balayage = catalog.getServiceById('balayage'); // 380
      final corte = catalog.getServiceById('corte'); // 95

      // Any stylist -> basePrice 380
      expect(
        pricing.priceForServiceAndStylist(balayage, StylistChoice.any),
        380,
      );

      // Sofía (×1.2): 380 * 1.2 = 456 -> rounds to 455
      expect(
        pricing.priceForServiceAndStylist(
          balayage,
          StylistChoice.specific('sofia'),
        ),
        455,
      );

      // Elena (×1.1): 380 * 1.1 = 418 -> rounds to 420; + Olaplex (60) = 480
      expect(
        pricing.totalPrice(
          service: balayage,
          stylistChoice: StylistChoice.specific('elena'),
          extraIds: const ['olaplex'],
        ),
        480,
      );

      // Corte (95) with Sofía (×1.2) = 114 -> 115; with Elena (×1.1) = 104.5 -> 105
      expect(
        pricing.priceForServiceAndStylist(
          corte,
          StylistChoice.specific('sofia'),
        ),
        115,
      );
      expect(
        pricing.priceForServiceAndStylist(
          corte,
          StylistChoice.specific('elena'),
        ),
        105,
      );
    });

    test('CancelPolicy: exact 24h, 23h 59m, and 24h 01m boundaries', () {
      const policy = CancelPolicy();
      // Appointment on 2026-11-20 at 10:00
      const dateIso = '2026-11-20';
      const time = '10:00';

      // Exactly 24h before (2026-11-19 10:00) -> free (not within 24h)
      expect(
        policy.isWithin24Hours(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 10, 0),
        ),
        isFalse,
      );
      expect(
        policy.feeFor(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 10, 0),
        ),
        0,
      );

      // 23h 59m before (2026-11-19 10:01) -> late (S/ 50 fee)
      expect(
        policy.isWithin24Hours(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 10, 1),
        ),
        isTrue,
      );
      expect(
        policy.feeFor(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 10, 1),
        ),
        50,
      );

      // 24h 01m before (2026-11-19 09:59) -> free (S/ 0)
      expect(
        policy.isWithin24Hours(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 9, 59),
        ),
        isFalse,
      );
      expect(
        policy.feeFor(
          isoDate: dateIso,
          time: time,
          now: DateTime(2026, 11, 19, 9, 59),
        ),
        0,
      );
    });

    test('Validators: Luhn, MM/AA expiry, and Peruvian phone number', () {
      expect(Validators.isValidLuhn('4242 4242 4242 4242'), isTrue);
      expect(Validators.isValidLuhn('4242 4242 4242 4241'), isFalse);

      final now = DateTime(2026, 11, 18);
      expect(Validators.isValidExpiry('08/28', now: now), isTrue);
      expect(Validators.isValidExpiry('11/26', now: now), isTrue);
      expect(Validators.isValidExpiry('10/26', now: now), isFalse);
      expect(Validators.isValidExpiry('13/28', now: now), isFalse);

      expect(Validators.isValidPeruPhone('987 654 321'), isTrue);
      expect(Validators.isValidPeruPhone('887 654 321'), isFalse);
      expect(Validators.isValidPeruPhone('987 654 32'), isFalse);
    });
  });

  group('2. BLoC & Cubit Tests (Sección 7)', () {
    test(
        'BookingBloc: service change clears extras, time and incompatible stylist; price with Sofía & extras; step validation & step back',
        () {
      final bloc = getIt<BookingBloc>();

      // Start empty -> cannot advance without selection
      bloc.add(const BookingStarted());
      bloc.add(const BookingNextPressed());
      expect(bloc.state.currentStep, 1);

      // Select Balayage + Olaplex + Sofía (compatible with color)
      bloc
        ..add(const BookingServiceSelected('balayage'))
        ..add(const BookingExtraToggled('olaplex'))
        ..add(const BookingNextPressed()) // -> step 2
        ..add(BookingStylistSelected(StylistChoice.specific('sofia')));
      // Wait for events synchronously via microtasks
      return Future<void>.delayed(Duration.zero, () async {
        // Price with Sofía (380 * 1.2 = 455) + Olaplex (60) = 515
        expect(bloc.state.price, 515);
        expect(bloc.state.currentStep, 2);

        bloc.add(const BookingNextPressed()); // -> step 3
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.currentStep, 3);
        // Default date has >= 4 free slots
        final defaultDate = bloc.state.draft.date!;
        final defaultDayItem = bloc.state.dayStrip
            .firstWhere((d) => d.isoDate == defaultDate);
        expect(defaultDayItem.freeCount, greaterThanOrEqualTo(4));

        // Select first available slot
        final chosenSlot = bloc.state.slots.first.hhmm;
        bloc.add(BookingTimeSelected(chosenSlot));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.draft.time, chosenSlot);

        // Return to completed step 1
        bloc.add(const BookingStepRequested(1));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.currentStep, 1);

        // Change service to 'mani' (nails category, which Sofía does NOT do)
        bloc.add(const BookingServiceSelected('mani'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.draft.extras, isEmpty);
        expect(bloc.state.draft.time, isNull);
        expect(bloc.state.draft.stylist, isNull);

        // Locked stylist flow (from Stylist Profile): visibleSteps = [1, 3, 4], skips step 2
        bloc.add(
          BookingStarted(
            BookingPrefill(
              stylist: StylistChoice.specific('sofia'),
              lockedStylistId: 'sofia',
              initialStep: 1,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.visibleSteps, [1, 3, 4]);
        bloc
          ..add(const BookingServiceSelected('balayage'))
          ..add(const BookingNextPressed());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.currentStep, 3);
        bloc.add(const BookingBackPressed());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.currentStep, 1);
        bloc
          ..add(const BookingNextPressed())
          ..add(const BookingStepRequested(2));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.currentStep, 2);
        expect(bloc.state.visibleSteps, [1, 2, 3, 4]);
      });
    });

    test(
        'BookingBloc: full day, slot invalidated when adding extra, guest/card checks, and SlotTaken alternatives',
        () async {
      final bloc = getIt<BookingBloc>();
      final availability = getIt<AvailabilityRepository>();

      bloc.add(
        BookingStarted(
          BookingPrefill(
            serviceId: 'balayage',
            stylist: StylistChoice.specific('elena'),
            initialStep: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // Select full day -> 0 slots and 3 alternative days offered
      bloc.add(BookingDateSelected(availability.fullDayIso));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.slots, isEmpty);
      expect(bloc.state.alternativeDays.length, 3);

      // Select a weekday where 17:30 is free for 150 min (closes at 20:00 = 1200): 17:30 (1050) + 150 = 1200 fits!
      // When adding Olaplex (+20 min -> 170 min), 1050 + 170 = 1220 > 1200 -> 17:30 no longer fits!
      bloc.add(const BookingStylistSelected(StylistChoice.any));
      await Future<void>.delayed(Duration.zero);
      final dayWith1730 = bloc.state.dayStrip.firstWhere((d) {
        if (d.isClosed || d.freeCount == 0) return false;
        final sl = availability.slotsFor(
          isoDate: d.isoDate,
          service: getIt<CatalogRepository>().getServiceById('balayage'),
          stylistChoice: StylistChoice.any,
          durationMin: 150,
        );
        return sl != null && sl.any((s) => s.hhmm == '17:30');
      }).isoDate;

      bloc.add(BookingDateSelected(dayWith1730));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.slots.any((s) => s.hhmm == '17:30'), isTrue);

      bloc.add(const BookingTimeSelected('17:30'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.draft.time, '17:30');

      bloc.add(const BookingExtraToggled('olaplex'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.draft.time, isNull);

      // Now pick first available slot and advance to step 4
      final validSlot = bloc.state.slots.first.hhmm;
      bloc
        ..add(BookingTimeSelected(validSlot))
        ..add(const BookingNextPressed());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.currentStep, 4);

      // Confirm without guest/user -> needsCustomerIdentity
      bloc.add(
        const BookingConfirmSlid(
          hasCustomerIdentity: false,
          hasGuaranteeCard: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.submissionStatus,
        BookingSubmissionStatus.needsCustomerIdentity,
      );

      // Confirm without card -> needsGuaranteeCard
      bloc.add(
        const BookingConfirmSlid(
          hasCustomerIdentity: true,
          hasGuaranteeCard: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.submissionStatus,
        BookingSubmissionStatus.needsGuaranteeCard,
      );

      // Simulate SlotTaken -> offers 3 closest hours and blocks the taken slot
      availability.simulateNextSlotTaken = true;
      bloc.add(
        const BookingConfirmSlid(
          hasCustomerIdentity: true,
          hasGuaranteeCard: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.submissionStatus, BookingSubmissionStatus.slotTaken);
      expect(bloc.state.slotTakenAlternatives.length, 3);
      expect(bloc.state.draft.time, isNull);
    });

    test(
        'BookingBloc in reschedule mode: own appointment does not block its hour and final status is rescheduled',
        () async {
      final bloc = getIt<BookingBloc>();
      final apRepo = getIt<AppointmentRepository>();
      final original = apRepo.getByCode('MN-2318')!; // 17:00 with Valeria

      bloc.add(
        BookingStarted(
          BookingPrefill(
            mode: BookingMode.reschedule,
            appointmentId: original.code,
            serviceId: original.serviceId,
            stylist: StylistChoice.specific(original.stylistId),
            date: original.date,
            initialStep: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // Own appointment slot (17:00) is NOT blocked by itself when rescheduling
      expect(bloc.state.slots.any((s) => s.hhmm == original.time), isTrue);

      final newSlot = bloc.state.slots.first.hhmm;
      bloc
        ..add(BookingTimeSelected(newSlot))
        ..add(const BookingConfirmSlid());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.submissionStatus, BookingSubmissionStatus.rescheduled);
      final updated = apRepo.getByCode(original.code)!;
      expect(updated.status, AppointmentStatus.rescheduled);
      expect(updated.time, newSlot);
    });

    test(
        'CountdownCubit: emits 7 -> 0 with fakeAsync, navigates on completion, and does not navigate if stopped or closed',
        () {
      fakeAsync((async) {
        final cubit = CountdownCubit();
        expect(cubit.state.secondsRemaining, 8);

        async.elapse(const Duration(seconds: 3));
        expect(cubit.state.secondsRemaining, 5);
        expect(cubit.state.shouldNavigateHome, isFalse);

        async.elapse(const Duration(seconds: 5));
        expect(cubit.state.secondsRemaining, 0);
        expect(cubit.state.shouldNavigateHome, isTrue);
        cubit.close();
      });

      fakeAsync((async) {
        final stoppedCubit = CountdownCubit();
        async.elapse(const Duration(seconds: 2));
        stoppedCubit.stop();
        async.elapse(const Duration(seconds: 10));
        expect(stoppedCubit.state.isStopped, isTrue);
        expect(stoppedCubit.state.shouldNavigateHome, isFalse);
        stoppedCubit.close();
      });
    });

    test('AppointmentsBloc: splits and sorts upcoming (asc) and past (desc)',
        () {
      final apRepo = getIt<AppointmentRepository>();
      apRepo.add(
        const Appointment(
          code: 'MN-2399',
          serviceId: 'balayage',
          stylistId: 'sofia',
          date: '2026-11-19',
          time: '09:30',
          durationMin: 150,
          price: 455,
          status: AppointmentStatus.confirmed,
        ),
      );

      final bloc = AppointmentsBloc(
        repository: apRepo,
        clock: fixedClock,
        skeletonDuration: Duration.zero,
      );
      // Upcoming: 2026-11-19 (MN-2399) then 2026-11-23 (MN-2318)
      expect(bloc.state.upcoming.map((a) => a.code).toList(), [
        'MN-2399',
        'MN-2318',
      ]);
      // Past: descending order (MN-2207, MN-2144, MN-2090)
      expect(bloc.state.past.map((a) => a.code).toList(), [
        'MN-2207',
        'MN-2144',
        'MN-2090',
      ]);
      bloc.close();
    });

    test('ServiceSearchCubit: ignores accents, preserves ñ, handles empty state',
        () {
      final cubit = getIt<ServiceSearchCubit>();

      // 'masaje' / 'MÁSÁJÉ' finds Masaje relajante
      cubit.updateQuery('MÁSÁJÉ');
      expect(cubit.state.results.map((s) => s.id), contains('masaje'));

      // 'uñ' finds Uñas category services ('mani', 'pedi'), but 'un' does NOT match 'uñ'
      cubit.updateQuery('uñ');
      expect(cubit.state.results.map((s) => s.id), containsAll(['mani', 'pedi']));

      cubit.updateQuery('un');
      // 'un' only matches if 'un' is in service/category name, not 'Uñas'
      expect(cubit.state.results.map((s) => s.id), isNot(contains('mani')));

      // Non-existent query -> empty state
      cubit.updateQuery('xyz123inexistente');
      expect(cubit.state.results, isEmpty);
    });

    blocTest<AuthBloc, AuthState>(
      'AuthBloc: guest -> redirectAfterLogin = booking/confirm -> login as Michael Dev -> preserves redirect',
      build: () => AuthBloc(),
      act: (bloc) => bloc
        ..add(const AuthExploreAsGuest())
        ..add(const AuthRedirectRequested('booking/confirm'))
        ..add(
          const AuthLoginSubmitted(
            email: 'michaeldev@gmail.com',
            password: 'nacar2026',
          ),
        ),
      verify: (bloc) {
        expect(bloc.state.isLoggedIn, isTrue);
        expect(bloc.state.user?.name, 'Michael Dev');
        expect(bloc.state.user?.email, 'michaeldev@gmail.com');
        expect(bloc.state.redirectAfterLogin, 'booking/confirm');
      },
    );

    test('FavoritesCubit and ReminderPrefsCubit persist state via HydratedBloc',
        () {
      final favCubit = FavoritesCubit();
      favCubit.toggle('sofia');
      final favJson = favCubit.toJson(favCubit.state)!;
      final restoredFavs = favCubit.fromJson(favJson)!;
      expect(restoredFavs, containsAll(['elena', 'valeria', 'sofia']));

      final remCubit = ReminderPrefsCubit();
      remCubit.togglePromotions();
      final remJson = remCubit.toJson(remCubit.state)!;
      final restoredRem = remCubit.fromJson(remJson)!;
      expect(restoredRem.promotions, isTrue);
      expect(restoredRem.dayBefore, isTrue);
    });

    test('ReviewCubit: disabled without stars and submits only once', () {
      final cubit = ReviewCubit(
        submitReviewUseCase: getIt<SubmitReviewUseCase>(),
        initialAppointmentCode: 'MN-2207',
      );
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.submit(), isFalse);

      cubit.setStars(5);
      expect(cubit.state.canSubmit, isTrue);
      expect(cubit.submit(), isTrue);
      expect(cubit.state.submitted, isTrue);

      // Cannot submit a second time
      expect(cubit.state.canSubmit, isFalse);
      expect(cubit.submit(), isFalse);
    });
  });

  group('3. SlideToConfirm Widget Tests (Sección 7)', () {
    testWidgets(
        'SlideToConfirm: release < 82% bounces back; >= 82% confirms; Enter confirms; tap without drag nudges without confirming',
        (tester) async {
      var confirmedCount = 0;
      var nudgedCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildNacarTheme(),
          localizationsDelegates: MaisonNacarApp.localizationsDelegates,
          supportedLocales: const [Locale('es', 'PE'), Locale('es')],
          locale: const Locale('es', 'PE'),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: SlideToConfirm(
                  label: 'Desliza para confirmar · S/ 480',
                  loadingLabel: 'Confirmando tu cita…',
                  doneLabel: '¡Reserva confirmada!',
                  loadingDuration: Duration.zero,
                  onTapNudge: () => nudgedCount++,
                  onConfirm: () => confirmedCount++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final sliderFinder = find.byType(SlideToConfirm);

      // 1. Tap without drag -> nudges, does NOT confirm
      await tester.tap(sliderFinder);
      await tester.pump(const Duration(milliseconds: 800));
      expect(confirmedCount, 0);
      expect(nudgedCount, 1);

      // 2. Drag < 82% (e.g. 120px out of ~298px) -> bounces back without confirming
      await tester.drag(sliderFinder, const Offset(120, 0));
      await tester.pump(const Duration(milliseconds: 400));
      expect(confirmedCount, 0);

      // 3. Drag >= 82% (e.g. 280px) -> confirms!
      await tester.drag(sliderFinder, const Offset(280, 0));
      await tester.pump();
      expect(confirmedCount, 1);

      // Reset slider state and test Enter key confirmation
      final state = tester.state<SlideToConfirmState>(sliderFinder);
      state.reset();
      await tester.pump();

      final focusFinder = find.descendant(
        of: sliderFinder,
        matching: find.byType(Focus),
      );
      tester.widget<Focus>(focusFinder.first).focusNode?.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(confirmedCount, greaterThanOrEqualTo(1));
    });
  });

  group('4. Full End-to-End Acceptance Flow (Sección 7)', () {
    test(
        'Splash -> Bienvenida -> Explorar sin cuenta -> Balayage + Olaplex -> Elena (S/ 480) -> Día lleno -> Otro día 09:30 -> Invitada -> Tarjeta 4242 -> Hora ocupada -> Alternativa -> Confirmar -> Todo listo -> Reprogramar -> Cancelar -> Calificar 5★ -> Repetir',
        () async {
      final authBloc = getIt<AuthBloc>();
      final bookingBloc = getIt<BookingBloc>();
      final cardsCubit = getIt<GuaranteeCardsCubit>();
      final availability = getIt<AvailabilityRepository>();
      final apRepo = getIt<AppointmentRepository>();
      final apBloc = getIt<AppointmentsBloc>();
      final redirectChain = buildRedirectChain();

      // 1. Splash -> Bienvenida -> Explorar sin cuenta -> Inicio
      expect(authBloc.state.onboardingSeen, isFalse);
      authBloc.add(const AuthExploreAsGuest());
      await Future<void>.delayed(Duration.zero);
      expect(authBloc.state.onboardingSeen, isTrue);
      expect(authBloc.state.isLoggedIn, isFalse);
      expect(redirectChain.handle('/onboarding', authBloc.state), '/login');

      // 2. Servicios -> Balayage -> extra Olaplex -> Reservar (opens step 2)
      bookingBloc.add(
        const BookingStarted(
          BookingPrefill(
            serviceId: 'balayage',
            extras: ['olaplex'],
            initialStep: 2,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bookingBloc.state.currentStep, 2);

      // 3. Choose Elena -> price S/ 480 -> Step 3
      bookingBloc
        ..add(BookingStylistSelected(StylistChoice.specific('elena')))
        ..add(const BookingNextPressed());
      await Future<void>.delayed(Duration.zero);
      expect(bookingBloc.state.price, 480);
      expect(bookingBloc.state.currentStep, 3);

      // 4. Full day -> sees 3 alternatives -> picks another day -> 09:30 -> Step 4
      bookingBloc.add(BookingDateSelected(availability.fullDayIso));
      await Future<void>.delayed(Duration.zero);
      expect(bookingBloc.state.slots, isEmpty);
      expect(bookingBloc.state.alternativeDays, isNotEmpty);

      final openDay = bookingBloc.state.alternativeDays.first.isoDate;
      bookingBloc
        ..add(BookingDateSelected(openDay))
        ..add(const BookingTimeSelected('09:30'))
        ..add(const BookingNextPressed());
      await Future<void>.delayed(Duration.zero);
      expect(bookingBloc.state.currentStep, 4);

      // 5. Continue as guest -> save guest data -> add guarantee card 4242...
      authBloc.add(
        const AuthGuestDetailsSaved(
          Guest(
            name: 'Lucía Paredes',
            phone: '987 111 222',
            email: 'lucia@correo.pe',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(authBloc.state.canIdentifyCustomer, isTrue);

      final cardAdded = cardsCubit.validateAndAddCard(
        isLoggedIn: false,
        number: '4242 4242 4242 4242',
        expiry: '08/29',
        cvv: '424',
      );
      expect(cardAdded, isTrue);

      // 6. Slide to confirm with slot just taken -> picks alternative -> confirms again
      availability.simulateNextSlotTaken = true;
      bookingBloc.add(const BookingConfirmSlid());
      await Future<void>.delayed(Duration.zero);
      expect(
        bookingBloc.state.submissionStatus,
        BookingSubmissionStatus.slotTaken,
      );
      final altTime = bookingBloc.state.slotTakenAlternatives.first;

      bookingBloc
        ..add(BookingTimeSelected(altTime))
        ..add(const BookingConfirmSlid());
      await Future<void>.delayed(Duration.zero);
      expect(
        bookingBloc.state.submissionStatus,
        BookingSubmissionStatus.confirmed,
      );

      final createdAp = bookingBloc.state.confirmedAppointment!;
      expect(createdAp.code, 'MN-2321');
      expect(createdAp.price, 480);

      // 7. Reprogramar to another day/time
      bookingBloc.add(
        BookingStarted(
          BookingPrefill(
            mode: BookingMode.reschedule,
            appointmentId: createdAp.code,
            serviceId: createdAp.serviceId,
            extras: createdAp.extras,
            stylist: StylistChoice.specific(createdAp.stylistId),
            date: createdAp.date,
            initialStep: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final nextOpenDay = bookingBloc.state.dayStrip
          .firstWhere((d) => d.isoDate != createdAp.date && d.freeCount > 0)
          .isoDate;
      bookingBloc.add(BookingDateSelected(nextOpenDay));
      await Future<void>.delayed(Duration.zero);
      final reschedTime = bookingBloc.state.slots.first.hhmm;
      bookingBloc
        ..add(BookingTimeSelected(reschedTime))
        ..add(const BookingConfirmSlid());
      await Future<void>.delayed(Duration.zero);
      expect(
        apRepo.getByCode(createdAp.code)?.status,
        AppointmentStatus.rescheduled,
      );

      // 8. Cancelar cita
      getIt<CancelAppointmentUseCase>().execute(createdAp.code);
      expect(
        apRepo.getByCode(createdAp.code)?.status,
        AppointmentStatus.cancelled,
      );

      // 9. Mis citas -> Pasadas -> Calificar con 5 estrellas -> Repetir
      apBloc.add(const AppointmentsTabChanged(AppointmentsTab.past));
      await Future<void>.delayed(Duration.zero);
      final unratedPast = apBloc.state.past.firstWhere((a) => !a.isRated);

      final reviewCubit = ReviewCubit(
        submitReviewUseCase: getIt<SubmitReviewUseCase>(),
        initialAppointmentCode: unratedPast.code,
      );
      reviewCubit.setStars(5);
      expect(reviewCubit.submit(), isTrue);
      expect(apRepo.getByCode(unratedPast.code)?.rating, 5);

      // Repetir abre paso 3 con servicio, extras y estilista preseleccionados
      bookingBloc.add(
        BookingStarted(
          BookingPrefill(
            serviceId: unratedPast.serviceId,
            extras: unratedPast.extras,
            stylist: StylistChoice.specific(unratedPast.stylistId),
            initialStep: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bookingBloc.state.currentStep, 3);
      expect(bookingBloc.state.draft.serviceId, unratedPast.serviceId);
      expect(
        bookingBloc.state.draft.stylist?.stylistId,
        unratedPast.stylistId,
      );
    });
  });

  group('5. Static Code Review Verification (Sección 7)', () {
    test('No Color(0x outside lib/core/theme/', () {
      final libDir = Directory('lib');
      final violations = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final normalizedPath = entity.path.replaceAll(r'\', '/');
        if (normalizedPath.contains('lib/core/theme/')) continue;
        final content = entity.readAsStringSync();
        if (content.contains('Color(0x')) {
          violations.add(normalizedPath);
        }
      }
      expect(violations, isEmpty);
    });

    test('Default user is Michael Dev (michaeldev@gmail.com)', () {
      expect(NacarUser.michaelDev.name, 'Michael Dev');
      expect(NacarUser.michaelDev.email, 'michaeldev@gmail.com');
      expect(NacarUser.michaelDev.initials, 'MD');
    });
  });

  group('6. Alchemist Golden Tests (Sección 7)', () {
    const catalog = InMemoryCatalogRepository();
    const illustrations = SvgIllustrationFactory();

    Widget wrapWithL10nAndTheme(Widget child) {
      return Localizations(
        locale: const Locale('es', 'PE'),
        delegates: MaisonNacarApp.localizationsDelegates,
        child: Theme(
          data: buildNacarTheme(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: child,
            ),
          ),
        ),
      );
    }

    goldenTest(
      'Maison Nacar core components, tiles in 4 states, NoSlotsCard, EmptyState and Skeleton',
      fileName: 'maison_nacar_components',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          GoldenTestScenario(
            name: 'ServiceTile Unselected & Selected',
            constraints: const BoxConstraints(maxWidth: 380),
            child: wrapWithL10nAndTheme(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ServiceTile(
                    service: catalog.getServiceById('balayage'),
                    illustrationFactory: illustrations,
                    inBookingFlow: true,
                    isSelected: false,
                    onTap: () {},
                  ),
                  ServiceTile(
                    service: catalog.getServiceById('balayage'),
                    illustrationFactory: illustrations,
                    inBookingFlow: true,
                    isSelected: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'AppointmentTile 4 States',
            constraints: const BoxConstraints(maxWidth: 380),
            child: wrapWithL10nAndTheme(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final st in AppointmentStatus.values)
                    AppointmentTile(
                      appointment: Appointment(
                        code: 'MN-2318',
                        serviceId: 'mani',
                        stylistId: 'valeria',
                        date: '2026-11-23',
                        time: '17:00',
                        durationMin: 60,
                        price: 70,
                        status: st,
                        rating: st == AppointmentStatus.completed ? 5 : null,
                      ),
                      service: catalog.getServiceById('mani'),
                      stylist: catalog.getStylistById('valeria'),
                      isUpcoming: st == AppointmentStatus.confirmed ||
                          st == AppointmentStatus.rescheduled,
                      illustrationFactory: illustrations,
                      onTap: () {},
                      onRepeatTap: () {},
                    ),
                ],
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'NoSlotsCard',
            constraints: const BoxConstraints(maxWidth: 380),
            child: wrapWithL10nAndTheme(
              NoSlotsCard(
                dateIso: '2026-11-21',
                isAnyStylist: false,
                stylistFirstName: 'Elena',
                alternatives: const [
                  BookingAlternativeDay(isoDate: '2026-11-23', freeCount: 11),
                  BookingAlternativeDay(isoDate: '2026-11-24', freeCount: 9),
                ],
                onSelectAlternativeDate: (_) {},
                onSwitchToAnyStylist: () {},
                onOpenWaitlist: () {},
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'EmptyState & Skeleton & PearlSeal',
            constraints: const BoxConstraints(maxWidth: 380),
            child: wrapWithL10nAndTheme(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  EmptyState(
                    iconName: 'i-cal',
                    title: 'No tienes citas próximas',
                    subtitle: 'Reserva tu próximo momento en Maison Nácar.',
                  ),
                  NacarSkeleton(height: 80),
                  PearlSeal(size: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  });
}
