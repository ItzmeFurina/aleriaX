import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart'; // Import ito
import '../components/bottom.dart';

import 'modulescreen.dart';
import 'videosscree.dart';
import 'imagescreen.dart';
import 'maps.dart';
import 'profile.dart';

class RootScreen extends StatefulWidget {
  final bool isGuest;

  const RootScreen({super.key, this.isGuest = false});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int activeIndex = 0;

  // Gagawin nating function ito para ma-trigger ang animation tuwing nag-swiswitch
  Widget _buildAnimatedScreen(Widget screen, int index) {
    return Visibility(
      visible: activeIndex == index,
      child: FadeIn(
        duration: const Duration(milliseconds: 400),
        // Ginagamit ang manualTrigger o Key para mag-restart ang animation 
        // tuwing binabalikan ang tab
        key: ValueKey('tab_$index'), 
        child: screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // List ng screens na nakabalot sa animations
    final List<Widget> animatedScreens = [
      _buildAnimatedScreen(ModulesScreen(isGuest: widget.isGuest), 0),
      _buildAnimatedScreen(VideosScreen(), 1),
      _buildAnimatedScreen(BirdGalleryScreen(), 2),
      _buildAnimatedScreen(MapsScreen(), 3),
      _buildAnimatedScreen(ProfileScreen(), 4),
    ];

    return Scaffold(
      body: IndexedStack(
        index: activeIndex,
        children: animatedScreens,
      ),
      bottomNavigationBar: FadeInUp( // pati bottom nav pwede nating i-animate sa start!
        duration: const Duration(milliseconds: 600),
        child: BottomNav(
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