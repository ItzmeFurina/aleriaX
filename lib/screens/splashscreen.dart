import 'package:aleriax/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'rootscreen.dart';




class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      duration: 2000,
      splash: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo image
          Image.asset(
            "assets/cockatoo.png",
            width: 100,
            height: 100,
          ),

          SizedBox(height: 10),

          // App name
          Text(
            "AleriaX",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          SizedBox(height: 20),

          // Loading spinner
          CircularProgressIndicator(
            color: Colors.blueAccent,
            strokeWidth: 3,
          ),

          SizedBox(height: 15),

          // ⭐ ADD THIS MESSAGE ⭐
          Text(
            "Loading... Please wait",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
      nextScreen: LogIn(),
      splashIconSize: 250,
      splashTransition: SplashTransition.fadeTransition,
      pageTransitionType: PageTransitionType.rightToLeft,
      backgroundColor: Colors.white,
    );
  }
}
