import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:salahly/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const useEmulator = bool.fromEnvironment('USE_EMULATOR');
  if (kDebugMode && useEmulator) {
    const host = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');
   await FirebaseAuth.instance.useAuthEmulator(host, 9099);
await FirebaseAuth.instance.setSettings(appVerificationDisabledForTesting: true);
FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);}
  runApp(const SalahlyApp());
}