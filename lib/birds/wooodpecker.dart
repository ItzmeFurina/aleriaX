import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class PygmyWoodpeckerScreen extends StatelessWidget {
  const PygmyWoodpeckerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Pygmy Woodpecker",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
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
                "assets/birds/wodpeck.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Pygmy Woodpecker",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "(Yungipicus maculatus)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),
            

            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                await audioPlayer.play(AssetSource('sounds/pygmywoodpecker.mp3'));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text("Sound"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
            ),

            const SizedBox(height: 20),

            // About
            sectionTitle("About"),
            sectionText(
              "The Philippine Pygmy Woodpecker (Yungipicus maculatus), also known as the Philippine woodpecker, "
              "is endemic to the Philippines and found throughout the country except Palawan and the Sulu Archipelago. "
              "It is the smallest woodpecker in the country and adapts well even to urban areas."
            ),

            const SizedBox(height: 20),

            // Identification
            sectionTitle("Identification"),
            sectionText(
              "A small woodpecker with white, speckled underparts and dark brown upperparts with white barring. "
              "Male has a red mark on the back of the head. Voice includes a short, metallic rattling trill. "
              "Unmistakable among small Philippine woodpeckers."
            ),

            const SizedBox(height: 20),

            // Subspecies
            sectionTitle("Subspecies"),
            sectionText(
              "• Y. m. maculatus — Sibuyan, Panay, Gigantes, Guimaras, Negros, Cebu\n"
              "• Y. m. validirostris — Luzon, Lubang, Marinduque, Mindoro, Catanduanes\n"
              "• Y. m. fulvifasciatus — Samar, Leyte, Bohol, Dinagat, Mindanao, Basilan"
            ),

            const SizedBox(height: 20),

            // Habitat
            sectionTitle("Habitat"),
            sectionText(
              "Occurs in primary and secondary forests, plantations, forest edges, and even clearings with scattered trees. "
              "Found from lowlands up to 2,500 meters above sea level."
            ),

            const SizedBox(height: 20),

            // Diet
            sectionTitle("Diet"),
            sectionText(
              "Feeds mainly on insects. Forages on twigs and branches, often on dead trees. "
              "Sometimes joins mixed-species flocks."
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "IUCN Status: Least Concern. Population is stable. "
              "This species is tolerant of degraded habitat and is common throughout its range."
            ),

            const SizedBox(height: 20),

            // Quick/Fun Facts Box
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
                  Text("• Scientific Name: Yungipicus maculatus"),
                  Text("• Family: Picidae"),
                  Text("• Endemic: Philippines"),
                  Text("• Habitat: Lowland and montane forests, plantations, urban areas"),
                  Text("• Diet: Insects"),
                  Text("• Breeding season: February to August"),
                  Text("• Local Name (Kapampangan): Anluage"),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Helpers for UI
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
      style: const TextStyle(
        fontSize: 16,
        height: 1.4,
      ),
    );
  }
}
