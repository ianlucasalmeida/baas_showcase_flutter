import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

// Importando as telas
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/home/home_screen.dart';
import '../features/demos/1_firestore_realtime_screen.dart';
import '../features/demos/2_supabase_sql_screen.dart';
import '../features/demos/3_supabase_storage_screen.dart';
import '../features/demos/4_custom_api_screen.dart';
import '../features/demos/5_firestore_offline_screen.dart';
// ------------------------------------
// IMPORTAÇÃO DA NOVA TELA (DEMO 6)
import '../features/demos/6_supabase_todo_rls_screen.dart';
// ------------------------------------

class AppRouter {
  static final GoRouter router = GoRouter(
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    initialLocation: '/login',
    redirect: (BuildContext context, GoRouterState state) {
      final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
      final bool isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          // Rotas filhas para as demos
          GoRoute(
            path: 'demo-firestore-realtime',
            builder: (context, state) => const FirestoreRealtimeScreen(),
          ),
          GoRoute(
            path: 'demo-supabase-sql',
            builder: (context, state) => const SupabaseSqlScreen(),
          ),
          GoRoute(
            path: 'demo-supabase-storage',
            builder: (context, state) => const SupabaseStorageScreen(),
          ),
          GoRoute(
            path: 'demo-custom-api',
            builder: (context, state) => const CustomApiScreen(),
          ),
          GoRoute(
            path: 'demo-firestore-offline',
            builder: (context, state) => const FirestoreOfflineScreen(),
          ),
          // ------------------------------------
          // REGISTRO DA NOVA ROTA (DEMO 6)
          GoRoute(
            path: 'demo-supabase-todo-rls',
            builder: (context, state) => const SupabaseTodoRLSScreen(),
          ),
          // ------------------------------------
        ],
      ),
    ],
  );
}

// Classe helper (sem alterações)
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.asBroadcastStream().listen((_) => notifyListeners());
  }
}
