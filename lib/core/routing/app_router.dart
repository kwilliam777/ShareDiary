import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/onboarding/screens/eula_screen.dart';
import '../../features/feed/screens/feed_screen.dart';
import '../../features/connection/screens/inbox_screen.dart';
import '../../features/diary/screens/diary_editor_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../widgets/main_layout.dart';

// Providers for routing
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final eulaAccepted = ref.watch(eulaAcceptedProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = authState.value?.session != null;
      final isLoggingIn = state.uri.toString() == '/auth';
      final isEula = state.uri.toString() == '/eula';

      if (!isAuth && !isLoggingIn) return '/auth';
      
      if (isAuth) {
        if (!eulaAccepted && !isEula) return '/eula';
        if (isLoggingIn || isEula && eulaAccepted) return '/';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/eula',
        builder: (context, state) => const EulaScreen(),
      ),
      // Main Application Shell
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const FeedScreen(),
          ),
          GoRoute(
            path: '/inbox',
            builder: (context, state) => const InboxScreen(),
            routes: [
              GoRoute(
                path: 'chat/:roomId',
                builder: (context, state) {
                  final roomId = state.pathParameters['roomId']!;
                  final partnerName = state.uri.queryParameters['name'] ?? 'Connection';
                  return ChatScreen(roomId: roomId, partnerName: partnerName);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/write',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const DiaryEditorScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
            ),
          ),
        ],
      ),
    ],
  );
});
