import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/services/firebase_notification_service.dart';
import 'core/services/seed_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Run heavy initializations in the background so they don't block runApp().
  // This completely eliminates the delay between the native splash and the Flutter splash.
  _initializeAppAsync();

  runApp(const ProviderScope(child: LuxeApp()));
}

Future<void> _initializeAppAsync() async {
  // Request notification permissions and initialize FCM
  final notificationService = FirebaseNotificationService();
  await notificationService.requestPermissions();
  // Get token for debugging/sending targeted messages (debug only)
  if (kDebugMode) {
    final token = await notificationService.getFcmToken();
    debugPrint('FCM Token: $token');
  }

  // Seed the database only once per app install
  await _seedIfNeeded();
}

Future<void> _seedIfNeeded() async {
  final prefs = await SharedPreferences.getInstance();
  const seedKey = 'db_seeded_v1'; // Change key to force re-seed

  if (prefs.getBool(seedKey) == true) {
    debugPrint('✅ Seed already done, skipping (Local Check).');
    return;
  }

  await SeedService().seedDatabase();
  await prefs.setBool(seedKey, true);
  debugPrint('✅ Database seeded flag saved locally.');
}

class LuxeApp extends ConsumerWidget {
  const LuxeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Luxe',
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
