import 'package:flutter/material.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_screen.dart';
import 'rootscreen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        Widget nextScreen = const SizedBox();

        if (snapshot.connectionState == ConnectionState.waiting) {
          nextScreen = const SizedBox();
        } else {
          final user = snapshot.data;

          // ❌ No user logged in
          if (user == null) {
            nextScreen = const AuthScreen();
          }

          // Logged in BUT NOT VERIFIED → Resume verification flow
          // Do NOT delete the auth user here. Let the AuthScreen handle
          // verification and possible cancellation (which will remove drafts).
          else if (!user.emailVerified) {
            nextScreen = const AuthScreen(showSignUp: true);
          }

          // ✅ Logged in AND VERIFIED
          else {
            nextScreen = const RootScreen();
          }
        }

        return AnimatedSplashScreen(
          duration: 2000,
          splash: _splashUI(),
          nextScreen: nextScreen,
          splashIconSize: 250,
          splashTransition: SplashTransition.fadeTransition,
          pageTransitionType: PageTransitionType.rightToLeft,
          backgroundColor: Colors.white,
        );
      },
    );
  }

  Widget _splashUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset("assets/cockatoo.png", width: 100, height: 100),
        const SizedBox(height: 10),
        const Text(
          "AleriaX",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 20),
        const CircularProgressIndicator(
          color: Colors.blueAccent,
          strokeWidth: 3,
        ),
        const SizedBox(height: 15),
        const Text(
          "Loading... Please wait",
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }
}
