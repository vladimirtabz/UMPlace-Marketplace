import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'ui/screens/splash_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  if (defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
  } else if (!Firebase.apps.any((app) => app.name == defaultFirebaseAppName)) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  // Initialize Google Sign-In for Mobile only. Web uses Firebase Auth directly.
  if (!kIsWeb) {
    const String webClientId =
        '6785943707-ngq0vqlr70tm4dnr2nu7re45j5f06re2.apps.googleusercontent.com';
    await GoogleSignIn.instance.initialize(
      serverClientId: webClientId,
    );
  }

  runApp(const UMPlaceApp());
}

class UMPlaceApp extends StatelessWidget {
  const UMPlaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UMPlace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data;
            final isAdmin = user?.email == AuthService.adminEmail;

            if (isAdmin) {
              return child;
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <= 500) {
                  return child;
                }
                return Container(
                  color: const Color(0xFFECEFF3),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 480),
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: child,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
      home: const SplashScreen(),
    );
  }
}
