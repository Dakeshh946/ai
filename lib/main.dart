import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/app_state.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'screens/splash_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/parental_consent_screen.dart';
import 'screens/home_screen.dart';
import 'screens/record_screen.dart';
import 'screens/mark_splits_screen.dart';
import 'screens/result_screen.dart';
import 'screens/choose_ghost_screen.dart';
import 'screens/race_replay_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const GhostRaceApp());
}

class GhostRaceApp extends StatelessWidget {
  const GhostRaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => DatabaseService()),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: Consumer<AppState>(
        builder: (_, appState, __) {
          return MaterialApp(
            title: 'Ghost Race',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0E6E4E),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF5F7F4),
            ),
            home: const Router(),
            routes: {
              '/signin': (context) => const SignInScreen(),
              '/signup': (context) => const SignUpScreen(),
            },
          );
        },
      ),
    );
  }
}

class Router extends StatefulWidget {
  const Router({super.key});

  @override
  State<Router> createState() => _RouterState();
}

class _RouterState extends State<Router> {
  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final appState = context.watch<AppState>();

    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = snapshot.data;
        if (user == null) {
          return const SignInScreen();
        }
        // Profile may not exist yet (new sign-up)
        if (appState.user == null) {
          return const SplashScreen();
        }
        if (appState.isLocked) {
          return const ParentalConsentScreen();
        }
        return const HomeScreen();
      },
    );
  }
}
