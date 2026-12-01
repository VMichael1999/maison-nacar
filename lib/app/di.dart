import 'package:get_it/get_it.dart';
import '../core/utils/nacar_dates.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/illustration_factory.dart';
import '../features/appointments/data/appointment_repository.dart';
import '../features/appointments/domain/appointment_use_cases.dart';
import '../features/appointments/domain/cancel_policy.dart';
import '../features/appointments/presentation/appointments_bloc.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/availability/data/availability_repository.dart';
import '../features/availability/domain/slot_policy.dart';
import '../features/booking/domain/confirm_booking_use_case.dart';
import '../features/booking/domain/pricing_policy.dart';
import '../features/booking/presentation/booking_bloc.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/catalog/presentation/home_cubit.dart';
import '../features/catalog/presentation/service_search_cubit.dart';
import '../features/notifications/presentation/notifications_cubit.dart';
import '../features/payment/presentation/guarantee_cards_cubit.dart';
import '../features/profile/presentation/profile_cubits.dart';
import '../features/stylist/presentation/favorites_cubit.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies({
  NacarClock? clock,
  IllustrationFactory? illustrationFactory,
  Duration searchSkeletonDuration = const Duration(milliseconds: 420),
  Duration appointmentsSkeletonDuration = const Duration(milliseconds: 380),
}) {
  getIt.allowReassignment = true;

  final effectiveClock = clock ?? const NacarClock();
  final effectiveIllustrations =
      illustrationFactory ?? const PhotoFactory();

  getIt.registerSingleton<NacarClock>(effectiveClock);
  getIt.registerSingleton<IllustrationFactory>(effectiveIllustrations);

  final catalog = const InMemoryCatalogRepository();
  getIt.registerSingleton<CatalogRepository>(catalog);

  final pricing = PricingPolicy(catalog);
  getIt.registerSingleton<PricingPolicy>(pricing);

  const slotPolicy = SlotPolicy();
  getIt.registerSingleton<SlotPolicy>(slotPolicy);

  const cancelPolicy = CancelPolicy();
  getIt.registerSingleton<CancelPolicy>(cancelPolicy);

  final appointmentsRepo = InMemoryAppointmentRepository(
    catalog: catalog,
    pricing: pricing,
    clock: effectiveClock,
  );
  getIt.registerSingleton<AppointmentRepository>(appointmentsRepo);

  final availabilityRepo = InMemoryAvailabilityRepository(
    catalog: catalog,
    appointments: appointmentsRepo,
    clock: effectiveClock,
    policy: slotPolicy,
  );
  getIt.registerSingleton<AvailabilityRepository>(availabilityRepo);

  final cardRepo = InMemoryCardRepository();
  getIt.registerSingleton<CardRepository>(cardRepo);

  final notificationsCubit = NotificationsCubit(appointments: appointmentsRepo);
  getIt.registerSingleton<NotificationsCubit>(notificationsCubit);

  final confirmBookingUseCase = ConfirmBookingUseCase(
    catalog: catalog,
    availability: availabilityRepo,
    appointments: appointmentsRepo,
    pricing: pricing,
    notifications: notificationsCubit,
  );
  getIt.registerSingleton<ConfirmBookingUseCase>(confirmBookingUseCase);

  final rescheduleUseCase = RescheduleAppointmentUseCase(
    appointments: appointmentsRepo,
    catalog: catalog,
    notifications: notificationsCubit,
  );
  getIt.registerSingleton<RescheduleAppointmentUseCase>(rescheduleUseCase);

  final cancelUseCase = CancelAppointmentUseCase(
    appointments: appointmentsRepo,
  );
  getIt.registerSingleton<CancelAppointmentUseCase>(cancelUseCase);

  final submitReviewUseCase = SubmitReviewUseCase(
    appointments: appointmentsRepo,
    notifications: notificationsCubit,
  );
  getIt.registerSingleton<SubmitReviewUseCase>(submitReviewUseCase);

  getIt.registerSingleton<ToastCubit>(ToastCubit());
  getIt.registerSingleton<ConnectivityCubit>(ConnectivityCubit());
  getIt.registerSingleton<AuthBloc>(AuthBloc());
  getIt.registerSingleton<FavoritesCubit>(FavoritesCubit());
  getIt.registerSingleton<ReminderPrefsCubit>(ReminderPrefsCubit());
  getIt.registerSingleton<GuaranteeCardsCubit>(
    GuaranteeCardsCubit(repository: cardRepo, clock: effectiveClock),
  );
  getIt.registerSingleton<HomeCubit>(HomeCubit(catalog));
  getIt.registerSingleton<ServiceSearchCubit>(
    ServiceSearchCubit(catalog, skeletonDuration: searchSkeletonDuration),
  );
  getIt.registerSingleton<AppointmentsBloc>(
    AppointmentsBloc(
      repository: appointmentsRepo,
      clock: effectiveClock,
      skeletonDuration: appointmentsSkeletonDuration,
    ),
  );
  getIt.registerSingleton<BookingBloc>(
    BookingBloc(
      catalog: catalog,
      availability: availabilityRepo,
      pricing: pricing,
      confirmBookingUseCase: confirmBookingUseCase,
      clock: effectiveClock,
    ),
  );
}
