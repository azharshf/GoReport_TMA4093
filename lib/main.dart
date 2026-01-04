import 'package:flutter/material.dart';
import 'screens/common/splash_screen.dart';
import 'services/language_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

void main() async {
  // 1. Ensure Flutter bindings are initialized (Required for async code in main)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase (fast, non-blocking)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized');
  } catch (e) {
    print('Firebase initialization error: $e');
  }

  // 3. Load language preference (fast)
  await languageNotifier.loadLanguage();

  // 4. Start the app immediately
  runApp(const MyApp());

  // 5. Configure Firebase Database in background (non-blocking)
  _configureFirebaseDatabase();
}

// Configure Firebase Database after app starts to avoid blocking startup
void _configureFirebaseDatabase() {
  try {
    final databaseURL =
        'https://goreport-efa13-default-rtdb.asia-southeast1.firebasedatabase.app';

    final database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: databaseURL,
    );

    // These operations can be slow on first launch, so run after app starts
    database.setPersistenceEnabled(true);
    database.setLoggingEnabled(false); // Disable logging for better performance

    print('Firebase Database configured for asia-southeast1');
  } catch (e) {
    print('Database configuration error: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. Wrap MaterialApp with ValueListenableBuilder
    // This ensures the entire app knows when the language changes
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GoReport',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1E1E2C),
            ),
            useMaterial3: true,
          ),
          // 4. Pass the current language code to the splash screen if needed,
          // or just let the screens access the global 'languageNotifier'
          home: SplashScreen(),
        );
      },
    );
  }
}
