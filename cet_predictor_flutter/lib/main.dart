import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/firebase_config.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/app_provider.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await FirebaseConfig.initialize();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'CET College Predictor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        routes: {
          '/login':     (context) => const LoginScreen(),
          '/signup':    (context) => const SignupScreen(),
          '/dashboard': (context) => const DashboardScreen(),
        },
      ),
    );
  }
}

// âœ… StatefulWidget so we can track login state changes and clear data on logout
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});
  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _wasLoggedIn = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {

        // â”€â”€ Still initialising Firebase auth state â”€â”€
        if (!auth.isInitialized) {
          return const _BlankScreen();
        }

        // âœ… FIX LOGOUT DATA LEAK: When user logs OUT, clear all option form
        // & predictions so next user sees a completely fresh state
        if (_wasLoggedIn && !auth.isLoggedIn) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.read<AppProvider>().resetForLogout();
          });
        }
        _wasLoggedIn = auth.isLoggedIn;

        // â”€â”€ Not logged in â†’ show login â”€â”€
        if (!auth.isLoggedIn) {
          return const LoginScreen();
        }

        // â”€â”€ Logged in but profile still loading â†’ go to dashboard immediately â”€â”€
        // (profile arrives async and rebuilds via notifyListeners)
        if (auth.userProfile == null) {
          return const DashboardScreen();
        }

        // â”€â”€ Profile loaded â†’ route by onboarding status â”€â”€
        if (auth.userProfile!.onboardingComplete) {
          return const DashboardScreen();
        } else {
          return const SignupScreen();
        }
      },
    );
  }
}


// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// BLANK SCREEN â€” shown <200ms while Firebase resolves auth state.
// No icon, no spinner. User lands directly on Dashboard or Login.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _BlankScreen extends StatelessWidget {
  const _BlankScreen();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: Color(0xFF080B14));
}
