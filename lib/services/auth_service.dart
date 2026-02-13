import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// 🔐 AuthService - Centralized authentication business logic
/// Separates auth operations from UI, making code more testable and maintainable
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ Check internet connection
  Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // ✅ Resend verification email
  Future<void> resendVerificationEmail({
    required String email,
    required String password,
  }) async {
    User? user = _auth.currentUser;

    if (user == null) {
      if (email.isEmpty || password.isEmpty) {
        throw Exception("Unable to resend verification. Please re-open Sign Up.");
      }
      try {
        await _auth.signInWithEmailAndPassword(email: email, password: password);
        user = _auth.currentUser;
      } on FirebaseAuthException catch (e) {
        throw Exception(e.message ?? "Unable to sign in to resend verification.");
      } catch (e) {
        throw Exception("Unable to sign in to resend verification.");
      }
    }

    try {
      await user!.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      String msg = e.message ?? 'Failed to resend verification email.';
      if (e.code == 'too-many-requests') msg = 'Too many requests. Try again later.';
      if (e.code == 'network-request-failed') msg = 'Network error. Check your connection.';
      throw Exception(msg);
    } catch (e) {
      throw Exception("Failed to resend email: ${e.toString()}");
    }
  }

  // ✅ Check if email is verified
  Future<bool> checkEmailVerified() async {
    User? user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    return user.emailVerified;
  }

  // ✅ Complete verification - update Firestore
  Future<void> completeVerification({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    User? user = _auth.currentUser;
    if (user == null) throw Exception('No user signed in');

    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        'username': username,
        'firstName': firstName,
        'lastName': lastName,
        'fullName': '$firstName $lastName',
        'email': email,
        'role': 'user', // 🔹 Idinagdag: Default role para sa bagong verified user
        'photoURL': '',
        'provider': 'email',
        'points': 0,
        'progress': [],
        'claimedAchievements': [],
        'hasSeenWelcome': false,
        'createdAt': FieldValue.serverTimestamp(),
        'verified': true,
        'lastLogin': FieldValue.serverTimestamp(),
        'lastClaimDate': null, // 🔹 For daily streak
      });
    } else {
      await docRef.update({
        'verified': true,
        'lastLogin': FieldValue.serverTimestamp(),
        'email': user.email ?? snapshot.data()?['email'] ?? '',
        'username': snapshot.data()?['username'] ?? username,
      });
    }
  }

  // ✅ Cancel registration - delete unverified user
  Future<void> cancelRegistration() async {
    User? user = _auth.currentUser;

    if (user != null && !user.emailVerified) {
      try {
        await _firestore.collection('users').doc(user.uid).delete();
        await user.delete();
      } catch (e) {
        await _auth.signOut();
      }
    }

    await _auth.signOut();
  }

  // ✅ Login with email/username and password
  Future<void> login({
    required String input,
    required String password,
  }) async {
    String emailToUse = input;

    if (!input.contains('@')) {
      final userSnap = await _firestore
          .collection('users')
          .where('username', isEqualTo: input)
          .limit(1)
          .get();

      if (userSnap.docs.isEmpty) throw Exception('User not found');
      emailToUse = userSnap.docs.first['email'];
    }

    UserCredential cred = await _auth.signInWithEmailAndPassword(
      email: emailToUse,
      password: password,
    );

    if (!cred.user!.emailVerified) {
      throw Exception('Please verify your email first.');
    }

    await _firestore.collection('users').doc(cred.user!.uid).update({
      'lastLogin': FieldValue.serverTimestamp(),
    });
  }

  // ✅ Register new user
  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final nameCheck = await _firestore
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();
    if (nameCheck.docs.isNotEmpty) throw Exception('Username is already taken');

    final emailCheck = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (emailCheck.docs.isNotEmpty) throw Exception('Email is already in use');

    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await cred.user!.sendEmailVerification();

    await _firestore.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName',
      'email': email,
      'role': 'user', // 🔹 Idinagdag: Default role kapag gumawa ng account
      'photoURL': '',
      'provider': 'email',
      'points': 0,
      'progress': [],
      'claimedAchievements': [],
      'hasSeenWelcome': false,
      'createdAt': FieldValue.serverTimestamp(),
      'verified': false,
      'lastClaimDate': null, // 🔹 Daily streak
    });
  }

  // ✅ Claim daily reward
  Future<int> claimDailyReward(String uid) async {
    final docRef = _firestore.collection('users').doc(uid);
    final snapshot = await docRef.get();
    if (!snapshot.exists) throw Exception('User not found');

    final data = snapshot.data()!;
    Timestamp? lastClaimTimestamp = data['lastClaimDate'];
    DateTime today = DateTime.now();
    DateTime lastClaimDate = lastClaimTimestamp?.toDate() ?? today.subtract(const Duration(days: 2));

    int dayDiff = today.difference(
      DateTime(lastClaimDate.year, lastClaimDate.month, lastClaimDate.day)
    ).inDays;

    if (dayDiff >= 1) {
      int currentPoints = data['points'] ?? 0;
      int reward = 10; // daily points
      await docRef.update({
        'points': currentPoints + reward,
        'lastClaimDate': Timestamp.fromDate(today),
      });
      return reward;
    } else {
      throw Exception('Already claimed today!');
    }
  }

  // ✅ Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ✅ Get current user
  User? getCurrentUser() => _auth.currentUser;

  // ✅ Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }
}