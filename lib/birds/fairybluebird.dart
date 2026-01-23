import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class FairyBluebirdScreen extends StatelessWidget {
  const FairyBluebirdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Fairy-Bluebird",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2d7a4f),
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
                "assets/birds/Fairy-bluebird.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Fairy-Bluebird",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
             Text(
              "(Irena cyanogastra)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),

            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                await audioPlayer.play(AssetSource('sounds/fairybluebird.mp3'));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text("Sound"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),

            const SizedBox(height: 20),

            // About
            sectionTitle("About"),
            sectionText(
              "The Philippine Fairy-Bluebird (Irena cyanogastra) is endemic to the Philippines, "
              "found in Luzon, Mindanao, Samar, Leyte, and Bohol. "
              "It inhabits tropical moist lowland and montane forests, often seen in mixed flocks with other forest birds.",
            ),

            const SizedBox(height: 20),

            // Identification
            sectionTitle("Identification"),
            sectionText(
              "Medium to fairly large bird of tall forest. "
              "Black face, chest, and wing edges, with blackish-blue body, pale blue crown stripe, wing patch, rump, and outer tail. "
              "Bright red eyes. Female similar but slightly duller. "
              "Song consists of medium-pitched whistled phrases including distinctive 'whip!' notes.",
            ),

            const SizedBox(height: 20),

            // Habitat
            sectionTitle("Habitat & Distribution"),
            sectionText(
              "Found in tropical moist lowland and montane forests, up to 1,500 meters above sea level. "
              "Prefers primary and secondary forests. "
              "Occurs singly, in small groups, or in mixed-species flocks.",
            ),

            const SizedBox(height: 20),

            // Diet
            sectionTitle("Diet"),
            sectionText(
              "Mainly feeds on fruits. Presumed to also eat insects like termites, similar to the Asian Fairy-Bluebird.",
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "IUCN Status: Near Threatened. "
              "Population is declining due to lowland deforestation, habitat loss, hunting, and capture for pet trade. "
              "Occurs in some protected areas but enforcement against illegal logging and hunting is lax.",
            ),

            const SizedBox(height: 20),

            // Cultural Significance
            sectionTitle("Cultural Significance"),
            sectionText(
              "Considered sacred to the Tagalog people as the tigmamanukan omen bird, "
              "believed to be a messenger of Bathala, the supreme creator god. "
              "Legends say it guides humans, signaling whether to proceed or stop a journey based on its flight direction.",
            ),

            const SizedBox(height: 20),

            // Quick Facts Card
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
                  Text("• Status: Near Threatened (IUCN 3.1)"),
                  Text("• Wingspan: About 40–45 cm"),
                  Text("• Length: 26–28 cm"),
                  Text("• Eyes: Red"),
                  Text("• Endemic: Philippines"),
                  Text("• Family: Irenidae"),
                  Text("• The Philippine Fairy-Bluebird is often seen in mixed-species flocks and is sacred in Tagalog mythology."),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Helpers for clean UI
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
