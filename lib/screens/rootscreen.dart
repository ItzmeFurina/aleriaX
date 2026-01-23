import 'package:flutter/material.dart';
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

  late final List<Widget> screens;

@override
void initState() {
  super.initState();

  screens = [
    ModulesScreen(isGuest: widget.isGuest),
    VideosScreen(),
    BirdGalleryScreen(),
    MapsScreen(),
    ProfileScreen(),
  ];
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: activeIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNav(
        activeIndex: activeIndex,
        onTap: (index) {
          setState(() {
            activeIndex = index;
          });
        },
      ),
    );
  }
}
