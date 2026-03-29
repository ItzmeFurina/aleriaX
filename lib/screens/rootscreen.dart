import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';
import '../components/bottom.dart';

// Import ang mga Screens mo
import 'modulescreen.dart';
import 'videosscree.dart';
import 'imagescreen.dart';
import 'maps.dart';
import 'profile.dart';
import 'staffScreen.dart';

class RootScreen extends StatefulWidget {
  final bool isGuest;
  const RootScreen({super.key, this.isGuest = false});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int activeIndex = 0;

  // 🔥 SOLUTION: Imbes na IndexedStack, gagamit tayo ng List of Widgets
  // at tatawagin natin base sa activeIndex para mag-trigger ang FadeIn.
  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return ModulesScreen(isGuest: widget.isGuest);
      case 1:
        return VideosScreen();
      case 2:
        return BirdGalleryScreen();
      case 3:
        return MapsScreen();
      case 4:
        return ProfileScreen();
      default:
        return ModulesScreen(isGuest: widget.isGuest);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return _buildHikerScaffold();
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text("Please login again.")));

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Scaffold(body: Center(child: Text("Error loading data.")));
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final String role = userData['role'] ?? 'user';

        if (role == 'staff') {
          return const StaffDashboard(); 
        }

        return _buildHikerScaffold();
      },
    );
  }

  Widget _buildHikerScaffold() {
    return Scaffold(
      // 🔥 DITO ANG PAGBABAGO 🔥
      // Inalis ang IndexedStack at pinalitan ng Animated Switcher look
      body: FadeIn(
        key: ValueKey<int>(activeIndex), // Dito magti-trigger ang animation tuwing nagbabago ang index
        duration: const Duration(milliseconds: 400),
        child: _getScreen(activeIndex),
      ),
      bottomNavigationBar: FadeInUp(
        duration: const Duration(milliseconds: 600),
        child: BottomNav(
          key: ValueKey(context.locale.languageCode),
          activeIndex: activeIndex,
          onTap: (index) {
            setState(() {
              activeIndex = index;
            });
          },
        ),
      ),
    );
  }
}