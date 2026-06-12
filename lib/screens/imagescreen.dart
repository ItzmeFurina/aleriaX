import 'package:aleriax/screens/BirdDetailScreen.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import '../data/birds_data.dart';

class BirdGalleryScreen extends StatefulWidget {
  const BirdGalleryScreen({super.key});

  @override
  State<BirdGalleryScreen> createState() => _BirdGalleryScreenState();
}

class _BirdGalleryScreenState extends State<BirdGalleryScreen> {
  // DENR Theme Colors
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color bgLeaf = Color(0xFFF1F8E9);

  @override
  Widget build(BuildContext context) {
    // 1. Priority Map para sa Sorting Logic
    // Mas mababang number = Mas mataas sa listahan (Uunahin ang mga endangered)
    final Map<String, int> statusPriority = {
      'critically endangered': 1,
      'endangered': 2,
      'vulnerable': 3,
      'near threatened': 4,
      'least concern': 5,
      'other wildlife species': 5,
    };

    // 2. I-sort ang listahan ng ibon base sa status priority
    final sortedBirds = List.from(kBirds)..sort((a, b) {
      final statusA = (a['status'] ?? 'least concern').toString().toLowerCase();
      final statusB = (b['status'] ?? 'least concern').toString().toLowerCase();
      
      final priorityA = statusPriority[statusA] ?? 6; 
      final priorityB = statusPriority[statusB] ?? 6;
      
      return priorityA.compareTo(priorityB);
    });

    return Scaffold(
      backgroundColor: bgLeaf,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- PREMIUM BANNER ---
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              sliver: SliverToBoxAdapter(
                child: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: _buildFeaturedCard(),
                ),
              ),
            ),

            // --- SECTION TITLE ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: FadeInLeft(
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 15,
                        decoration: BoxDecoration(
                          color: denrPrimaryGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('gallery_section_title'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // --- BIRD GRID (Gamit ang sortedBirds) ---
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final bird = sortedBirds[index];
                    return FadeInUp(
                      delay: Duration(milliseconds: index * 50),
                      child: _buildModernBirdCard(bird),
                    );
                  },
                  childCount: sortedBirds.length,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  // --- WIDGET: STATUS BADGE ---
  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    switch (status.toLowerCase()) {
      case 'critically endangered':
        badgeColor = Colors.red.shade900;
        break;
      case 'endangered':
        badgeColor = Colors.redAccent;
        break;
      case 'vulnerable':
        badgeColor = Colors.orange;
        break;
      case 'near threatened':
        badgeColor = Colors.blueGrey;
        break;
      default:
        badgeColor = denrPrimaryGreen;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // --- WIDGET: BIRD CARD ---
  Widget _buildModernBirdCard(Map<String, dynamic> bird) {
    final List<String> imageList = bird["images"] is List 
        ? List<String>.from(bird["images"]) 
        : [bird["image"].toString()];
    final String firstImage = imageList.isNotEmpty ? imageList[0] : 'assets/placeholder.jpg';
    final String status = bird["status"] ?? "Other Wildlife Species";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BirdDetailScreen(bird: bird)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.all(10),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Hero(
                      tag: bird["name"]!,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.asset(
                            firstImage,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 15,
                    right: 15,
                    child: _buildStatusBadge(status),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      bird["name"]!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: denrDarkGreen,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 12,
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(10),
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

  // --- WIDGET: TOP BANNER ---
  Widget _buildFeaturedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [denrDarkGreen, denrPrimaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: denrDarkGreen.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tr('gallery_banner_title'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                tr('gallery_banner_subtitle'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('gallery_banner_caption'),
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.egg_rounded, size: 80, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}