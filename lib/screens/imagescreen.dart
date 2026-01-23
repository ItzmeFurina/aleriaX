import 'package:flutter/material.dart';
import '../birds/eagle.dart';
import '../birds/falconet.dart';
import '../birds/fairybluebird.dart';
import '../birds/hawkcuckoo.dart';
import '../birds/trogon.dart';
import '../birds/wooodpecker.dart';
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
      body: SingleChildScrollView(
        child: Column(
          children: [

            /// ✅ Scrollable header like ModulesScreen
            Header(
              title: "Learn Different Birds",
              subtitle: "Identify Different Birds",
              logo: ClipOval(
                child: Image.asset(
                  'assets/cockatoo.png',
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover, // circular crop
                ),
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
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
                      childAspectRatio: 0.95,
                    ),
                    itemCount: birds.length,
                    itemBuilder: (context, index) {
                      final bird = birds[index];

                      return InkWell(
                        onTap: () {
                          switch (bird["name"]) {
                            case "Philippine Eagle Owl":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const EagleScreen()));
                              break;
                            case "Philippine falconet":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const FalconetScreen()));
                              break;
                            case "Philippine Fairy-bluebird":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const FairyBluebirdScreen()));
                              break;
                            case "Philippine hawk-cuckoo":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const HawkCuckooScreen()));
                              break;
                            case "Philippine Trogon":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const TrogonScreen()));
                              break;
                            case "Philippine pygmy woodpecker":
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const PygmyWoodpeckerScreen()));
                              break;
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFF6E0),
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
                              ClipOval(
                                child: Image.asset(
                                  bird["image"]!,
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover, // circular image
                                ),
                              ),
                              const SizedBox(height: 8),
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
          ],
        ),
      ),
    );
  }
}
