import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rootscreen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String firstName = "USER"; 

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.isAnonymous) {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      if (userDoc.exists && mounted) {
        setState(() {
          firstName = userDoc['firstName'] ?? "USER";
        });
      }
    }
  }

  final List<WelcomePageData> pages = [
    WelcomePageData(
      title: 'Our E-learning\nPlatform',
      description: 'Our mission is to nurture the next generation of conservationists by providing the tools and knowledge needed to protect the avian treasures of Mt. Palay-Palay.',
      imagePath: 'assets/birds/mission_bird.png',
    ),
    WelcomePageData(
      title: 'Learn Anywhere',
      description: 'Access our complete bird education content from any device, anytime, anywhere. Your learning journey has no limits.',
      imagePath: 'assets/birds/learn_bird.png',
    ),
    WelcomePageData(
      title: 'Master Bird Identification',
      description: 'Interactive lessons, quizzes, and maps to help you become an expert in bird identification and observation.',
      imagePath: 'assets/birds/master_bird.png',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9), 
      body: SafeArea(
        child: Column(
          children: [
            // 1. HEADER (Top Section) - Naka-wrap para iwas overflow ang pangalan
            Padding(
              padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "Welcome, $firstName",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ),
            ),

            // 2. CENTER CONTENT - Dito nangyayari ang overflow kaya ginamitan ng LayoutBuilder
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return _buildPageContent(pages[index]);
                },
              ),
            ),

            // 3. FOOTER (Bottom Section)
            Padding(
              padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: pages.length,
                    effect: const ExpandingDotsEffect(
                      dotHeight: 8,
                      dotWidth: 8,
                      activeDotColor: Color(0xFF1B5E20),
                      dotColor: Colors.black12,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _handleNext(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == pages.length - 1 ? "GET STARTED" : "NEXT",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.keyboard_double_arrow_right, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNext() async {
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({'hasSeenWelcome': true});
      }
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const RootScreen()));
      }
    }
  }

  // FIXED LAYOUT TO PREVENT OVERFLOW
  Widget _buildPageContent(WelcomePageData page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          // Binibigyan nito ng option na mag-scroll kung maliit ang phone (iwas yellow lines)
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Image.asset(
                    page.imagePath,
                    height: 220, // Bahagyang binawasan ang height para mas safe sa maliit na screen
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      page.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28, // Inadjust para mag-fit
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 45),
                    child: Text(
                      page.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class WelcomePageData {
  final String title;
  final String description;
  final String imagePath;
  WelcomePageData({required this.title, required this.description, required this.imagePath});
}