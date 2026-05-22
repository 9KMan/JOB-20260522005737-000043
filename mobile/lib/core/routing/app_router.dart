import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/discovery/presentation/pages/expert_list_page.dart';
import '../../features/discovery/presentation/pages/expert_detail_page.dart';
import '../../features/discovery/presentation/pages/random_match_page.dart';
import '../../features/call/presentation/pages/call_screen.dart';
import '../../features/call/presentation/pages/incoming_call_page.dart';
import '../../features/call/presentation/pages/outgoing_call_page.dart';
import '../../features/wallet/presentation/pages/wallet_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/reviews/presentation/pages/review_page.dart';
import '../../shared/widgets/main_scaffold.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      // Add auth redirect logic here
      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/otp-verification',
        builder: (context, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          final verificationId = state.uri.queryParameters['verificationId'] ?? '';
          return OtpVerificationPage(phone: phone, verificationId: verificationId);
        },
      ),

      // Main app shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/experts',
            builder: (context, state) => const ExpertListPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ExpertDetailPage(expertId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/match',
            builder: (context, state) => const RandomMatchPage(),
          ),
          GoRoute(
            path: '/wallet',
            builder: (context, state) => const WalletPage(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      // Call routes (outside shell)
      GoRoute(
        path: '/call/:roomId',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId']!;
          final expertId = state.uri.queryParameters['expertId'] ?? '';
          final isIncoming = state.uri.queryParameters['incoming'] == 'true';
          return CallScreen(
            roomId: roomId,
            expertId: expertId,
            isIncoming: isIncoming,
          );
        },
      ),
      GoRoute(
        path: '/incoming-call',
        builder: (context, state) {
          final roomId = state.uri.queryParameters['roomId'] ?? '';
          final callerId = state.uri.queryParameters['callerId'] ?? '';
          final callerName = state.uri.queryParameters['callerName'] ?? 'Unknown';
          return IncomingCallPage(roomId: roomId, callerId: callerId, callerName: callerName);
        },
      ),
      GoRoute(
        path: '/outgoing-call',
        builder: (context, state) {
          final expertId = state.uri.queryParameters['expertId'] ?? '';
          final expertName = state.uri.queryParameters['expertName'] ?? 'Expert';
          return OutgoingCallPage(expertId: expertId, expertName: expertName);
        },
      ),

      // Review route
      GoRoute(
        path: '/review/:callId',
        builder: (context, state) {
          final callId = state.pathParameters['callId']!;
          final expertId = state.uri.queryParameters['expertId'] ?? '';
          final expertName = state.uri.queryParameters['expertName'] ?? 'Expert';
          return ReviewPage(
            callId: callId,
            expertId: expertId,
            expertName: expertName,
          );
        },
      ),
    ],
  );
}