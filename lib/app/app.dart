import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalCupertinoLocalizations, GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme/nacar_typography.dart';
import '../core/widgets/app_toast.dart';
import '../features/appointments/presentation/appointments_bloc.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/booking/presentation/booking_bloc.dart';
import '../features/catalog/presentation/home_cubit.dart';
import '../features/catalog/presentation/service_search_cubit.dart';
import '../features/notifications/presentation/notifications_cubit.dart';
import '../features/payment/presentation/guarantee_cards_cubit.dart';
import '../features/profile/presentation/profile_cubits.dart';
import '../features/stylist/presentation/favorites_cubit.dart';
import '../l10n/app_localizations.dart';
import 'di.dart';
import 'router.dart';

class MaisonNacarApp extends StatefulWidget {
  const MaisonNacarApp({
    super.key,
    this.initialRoute = '/splash',
  });

  final String initialRoute;

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    ...AppLocalizations.localizationsDelegates,
    ...GlobalMaterialLocalizations.delegates,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  State<MaisonNacarApp> createState() => _MaisonNacarAppState();
}

class _MaisonNacarAppState extends State<MaisonNacarApp> {
  late final GoRouter _router = buildNacarRouter(
    initialLocation: widget.initialRoute,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ToastCubit>.value(value: getIt<ToastCubit>()),
        BlocProvider<ConnectivityCubit>.value(
          value: getIt<ConnectivityCubit>(),
        ),
        BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
        BlocProvider<FavoritesCubit>.value(value: getIt<FavoritesCubit>()),
        BlocProvider<ReminderPrefsCubit>.value(
          value: getIt<ReminderPrefsCubit>(),
        ),
        BlocProvider<GuaranteeCardsCubit>.value(
          value: getIt<GuaranteeCardsCubit>(),
        ),
        BlocProvider<NotificationsCubit>.value(
          value: getIt<NotificationsCubit>(),
        ),
        BlocProvider<HomeCubit>.value(value: getIt<HomeCubit>()),
        BlocProvider<ServiceSearchCubit>.value(
          value: getIt<ServiceSearchCubit>(),
        ),
        BlocProvider<AppointmentsBloc>.value(value: getIt<AppointmentsBloc>()),
        BlocProvider<BookingBloc>.value(value: getIt<BookingBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Maison Nácar',
        debugShowCheckedModeBanner: false,
        theme: buildNacarTheme(),
        routerConfig: _router,
        locale: const Locale('es', 'PE'),
        supportedLocales: const [
          Locale('es', 'PE'),
          Locale('es'),
        ],
        localizationsDelegates: MaisonNacarApp.localizationsDelegates,
        builder: (context, child) {
          return DefaultTextStyle(
            style: NacarTypography.jost(),
            child: Stack(
              children: [
                Positioned.fill(child: child ?? const SizedBox.shrink()),
                const OfflineView(),
                const AppToastHost(),
              ],
            ),
          );
        },
      ),
    );
  }
}
