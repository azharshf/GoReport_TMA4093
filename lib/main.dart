import 'package:flutter/material.dart';
import 'screens/common/splash_screen.dart';
import 'services/language_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

void main() async {
  // 1. Ensure Flutter bindings are initialized (Required for async code in main)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase only if not already initialized
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 3. CRITICAL: Explicitly set the correct database URL for asia-southeast1 region
    final databaseURL =
        'https://goreport-efa13-default-rtdb.asia-southeast1.firebasedatabase.app';
    print('Setting Firebase Database URL to: $databaseURL');

    // Get the database instance with the correct URL
    final database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: databaseURL,
    );

    // Configure database for mobile
    database.setPersistenceEnabled(true);
    database.setLoggingEnabled(true);

    print('Firebase Database configured successfully for asia-southeast1');
  } catch (e) {
    print('Firebase initialization error: $e');
  }

  // 4. Load the saved language preference from phone storage
  await languageNotifier.loadLanguage();

  runApp(const MyApp());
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
