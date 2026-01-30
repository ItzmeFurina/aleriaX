import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Add or update user
  Future<void> addUser(String uid, Map<String, dynamic> userInfo) async {
    await firestore.collection('users').doc(uid).set(userInfo, SetOptions(merge: true));
  }

  /// Get user document
  Future<DocumentSnapshot> getUser(String uid) async {
    return await firestore.collection('users').doc(uid).get();
  }
}
