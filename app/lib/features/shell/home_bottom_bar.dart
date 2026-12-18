import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../data/models/user_role.dart';
import '../../l10n/generated/app_localizations.dart';

/// مسار الرئيسية حسب دور الحساب — يستخدمه الشريط السفلي في كل الشاشات.
String homeRouteForRole(UserRole? role) => switch (role) {
  UserRole.patient => Routes.patientHome,
  UserRole.nurse => Routes.nurseHome,
  UserRole.agencyStaff => Routes.agencyHome,
  UserRole.hospitalStaff => Routes.hospitalHome,
  UserRole.superAdmin => Routes.adminHome,
  null => Routes.patientHome,
};

/// شريط التنقل السفلي الموحّد: أربع تابات بأيقونة ونص.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({
    required this.index,
    required this.homeRoute,
    super.key,
  });

  /// 0 الرئيسية، 1 حجوزاتي، 2 البحث، 3 حسابي.
  final int index;
  final String homeRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NavigationBar(
      selectedIndex: index,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (value) {
        switch (value) {
          case 0:
            context.go(homeRoute);
          case 1:
            context.go(Routes.bookings);
          case 2:
            context.go(Routes.search);
          case 3:
            context.go(Routes.profile);
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: l10n.navHome,
        ),
        NavigationDestination(
          icon: const Icon(Icons.event_note_outlined),
          selectedIcon: const Icon(Icons.event_note_rounded),
          label: l10n.bookingsTitle,
        ),
        NavigationDestination(
          icon: const Icon(Icons.search_outlined),
          selectedIcon: const Icon(Icons.search_rounded),
          label: l10n.searchTitle,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline_rounded),
          selectedIcon: const Icon(Icons.person_rounded),
          label: l10n.profileTitle,
        ),
      ],
    );
  }
}
