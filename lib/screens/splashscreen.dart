import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    
    try {
      User? user = FirebaseAuth.instance.currentUser;
      
      if (!mounted) return;
      
      if (user == null) {
        // Not logged in → Auth Screen
        Navigator.pushReplacementNamed(context, '/authScreen');
        return;
      }

      // If user exists but hasn't verified email, send them to auth screen
      // so the verification UI (in AuthScreen) can resume the flow.
      if (!user.emailVerified) {
        Navigator.pushReplacementNamed(context, '/authScreen');
        return;
      }

      // Logged in and verified → Check Firestore for welcome state
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (!userDoc.exists) {
        // Document doesn't exist, go to welcome
        Navigator.pushReplacementNamed(context, '/welcome');
      } else {
        bool hasSeenWelcome = userDoc['hasSeenWelcome'] ?? false;

        if (hasSeenWelcome) {
          Navigator.pushReplacementNamed(context, '/root');
        } else {
          Navigator.pushReplacementNamed(context, '/welcome');
        }
      }
    } catch (e) {
      print('Navigation error: $e');
      if (!mounted) return;
      // Fallback to auth screen on error
      Navigator.pushReplacementNamed(context, '/authScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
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
        ),
      ),
    );
  }
}
