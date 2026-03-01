import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:pastoral/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:pastoral/features/auth/presentation/screens/login_screen.dart';
import 'package:pastoral/features/auth/presentation/screens/registration_screen.dart';
import 'package:pastoral/features/livestock/presentation/screens/dashboard_screen.dart';
import 'package:pastoral/features/livestock/presentation/screens/livestock_tracker_screen.dart';
import 'package:pastoral/features/market/presentation/screens/market_feed_screen.dart';
import 'package:pastoral/features/delivery/presentation/screens/order_tracking_screen.dart';
import 'package:pastoral/features/messaging/presentation/screens/messaging_screens.dart';
import 'package:pastoral/features/vets/presentation/screens/vet_consultation_screen.dart';
import 'package:pastoral/features/vets/presentation/screens/vet_dashboard_screen.dart';
import 'package:pastoral/features/delivery/presentation/screens/driver_dashboard_screen.dart';
import 'package:pastoral/features/profile/presentation/screens/profile_screen.dart';
import 'package:pastoral/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:pastoral/features/profile/presentation/screens/notification_preferences_screen.dart';
import 'package:pastoral/features/profile/presentation/screens/language_screen.dart';
import 'package:pastoral/features/profile/presentation/screens/help_support_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final isLoggedIn = Supabase.instance.client.auth.currentUser != null;
      final isOnAuthRoute =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/onboarding';
      if (!isLoggedIn && !isOnAuthRoute) return '/onboarding';
      if (isLoggedIn && isOnAuthRoute) {
        final role =
            Supabase.instance.client.auth.currentUser?.userMetadata?['role']
                as String? ??
            '';
        if (role == 'vet') return '/vet-dashboard';
        if (role == 'driver') return '/driver-dashboard';
        if (role == 'buyer') return '/market';
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegistrationScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/shell', redirect: (context, state) => '/dashboard'),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/market',
            builder: (context, state) => const MarketFeedScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrderTrackingScreen(),
          ),
          GoRoute(
            path: '/inbox',
            builder: (context, state) => const InboxScreen(),
          ),
          GoRoute(
            path: '/vet',
            builder: (context, state) => const VetConsultationScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/vet-dashboard',
            builder: (context, state) => const VetDashboardScreen(),
          ),
          GoRoute(
            path: '/driver-dashboard',
            builder: (context, state) => const DriverDashboardScreen(),
          ),
        ],
      ),
      // Routes outside shell (full-screen)
      GoRoute(
        path: '/livestock/:id/tracker',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final name = state.uri.queryParameters['name'] ?? 'Animal';
          return LivestockTrackerScreen(livestockId: id, livestockName: name);
        },
      ),
      GoRoute(
        path: '/chat/:conversationId',
        builder: (context, state) {
          final cid = state.pathParameters['conversationId']!;
          final name = state.uri.queryParameters['name'] ?? 'Chat';
          return ChatScreen(conversationId: cid, otherUserName: name);
        },
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/notifications',
        builder: (context, state) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: '/profile/language',
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: '/profile/help',
        builder: (context, state) => const HelpSupportScreen(),
      ),
    ],
  );
}

class AppShell extends StatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Base tabs for pastoralists
  static const _baseTabs = [
    _TabItem('/dashboard', Icons.dashboard_outlined, Icons.dashboard, 'Home'),
    _TabItem('/market', Icons.storefront_outlined, Icons.storefront, 'Market'),
    _TabItem(
      '/orders',
      Icons.local_shipping_outlined,
      Icons.local_shipping,
      'Orders',
    ),
    _TabItem('/inbox', Icons.chat_bubble_outline, Icons.chat_bubble, 'Inbox'),
    _TabItem(
      '/vet',
      Icons.medical_services_outlined,
      Icons.medical_services,
      'Vet',
    ),
    _TabItem('/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  // Buyer-specific tabs (Market is their home, no livestock dashboard)
  static const _buyerTabs = [
    _TabItem('/market', Icons.storefront_outlined, Icons.storefront, 'Home'),
    _TabItem(
      '/orders',
      Icons.local_shipping_outlined,
      Icons.local_shipping,
      'Orders',
    ),
    _TabItem('/inbox', Icons.chat_bubble_outline, Icons.chat_bubble, 'Inbox'),
    _TabItem(
      '/vet',
      Icons.medical_services_outlined,
      Icons.medical_services,
      'Vet',
    ),
    _TabItem('/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  // Vet-specific tabs — vet dashboard IS their home
  static const _vetTabs = [
    _TabItem(
      '/vet-dashboard',
      Icons.dashboard_outlined,
      Icons.dashboard,
      'Home',
    ),
    _TabItem('/market', Icons.storefront_outlined, Icons.storefront, 'Market'),
    _TabItem('/inbox', Icons.chat_bubble_outline, Icons.chat_bubble, 'Inbox'),
    _TabItem(
      '/vet',
      Icons.calendar_month_outlined,
      Icons.calendar_month,
      'Appointments',
    ),
    _TabItem('/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  // Driver-specific tabs — driver dashboard IS their home
  static const _driverTabs = [
    _TabItem(
      '/driver-dashboard',
      Icons.dashboard_outlined,
      Icons.dashboard,
      'Home',
    ),
    _TabItem(
      '/orders',
      Icons.local_shipping_outlined,
      Icons.local_shipping,
      'Orders',
    ),
    _TabItem('/market', Icons.storefront_outlined, Icons.storefront, 'Market'),
    _TabItem('/inbox', Icons.chat_bubble_outline, Icons.chat_bubble, 'Inbox'),
    _TabItem('/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  List<_TabItem> get _tabs {
    final role =
        Supabase.instance.client.auth.currentUser?.userMetadata?['role']
            as String? ??
        '';
    if (role == 'vet') return _vetTabs;
    if (role == 'driver') return _driverTabs;
    if (role == 'buyer') return _buyerTabs;
    return _baseTabs;
  }

  int get _selectedIndex {
    final loc = GoRouterState.of(context).matchedLocation;
    final tabs = _tabs;
    final idx = tabs.indexWhere((t) => t.path == loc);
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF2E7D32),
            unselectedItemColor: Colors.grey.shade400,
            backgroundColor: Colors.white,
            elevation: 0,
            currentIndex: _selectedIndex,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            onTap: (i) => context.go(tabs[i].path),
            items: tabs
                .map(
                  (t) => BottomNavigationBarItem(
                    icon: Icon(t.icon),
                    activeIcon: Icon(t.activeIcon),
                    label: t.label,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _TabItem(this.path, this.icon, this.activeIcon, this.label);
}
