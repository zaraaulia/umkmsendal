import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';

void main() async {
  // Wajib dipanggil sebelum inisialisasi async di Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase & AuthService
  await AuthService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Swanvacation',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('Aplikasi Swanvacation')),
      ),
    );
  }
}