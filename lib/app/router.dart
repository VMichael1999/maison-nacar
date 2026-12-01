import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/utils/nacar_dates.dart';
import '../core/widgets/illustration_factory.dart';
import '../core/widgets/nacar_common_widgets.dart';
import '../features/appointments/data/appointment_repository.dart';
import '../features/appointments/domain/appointment_use_cases.dart';
import '../features/appointments/domain/cancel_policy.dart';
import '../features/appointments/presentation/appointments_bloc.dart';
import '../features/appointments/presentation/appointments_screens.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/auth/presentation/splash_onboarding_screens.dart';
import '../features/availability/data/availability_repository.dart';
import '../features/booking/domain/pricing_policy.dart';
import '../features/booking/presentation/booking_screens.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/catalog/presentation/catalog_screens.dart';
import '../features/profile/presentation/profile_screens.dart';
import '../features/stylist/presentation/stylist_screens.dart';
import 'di.dart';

/// Chain of Responsibility pattern for route redirection (Section 4.4).
abstract class RedirectNode {
  RedirectNode? next;

  RedirectNode linkWith(RedirectNode nextNode) {
    next = nextNode;
    return nextNode;
  }

  String? handle(String location, AuthState authState) {
    final result = evaluate(location, authState);
    if (result != null) return result;
    return next?.handle(location, authState);
  }

  String? evaluate(String location, AuthState authState);
}

class OnboardingRedirectNode extends RedirectNode {
  @override
  String? evaluate(String location, AuthState authState) {
    if (location == '/onboarding' && authState.onboardingSeen) {
      return authState.isLoggedIn ? '/home' : '/login';
    }
    return null;
  }
}

class PostLoginRedirectNode extends RedirectNode {
  @override
  String? evaluate(String location, AuthState authState) {
    if (location == '/login' &&
        authState.isLoggedIn &&
        authState.redirectAfterLogin == 'booking/confirm') {
      return '/booking';
    }
    return null;
  }
}

RedirectNode buildRedirectChain() {
  final head = OnboardingRedirectNode();
  head.linkWith(PostLoginRedirectNode());
  return head;
}

class NacarShellScaffold extends StatelessWidget {
  const NacarShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BlocBuilder<AppointmentsBloc, AppointmentsState>(
              builder: (context, apState) {
                return NacarTabBar(
                  currentIndex: navigationShell.currentIndex,
                  upcomingAppointmentsCount: apState.upcoming.length,
                  onTap: (index) {
                    if (index == 2) {
                      context.read<AppointmentsBloc>().add(
                            const AppointmentsRefreshed(withSkeleton: true),
                          );
                    }
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

GoRouter buildNacarRouter({
  String initialLocation = '/splash',
  bool enableRedirectChain = false,
}) {
  final catalog = getIt<CatalogRepository>();
  final availability = getIt<AvailabilityRepository>();
  final appointments = getIt<AppointmentRepository>();
  final pricing = getIt<PricingPolicy>();
  final cancelPolicy = getIt<CancelPolicy>();
  final cancelUseCase = getIt<CancelAppointmentUseCase>();
  final submitReviewUseCase = getIt<SubmitReviewUseCase>();
  final illustrations = getIt<IllustrationFactory>();
  final clock = getIt<NacarClock>();
  final redirectChain = buildRedirectChain();

  return GoRouter(
    initialLocation: initialLocation,
    redirect: enableRedirectChain
        ? (context, state) {
            final authState = getIt<AuthBloc>().state;
            return redirectChain.handle(state.matchedLocation, authState);
          }
        : null,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(
          catalog: catalog,
          illustrationFactory: illustrations,
          clock: clock,
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => NacarShellScaffold(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => HomeScreen(
                  catalog: catalog,
                  illustrationFactory: illustrations,
                  clock: clock,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/services',
                builder: (context, state) => ServicesScreen(
                  catalog: catalog,
                  illustrationFactory: illustrations,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/appointments',
                builder: (context, state) => AppointmentsScreen(
                  catalog: catalog,
                  illustrationFactory: illustrations,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/services/:id',
        builder: (context, state) => ServiceDetailScreen(
          serviceId: state.pathParameters['id'] ?? 'balayage',
          catalog: catalog,
          illustrationFactory: illustrations,
        ),
      ),
      GoRoute(
        path: '/stylists/:id',
        builder: (context, state) => StylistProfileScreen(
          stylistId: state.pathParameters['id'] ?? 'sofia',
          catalog: catalog,
          availability: availability,
          appointments: appointments,
          illustrationFactory: illustrations,
        ),
      ),
      GoRoute(
        path: '/booking',
        builder: (context, state) => BookingScreen(
          catalog: catalog,
          availability: availability,
          appointments: appointments,
          pricing: pricing,
          cancelPolicy: cancelPolicy,
          illustrationFactory: illustrations,
          clock: clock,
        ),
      ),
      GoRoute(
        path: '/booking-done',
        builder: (context, state) => BookingDoneScreen(
          appointmentCode: state.extra as String?,
          catalog: catalog,
          appointments: appointments,
          illustrationFactory: illustrations,
        ),
      ),
      GoRoute(
        path: '/appointments/:code',
        builder: (context, state) => AppointmentDetailScreen(
          appointmentCode: state.pathParameters['code'] ?? 'MN-2318',
          catalog: catalog,
          appointments: appointments,
          cancelPolicy: cancelPolicy,
          cancelAppointmentUseCase: cancelUseCase,
          illustrationFactory: illustrations,
          clock: clock,
        ),
      ),
      GoRoute(
        path: '/rate/:code',
        builder: (context, state) => RateVisitScreen(
          appointmentCode: state.pathParameters['code'] ?? 'MN-2207',
          catalog: catalog,
          appointments: appointments,
          submitReviewUseCase: submitReviewUseCase,
          illustrationFactory: illustrations,
        ),
      ),
      GoRoute(
        path: '/cards',
        builder: (context, state) => const GuaranteeCardsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => NotificationsScreen(
          appointments: appointments,
        ),
      ),
      GoRoute(
        path: '/salon',
        builder: (context, state) => SalonScreen(clock: clock),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => FavoritesScreen(
          catalog: catalog,
          availability: availability,
          illustrationFactory: illustrations,
        ),
      ),
    ],
  );
}
