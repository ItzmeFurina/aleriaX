import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/rootscreen.dart';

class AuthMethods {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> signInWithGoogle(BuildContext context) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();

    try {
      // 1. CLEAR PREVIOUS SESSION (The Fix for channel-error)
      // Sinisiguro nito na laging "fresh" ang request sa Google.
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }

      // 2. SHOW LOADING
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF006400)),
        ),
      );

      // 3. GOOGLE SIGN IN
      final GoogleSignInAccount? googleAccount = await googleSignIn.signIn();

      if (googleAccount == null) {
        if (context.mounted) Navigator.pop(context); // Close loading
        return;
      }

      debugPrint("⏱️ [1] Account selected: ${googleAccount.email}");

      final GoogleSignInAuthentication googleAuth = await googleAccount.authentication;
      debugPrint("⏱️ [2] Got authentication tokens");
      
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      debugPrint("⏱️ [3] Created Firebase credential");

      // 4. FIREBASE AUTH
      UserCredential result = await auth.signInWithCredential(credential);
      debugPrint("⏱️ [4] Firebase sign-in complete");
      
      User? user = result.user;

      if (user != null && context.mounted) {
        debugPrint("⏱️ [5] User authenticated: ${user.uid}");
        
        // 5. BILIS TRICK: NAVIGATE AGAD!
        // Huwag nang hintayin matapos ang Firestore update bago pumasok sa app.
        Navigator.pop(context); // Close loading
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RootScreen()),
        );

        debugPrint("⏱️ [6] Navigation complete");

        // 6. BACKGROUND UPDATE (Hindi na naka-await para hindi block ang UI)
        _updateUserFirestore(user);
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context); // Close loading
      debugPrint("Login Error: $e");
      
      String message;
      final errStr = e.toString();
      
      if (errStr.contains('10:') || errStr.contains('DEVELOPER_ERROR') || errStr.contains('ApiException')) {
        message = 'Google Sign-In OAuth misconfigured. Check Firebase Console for SHA-1/sha-256 fingerprints.';
      } else if (errStr.contains('sign_in_canceled') || errStr.contains('12501')) {
        message = 'Sign-in cancelled by user.';
      } else {
        message = 'Google Sign-In failed: $errStr';
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper method para sa Firestore (Background process)
  Future<void> _updateUserFirestore(User user) async {
    try {
      final docRef = firestore.collection('users').doc(user.uid);
      final userDoc = await docRef.get();

      if (!userDoc.exists) {
        await docRef.set({
          'uid': user.uid,
          'name': user.displayName ?? "No Name",
          'email': user.email ?? "",
          'photoURL': user.photoURL ?? "",
          'provider': 'google',
          'points': 0,
          'progress': [],
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
        debugPrint("✅ New Google user created in Firestore");
      } else {
        await docRef.update({
          'lastLogin': FieldValue.serverTimestamp(),
        });
        debugPrint("✅ Existing Google user updated");
      }
    } catch (e) {
      debugPrint("❌ Firestore background update error: $e");
    }
  }

  Future<void> logout(BuildContext context) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    try {
      // Sign out from both services
      await auth.signOut();
      await googleSignIn.signOut();

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RootScreen(isGuest: true)),
        );
      }
    } catch (e) {
      debugPrint("Logout Error: $e");
    }
  }
}