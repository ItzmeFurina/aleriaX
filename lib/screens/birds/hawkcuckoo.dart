import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class HawkCuckooScreen extends StatelessWidget {
  const HawkCuckooScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Hawk-Cuckoo",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF2d7a4f),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Bird Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/birds/hawkcuck.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Hawk-Cuckoo",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              "(Hierococcyx pectoralis)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),

            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                await audioPlayer.play(AssetSource('sounds/hawk_cuckoo.mp3'));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text("Sound"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),

            const SizedBox(height: 20),

            // About
            sectionTitle("About"),
            sectionText(
              "The Philippine Hawk-Cuckoo (Hierococcyx pectoralis) is endemic to the Philippines. "
              "It was formerly classified as a subspecies of Hodgson's Hawk-Cuckoo but is now a separate species."
            ),

            const SizedBox(height: 20),

            // Identification
            sectionTitle("Identification"),
            sectionText(
              "Medium-sized cuckoo, about 29 cm long. "
              "Adults are dark-grey above and white below with a pale rufous breast and upper belly. "
              "Tail has 3–4 black and buff bars, broad black band near tip, and pale rufous tip. "
              "Yellow eye-ring, yellow legs and feet, black and olive bill. "
              "Immatures have rufous barring above and brown streaks below. "
              "High-pitched call of 5–7 notes, lasting 1.5 seconds and repeated up to 10 times."
            ),

            const SizedBox(height: 20),

            // Diet
            sectionTitle("Diet"),
            sectionText(
              "Primarily insectivorous, feeding mainly on caterpillars, but also eats fruits and berries."
            ),

            const SizedBox(height: 20),

            // Habitat & Distribution
            sectionTitle("Habitat & Distribution"),
            sectionText(
              "Found on most larger Philippine islands up to 2,300 meters above sea level. "
              "Prefers forests and forest edges, foraging from near the ground to treetops. "
              "Shy and uncommon."
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "IUCN Status: Least Concern. "
              "Population is decreasing due to lowland deforestation, habitat loss, logging, agriculture expansion, slash-and-burn, and mining. "
              "Occurs in protected areas such as Northern Sierra Madre NP, Bataan NP, Pasonanca NP, Rajah Sikatuna Protected Landscape, and Samar Island NP, but enforcement is lax."
            ),

            const SizedBox(height: 30),

            Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.green.shade50,
    borderRadius: BorderRadius.circular(16),
  ),
  child: const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Quick Facts:",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
      SizedBox(height: 10),

      Text("• Status: Least Concern (IUCN 3.1)"),
      Text("• Size: ~29 cm"),
      Text("• Diet: Insects (mainly caterpillars), fruits, berries"),
      Text("• Habitat: Forests and forest edges up to 2,300 m"),
      Text("• Breeding: Brood parasite, season starts in April"),
      Text("• Distinctive: High-pitched 5–7 note call repeated up to 10 times"),
    ],
  ),
),
          ],
        ),
      ),
    );
  }

  // Helper widgets
  static Widget sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    );
  }

  static Widget sectionText(String text) {
    return Text(
      text,
      textAlign: TextAlign.justify,
      style: const TextStyle(fontSize: 16, height: 1.4),
    );
  }
}
