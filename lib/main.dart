import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:travel_booking_app/core/theme/app_theme.dart';
import 'package:travel_booking_app/core/routes/app_router.dart';
import 'package:travel_booking_app/core/widgets/network_state_widget.dart';
import 'package:travel_booking_app/core/services/firestore_init_service.dart';
import 'package:travel_booking_app/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
    await FirestoreInitService.initializeCollections();
    // Initialize Google Sign-In (required for google_sign_in v7+)
    await GoogleSignIn.instance.initialize();
  } catch (e) {
    debugPrint('Initialization error: $e');
  }
  runApp(const ProviderScope(child: TravelBookingApp()));
}

class TravelBookingApp extends ConsumerWidget {
  const TravelBookingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Travel Booking App',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return NetworkStateWidget(child: child!);
      },
    );
  }
}
