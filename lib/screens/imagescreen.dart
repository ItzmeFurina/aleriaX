import 'package:flutter/material.dart';
import 'birds/eagle.dart';
import 'birds/falconet.dart';
import 'birds/fairybluebird.dart';
import 'birds/hawkcuckoo.dart';
import 'birds/trogon.dart';
import 'birds/wooodpecker.dart';
import '../components/header.dart';

class BirdGalleryScreen extends StatelessWidget {
  const BirdGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final birds = [
      {"name": "Philippine Eagle Owl", "image": "assets/birds/eagle.png"},
      {"name": "Philippine falconet", "image": "assets/birds/philippinefalconet.webp"},
      {"name": "Philippine Fairy-bluebird", "image": "assets/birds/Fairy-bluebird.jpg"},
      {"name": "Philippine hawk-cuckoo", "image": "assets/birds/hawk-cuckoo.webp"},
      {"name": "Philippine Trogon", "image": "assets/birds/Trogon.jpg"},
      {"name": "Philippine pygmy woodpecker", "image": "assets/birds/woodpecker.jpg"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F3),
      appBar:  PreferredSize(
        preferredSize: Size.fromHeight(105.0),
        child: Header(
          title: "Learn Different Birds",
          subtitle: "Identify Different Birds",
           logo: Image.asset(
      'assets/cockatoo.png', // your logo path here
      height: 40, // adjust size as needed
    ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Section Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Birds Gallery",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2d7a4f),
                        ),
                      ),
                      SizedBox(height: 4 , width: 500,),
                      Text(
                        "Explore bird species",
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Bird Grid
                GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95, // smaller boxes
                  ),
                  itemCount: birds.length,
                  itemBuilder: (context, index) {
                    final bird = birds[index];

                    return InkWell(
                      onTap: () {
                        if (bird["name"] == "Philippine Eagle Owl") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EagleScreen(),
                            ),
                          );
                        } else if (bird["name"] == "Philippine falconet") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FalconetScreen(),
                            ),
                          );
                        }
                        else if (bird["name"] == "Philippine Fairy-bluebird") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FairyBluebirdScreen(),
                            ),
                          );
                        }
                        else if (bird["name"] == "Philippine hawk-cuckoo") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HawkCuckooScreen(),
                            ),
                          );
                        }
                        else if (bird["name"] == "Philippine Trogon") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TrogonScreen(),
                            ),
                          );
                        }
                        else if (bird["name"] == "Philippine pygmy woodpecker") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PygmyWoodpeckerScreen(),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFDFF6E0), // slightly darker green
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.green.shade200, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.05),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(bird["image"]!, height: 80), // smaller image
                            const SizedBox(height: 8), // smaller spacing
                            Text(
                              bird["name"]!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
