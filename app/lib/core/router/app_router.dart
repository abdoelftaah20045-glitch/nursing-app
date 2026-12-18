import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers.dart';
import '../../features/auth/forgot_password_page.dart';
import '../../features/auth/auth_callback_page.dart';
import '../../features/auth/sign_in_page.dart';
import '../../features/auth/sign_up_page.dart';
import '../../features/home/home_page.dart';
import '../../features/bookings/bookings_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/nurse/nurse_profile_page.dart';
import '../../features/admin/admin_bookings_page.dart';
import '../../features/admin/admin_catalog_page.dart';
import '../../features/admin/admin_payments_page.dart';
import '../../features/admin/admin_overview_page.dart';
import '../../features/admin/admin_institutions_page.dart';
import '../../features/admin/admin_tickets_page.dart';
import '../../features/admin/admin_providers_page.dart';
import '../../features/admin/commission_rules_page.dart';
import '../../features/catalog/catalog_page.dart';
import '../../features/directory/institution_directory_page.dart';
import '../../features/search/nurse_public_profile_page.dart';
import '../../features/search/search_page.dart';
import '../../features/bookings/booking_details_page.dart';
import '../../features/bookings/create_booking_page.dart';
import '../../features/catalog/service_detail_page.dart';
import '../../features/institution/institution_booking_assign_page.dart';
import '../../features/institution/institution_bookings_page.dart';
import '../../features/institution/institution_branches_page.dart';
import '../../features/institution/institution_departments_page.dart';
import '../../features/institution/institution_services_page.dart';
import '../../features/institution/institution_requests_page.dart';
import '../../features/institution/institution_shifts_page.dart';
import '../../features/institution/institution_profile_page.dart';
import '../../features/institution/institution_team_page.dart';
import '../../features/institution/institution_register_page.dart';
import '../../features/nurse/nurse_availability_page.dart';
import '../../features/nurse/nurse_earnings_page.dart';
import '../../features/nurse/nurse_service_area_page.dart';
import '../../features/nurse/nurse_services_page.dart';
import '../../features/patient/addresses_page.dart';
import '../../features/patient/patient_profile_page.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../../features/onboarding/welcome_page.dart';
import '../../features/session/blocked_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/support/support_page.dart';
import '../../features/profile/profile_page.dart';
import '../../data/repositories/profile_repository.dart';
import '../../features/auth/auth_messages.dart';
import '../../features/session/session_controller.dart';
import '../../features/session/splash_page.dart';
import '../../features/session/unsupported_page.dart';
import '../../l10n/generated/app_localizations.dart';
import '../widgets/state_views.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<AsyncValue<Object?>>(ref.read(sessionProvider));
  ref.listen<AsyncValue<Object?>>(
    sessionProvider,
    (_, next) => refresh.value = next,
  );
  // شاشة الترحيب تُقرأ من التخزين المحلي بشكل غير متزامن؛ بدون هذا الاستماع
  // يبقى الراوتر على قراره الأول ولا يظهر الترحيب في أول تثبيت.
  ref.listen<bool?>(
    welcomeSeenProvider,
    (_, next) => refresh.value = AsyncValue.data(next),
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final location = state.matchedLocation;
      final onAuthRoute = Routes.authRoutes.contains(location);

      // شاشة الترحيب مرة واحدة عند أول تثبيت، قبل أي شيء آخر.
      final welcome = ref.read(welcomeSeenProvider);
      if (welcome == false) {
        return location == Routes.welcome ? null : Routes.welcome;
      }
      if (welcome == true && location == Routes.welcome) {
        return Routes.signIn;
      }

      // لا نعرف بعد من المستخدم: شاشة الإقلاع.
      if (session.isLoading && !session.hasValue) {
        return location == Routes.splash ? null : Routes.splash;
      }

      // فشل قراءة الحساب: شاشة خطأ قابلة لإعادة المحاولة.
      if (session.hasError) {
        return location == Routes.error ? null : Routes.error;
      }

      final account = session.value;
      final signedIn = account?.isSignedIn ?? false;

      // شاشة رابط البريد متاحة قبل الدخول وبعده (تأكيد حساب أو كلمة مرور جديدة).
      if (location == Routes.authCallback) return null;

      if (!signedIn) {
        return onAuthRoute ? null : Routes.signIn;
      }

      if (account!.isBlocked) {
        return location == Routes.blocked ? null : Routes.blocked;
      }

      final role = account.primaryRole;
      if (role == null) {
        return location == Routes.unsupported ? null : Routes.unsupported;
      }

      if (account.needsProfileCompletion) {
        return location == Routes.onboarding ? null : Routes.onboarding;
      }

      final home = Routes.homeFor(role);
      if (onAuthRoute ||
          location == Routes.splash ||
          location == Routes.unsupported ||
          location == Routes.onboarding ||
          location == Routes.blocked) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: Routes.authCallback,
        builder: (context, state) =>
            AuthCallbackPage(kind: authCallbackKind(state.uri)),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: Routes.signUp,
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: Routes.patientHome,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: Routes.nurseHome,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: Routes.agencyHome,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: Routes.hospitalHome,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: Routes.adminHome,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: Routes.support,
        builder: (context, state) => const SupportPage(),
      ),
      GoRoute(
        path: Routes.bookings,
        builder: (context, state) => const BookingsPage(),
      ),
      GoRoute(
        path: Routes.patientProfile,
        builder: (context, state) => const PatientProfilePage(),
      ),
      GoRoute(
        path: Routes.addresses,
        builder: (context, state) => const AddressesPage(),
      ),
      GoRoute(
        path: Routes.nurseProfile,
        builder: (context, state) => const NurseProfilePage(),
      ),
      GoRoute(
        path: Routes.nurseServices,
        builder: (context, state) => const NurseServicesPage(),
      ),
      GoRoute(
        path: Routes.nurseAvailability,
        builder: (context, state) => const NurseAvailabilityPage(),
      ),
      GoRoute(
        path: Routes.institutionRegister,
        builder: (context, state) => const InstitutionRegisterPage(),
      ),
      GoRoute(
        path: Routes.institutionProfile,
        builder: (context, state) => const InstitutionProfilePage(),
      ),
      GoRoute(
        path: Routes.institutionBranches,
        builder: (context, state) => const InstitutionBranchesPage(),
      ),
      GoRoute(
        path: Routes.institutionTeam,
        builder: (context, state) => const InstitutionTeamPage(),
      ),
      GoRoute(
        path: Routes.institutionShifts,
        builder: (context, state) => const InstitutionShiftsPage(),
      ),
      GoRoute(
        path: Routes.institutionRequests,
        builder: (context, state) => const InstitutionRequestsPage(),
      ),
      GoRoute(
        path: Routes.institutionBookings,
        builder: (context, state) => const InstitutionBookingsPage(),
      ),
      GoRoute(
        path: Routes.institutionBookingAssign,
        builder: (context, state) => InstitutionBookingAssignPage(
          bookingId: state.uri.queryParameters['booking'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.nurseEarnings,
        builder: (context, state) => const NurseEarningsPage(),
      ),
      GoRoute(
        path: Routes.nursePublicProfile,
        builder: (context, state) => NursePublicProfilePage(
          providerId: state.uri.queryParameters['provider'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.bookingDetails,
        builder: (context, state) => BookingDetailsPage(
          bookingId: state.uri.queryParameters['booking'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.searchBooking,
        builder: (context, state) => CreateBookingPage(
          providerId: state.uri.queryParameters['provider'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.catalog,
        builder: (context, state) => const CatalogPage(),
      ),
      GoRoute(
        path: '/catalog/:serviceId',
        builder: (context, state) =>
            ServiceDetailPage(serviceId: state.pathParameters['serviceId']!),
      ),
      GoRoute(
        path: Routes.search,
        builder: (context, state) =>
            SearchPage(serviceId: state.uri.queryParameters['service']),
      ),
      GoRoute(
        path: Routes.adminOverview,
        builder: (context, state) => const AdminOverviewPage(),
      ),
      GoRoute(
        path: Routes.adminProviders,
        builder: (context, state) => const AdminProvidersPage(),
      ),
      GoRoute(
        path: Routes.adminInstitutions,
        builder: (context, state) => const AdminInstitutionsPage(),
      ),
      GoRoute(
        path: Routes.adminTickets,
        builder: (context, state) => const AdminTicketsPage(),
      ),
      GoRoute(
        path: Routes.adminBookings,
        builder: (context, state) => const AdminBookingsPage(),
      ),
      GoRoute(
        path: Routes.adminPayments,
        builder: (context, state) => const AdminPaymentsPage(),
      ),
      GoRoute(
        path: Routes.commissionRules,
        builder: (context, state) => const CommissionRulesPage(),
      ),
      GoRoute(
        path: Routes.directory,
        builder: (context, state) => const InstitutionDirectoryPage(),
      ),
      GoRoute(
        path: Routes.nurseServiceArea,
        builder: (context, state) => const NurseServiceAreaPage(),
      ),
      GoRoute(
        path: Routes.adminCatalog,
        builder: (context, state) => const AdminCatalogPage(),
      ),
      GoRoute(
        path: Routes.institutionServices,
        builder: (context, state) => const InstitutionServicesPage(),
      ),
      GoRoute(
        path: Routes.institutionDepartments,
        builder: (context, state) => const InstitutionDepartmentsPage(),
      ),
      GoRoute(
        path: Routes.blocked,
        builder: (context, state) => const BlockedPage(),
      ),
      GoRoute(
        path: Routes.unsupported,
        builder: (context, state) => const UnsupportedPage(),
      ),
      GoRoute(
        path: Routes.error,
        builder: (context, state) => const _SessionErrorPage(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _SessionErrorPage extends ConsumerWidget {
  const _SessionErrorPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final error = ref.watch(sessionProvider).error;
    return Scaffold(
      body: SafeArea(
        child: ErrorView(
          message: error is ProfileFailure
              ? profileFailureText(l10n, error.kind)
              : l10n.errorUnexpected,
          retryLabel: l10n.commonRetry,
          onRetry: () => ref.invalidate(sessionProvider),
        ),
      ),
    );
  }
}
