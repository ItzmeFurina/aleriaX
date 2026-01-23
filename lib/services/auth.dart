
import '../screens/modulescreen.dart';
import 'database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthMethods {
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Get current logged-in user
  Future<User?> getCurrentUser() async {
    return auth.currentUser;
  }

  // Google Sign-In
  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();

      if (googleSignInAccount == null) return; // user cancelled

      final GoogleSignInAuthentication googleAuth = await googleSignInAccount.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      UserCredential result = await auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // Save user info to database
        Map<String, dynamic> userInfoMap = {
          "email": user.email,
          "name": user.displayName,
          "imgUrl": user.photoURL,
          "id": user.uid
        };

        await DatabaseMethods().addUser(user.uid, userInfoMap);

        // Navigate to Home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ModulesScreen()),
        );
      }
    } catch (e) {
      print("Google Sign-In Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("Google Sign-In Failed", style: TextStyle(fontSize: 18)),
        ),
      );
    }
  }
}
