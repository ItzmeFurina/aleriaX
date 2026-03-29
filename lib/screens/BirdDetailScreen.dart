import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:animate_do/animate_do.dart'; // Ginamit natin ito!
import 'package:easy_localization/easy_localization.dart';

class BirdDetailScreen extends StatefulWidget {
  final Map<String, dynamic> bird;
  const BirdDetailScreen({super.key, required this.bird});

  @override
  State<BirdDetailScreen> createState() => _BirdDetailScreenState();
}

class _BirdDetailScreenState extends State<BirdDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isPlaying = false;

  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color accentSage = Color(0xFFE8F5E9);
  static const Color learningGold = Color(0xFFFBC02D);

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bird;
    final List<String> imageList = b["images"] is List 
        ? List<String>.from(b["images"]) 
        : (b["image"] != null ? [b["image"].toString()] : []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
        }),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- HEADER: IMAGE SLIDER (ORIGINAL LOGIC) ---
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.45,
              pinned: true,
              stretch: true,
              elevation: 0,
              backgroundColor: Colors.black, 
              leading: _buildCircleBackButton(),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: Colors.black),
                    PageView.builder(
                      controller: _pageController,
                      itemCount: imageList.length,
                      onPageChanged: (index) => setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        return Center(
                          child: Image.asset(
                            imageList[index], 
                            fit: BoxFit.contain, 
                            width: double.infinity,
                          ),
                        );
                      },
                    ),
                    if (imageList.length > 1)
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: FadeInUp(child: _buildDots(imageList.length)),
                      ),
                  ],
                ),
              ),
            ),

            // --- MODERN CONTENT SECTION WITH ANIMATIONS ---
            SliverToBoxAdapter(
              child: Container(
                transform: Matrix4.translationValues(0, -30, 0), 
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    _buildHandle(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Animated Title Section
                          FadeInLeft(
                            duration: const Duration(milliseconds: 600),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b["name"]?.toUpperCase() ?? tr('unknown_bird'),
                                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: denrDarkGreen),
                                      ),
                                      Text(
                                        b["scientific"] ?? "",
                                        style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                                ZoomIn(child: _buildAudioButton(b["sound"])),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          FadeInLeft(
                            delay: const Duration(milliseconds: 200),
                            child: _buildStatusChip(tr((b["status"] ?? "unknown").toString().toLowerCase())),
                          ),
                          
                          const SizedBox(height: 30),
                          
                          // Quick Facts Grid with Staggered Animation
                          FadeInUp(
                            delay: const Duration(milliseconds: 300),
                            child: Row(
                              children: [
                                Expanded(child: _factBox(tr('family'), b["family"] ?? "N/A", Icons.account_tree)),
                                const SizedBox(width: 12),
                                Expanded(child: _factBox(tr('order'), "Psittaciformes", Icons.auto_awesome_motion)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 35),

                          // Sections with FadeInUp
                          _animatedInfoSection(1, tr('story_origin'), b["about"], Icons.auto_stories),
                          _animatedInfoSection(2, tr('natural_habitat'), b["habitat"], Icons.landscape),
                          _animatedInfoSection(3, tr('physical_characteristics'), b["description"], Icons.visibility),
                          if (b.containsKey("cultural"))
                            _animatedInfoSection(4, tr('cultural_significance'), b["cultural"], Icons.auto_stories),
                          
                          // Behavior & Diet Highlight Card
                          if (b.containsKey("behavior") || b.containsKey("diet"))
                            FadeInUp(
                              delay: const Duration(milliseconds: 800),
                              child: _buildHighlightCard(b),
                            ),

                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER PARA SA ANIMATED SECTIONS ---
  Widget _animatedInfoSection(int index, String title, String? content, IconData icon) {
    return FadeInUp(
      delay: Duration(milliseconds: 400 + (index * 100)),
      child: _infoSection(title, content, icon),
    );
  }

  // --- REFINED WIDGET HELPERS ---

  Widget _buildCircleBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FadeInDown(
        child: CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDots(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentPage == index ? 24 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index ? Colors.white : Colors.white54,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: accentSage,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: denrPrimaryGreen.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_user, size: 16, color: denrPrimaryGreen),
          const SizedBox(width: 8),
          Text(status.toUpperCase(),
            style: const TextStyle(color: denrPrimaryGreen, fontWeight: FontWeight.w800, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      height: 5, width: 50,
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildAudioButton(String? soundPath) {
    return GestureDetector(
      onTap: () async {
        if (_isPlaying) {
          await _audioPlayer.stop();
        } else if (soundPath != null) {
          try {
            await _audioPlayer.play(AssetSource(soundPath));
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sound_file_missing'))));
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [denrPrimaryGreen, denrDarkGreen]),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: denrPrimaryGreen.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))]
        ),
        child: Icon(_isPlaying ? Icons.pause : Icons.volume_up, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _infoSection(String title, String? content, IconData icon) {
    if (content == null || content.isEmpty) return const SizedBox.shrink();
    final display = tr(content);
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: denrPrimaryGreen),
              const SizedBox(width: 12),
              Text(title.toUpperCase(), 
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: denrDarkGreen, letterSpacing: 1.0)),
            ],
          ),
          const SizedBox(height: 12),
          Text(display,
            style: TextStyle(fontSize: 16, height: 1.7, color: Colors.blueGrey[900]),
            textAlign: TextAlign.justify),
        ],
      ),
    );
  }

  Widget _buildHighlightCard(Map<String, dynamic> b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: denrDarkGreen,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: denrDarkGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.containsKey("behavior")) ...[
            Row(
              children: [
                const Icon(Icons.tips_and_updates, color: learningGold, size: 20),
                const SizedBox(width: 10),
                Text(tr('behavior'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(tr(b["behavior"] ?? ""), style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5)),
          ],
          if (b.containsKey("diet")) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.restaurant, color: learningGold, size: 20),
                const SizedBox(width: 10),
                Text(tr('diet'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(tr(b["diet"] ?? ""), style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5)),
          ],
        ],
      ),
    );
  }

  Widget _factBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: denrPrimaryGreen, size: 22),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: denrDarkGreen, fontSize: 14)),
        ],
      ),
    );
  }
}