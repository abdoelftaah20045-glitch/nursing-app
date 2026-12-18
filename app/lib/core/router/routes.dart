import '../../data/models/user_role.dart';

/// مسارات التطبيق في مكان واحد. لا مسار مكتوب داخل شاشة.
abstract final class Routes {
  static const String splash = '/splash';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String onboarding = '/onboarding';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String support = '/support';
  static const String bookings = '/bookings';
  static const String bookingDetails = '/bookings/details';
  static const String patientProfile = '/patient/profile';
  static const String addresses = '/patient/addresses';
  static const String nurseProfile = '/nurse/profile';
  static const String nurseServices = '/nurse/services';
  static const String nurseAvailability = '/nurse/availability';
  static const String nurseServiceArea = '/nurse/service-area';
  static const String catalog = '/catalog';
  static const String search = '/search';
  static const String searchBooking = '/search/book';
  static const String nursePublicProfile = '/search/nurse';
  static const String nurseEarnings = '/nurse/earnings';
  static const String welcome = '/welcome';
  static const String authCallback = '/auth-callback';
  static const String adminOverview = '/admin';
  static const String adminProviders = '/admin/providers';
  static const String adminInstitutions = '/admin/institutions';
  static const String adminTickets = '/admin/tickets';
  static const String adminBookings = '/admin/bookings';
  static const String adminPayments = '/admin/payments';
  static const String commissionRules = '/admin/commission-rules';
  static const String directory = '/institutions';
  static const String adminCatalog = '/admin/catalog';
  static const String institutionServices = '/institution/services';
  static const String institutionDepartments = '/institution/departments';
  static String searchForService(String serviceId) =>
      '/search?service=$serviceId';
  static String serviceDetail(String serviceId) => '/catalog/$serviceId';
  static const String institutionRegister = '/institution/register';
  static const String institutionProfile = '/institution/profile';
  static const String institutionBranches = '/institution/branches';
  static const String institutionTeam = '/institution/team';
  static const String institutionShifts = '/institution/shifts';
  static const String institutionRequests = '/institution/requests';
  static const String institutionBookings = '/institution/bookings';
  static const String institutionBookingAssign = '/institution/bookings/assign';
  static const String blocked = '/blocked';
  static const String unsupported = '/unsupported';
  static const String error = '/error';

  static const String patientHome = '/home/patient';
  static const String nurseHome = '/home/nurse';
  static const String agencyHome = '/home/agency';
  static const String hospitalHome = '/home/hospital';
  static const String adminHome = '/home/admin';

  static const List<String> authRoutes = <String>[
    signIn,
    signUp,
    forgotPassword,
    authCallback,
  ];

  static String homeFor(UserRole role) => switch (role) {
    UserRole.patient => patientHome,
    UserRole.nurse => nurseHome,
    UserRole.agencyStaff => agencyHome,
    UserRole.hospitalStaff => hospitalHome,
    UserRole.superAdmin => adminHome,
  };
}
