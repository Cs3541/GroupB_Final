import 'package:flutter/material.dart';
import 'package:groupb_final/firebase_options.dart';
import 'dart:async';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'views/main_navigation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await GoogleSignIn.instance.initialize();

  runApp(const FinalApp());
}

class FinalApp extends StatelessWidget {
  const FinalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'B Team Final',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(),

    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.of(
        context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => const MainNavigationScreen())); //Launches bottom nav app
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,        
          children: [
              Text(
                'Loading the B Team Final',
                style: TextStyle(
                  fontSize: 24, 
                  color: Colors.white,
                  fontWeight: FontWeight.bold
                ),
              ),
              LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.white,
              size: 50,
              ),
            ],
      ),
      ),
    );
  }
}