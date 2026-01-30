import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/rootscreen.dart';

class AuthMethods {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      // 1. Loading UI
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF006400))),
      );

      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleAccount = await googleSignIn.signIn();

      if (googleAccount == null) {
        if (context.mounted) Navigator.pop(context);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleAccount.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      // 2. Firebase Auth
      UserCredential result = await auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // 3. FETCH & PREPARE DATA (The "Data-Ready" part)
        // Imbes na mag-wait ng matagal, kukunin natin ang doc
        DocumentSnapshot userDoc = await firestore.collection('users').doc(user.uid).get();

        if (!userDoc.exists) {
          // New User: Create with default values
          await firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? "No Name",
            'email': user.email ?? "",
            'photoURL': user.photoURL ?? "",
            'points': 0,
            'progress': [],
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          // Existing User: Update last login only, keep points/progress intact
          await firestore.collection('users').doc(user.uid).update({
            'lastLogin': FieldValue.serverTimestamp(),
          });
        }

        // 4. NAVIGATE (User is now fully synced)
        if (context.mounted) {
          Navigator.pop(context); // Close spinner
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RootScreen()),
          );
        }
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      debugPrint("Login Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> logout(BuildContext context) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    await auth.signOut();
    if (await googleSignIn.isSignedIn()) await googleSignIn.disconnect();
    await googleSignIn.signOut();

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen(isGuest: true)),
      );
    }
  }
}