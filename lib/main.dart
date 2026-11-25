import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'constants/colors.dart';
import 'services/notification_service.dart';
import 'splash_screen.dart'; // Importa a Splash Screen corretamente

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.initialize();

  runApp(const ReAgeApp());
}

class ReAgeApp extends StatelessWidget {
  const ReAgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReAge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryYellow,
        scaffoldBackgroundColor: AppColors.backgroundCream,
        fontFamily: 'Times New Roman',
      ),
      home: const SplashScreen(), // Inicia na Splash Screen
    );
  }
}
