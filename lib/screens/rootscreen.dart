import 'package:flutter/material.dart';
import '../components/bottom.dart';

import 'modulescreen.dart';
import 'videosscree.dart';
import 'imagescreen.dart';
import 'quizscreen.dart';
import 'maps.dart';


class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int activeIndex = 0;

  final screens =  [
    ModulesScreen(),
    VideosScreen(),
    BirdGalleryScreen(),
    QuizTopicsScreen(),
    MapsScreen(),
    
    // ImagesScreen(),
    // QuizScreen(),
    // MapsScreen(),
  ];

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
