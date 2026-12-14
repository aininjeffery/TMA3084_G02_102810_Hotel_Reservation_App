import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_gate.dart';
import 'firebase_ai_service.dart';
import 'firebase_options.dart';
import 'home_shell.dart';
import 'reservation_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: AndroidDebugProvider(),
  );

  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  runApp(
    HotelApp(
      home: AuthGate(
        auth: auth,
        signedInBuilder: (User user) => HomeShell(
          email: user.email ?? '-',
          onLogout: auth.signOut,
          reservations: FirestoreReservationRepository(
            db,
            () => auth.currentUser?.uid,
          ),
          ai: FirebaseAiService(),
        ),
      ),
    ),
  );
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: Colors.teal.shade50,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
      home: home,
    );
  }
}
