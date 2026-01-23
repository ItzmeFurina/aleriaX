import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class FalconetScreen extends StatelessWidget {
  const FalconetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Falconet",
          style: TextStyle(color: Color.fromARGB(255, 247, 248, 247) ),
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
                "assets/birds/falcon.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Falconet",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              "(Microhierax erythrogenys)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),

            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                // Replace with your local asset path or URL
                await audioPlayer.play(AssetSource('sounds/falconet.mp3'));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text("Sound"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),

            const SizedBox(height: 20),

            // About
            sectionTitle("About"),
            sectionText(
              "The Philippine Falconet is one of the smallest birds of prey in the world. "
              "It is found only in the Philippines, usually near forest edges where it hunts flying insects. "
              "It nests in old woodpecker holes and is still fairly common in areas with good forest cover.",
            ),

            const SizedBox(height: 20),

            // Identification
            sectionTitle("Identification"),
            sectionText(
              "Length: 15–18 cm\n"
              "Wingspan: 32–37 cm\n"
              "Weight: 37–52 g\n\n"
              "Black upper body and white face and neck area. "
              "The belly is pale buff. "
              "Females are larger and have all-black underwings.",
            ),

            const SizedBox(height: 20),

            // Habitat
            sectionTitle("Habitat & Distribution"),
            sectionText(
              "The Philippine Falconet lives in tropical lowland forests. "
              "It can be found in Luzon, Mindoro, Negros, Bohol, Catanduanes, Samar, Leyte, and Mindanao. "
              "It often perches on tall branches and hunts insects from the air.",
            ),

            const SizedBox(height: 20),

            // Diet
            sectionTitle("Diet"),
            sectionText(
              "Mainly insects such as dragonflies, bees, butterflies, grasshoppers, and beetles. "
              "Hunts by chasing fast-moving prey in flight.",
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "IUCN Status: Least Concern\n"
              "Despite being widespread, its population is declining due to habitat loss, logging, "
              "agriculture expansion, and mining in forest areas.",
            ),

            const SizedBox(height: 20),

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
                  Text("• Wingspan: 32–37 cm"),
                  Text("• Length: 15–18 cm"),
                  Text("• Weight: 37–52 g"),
                  Text("• Endemic: Philippines"),
                  Text("• Family: Falconidae"),
                  Text(
                    "• The Philippine Falconet is one of the smallest birds of prey and hunts insects with amazing speed.",
                  ),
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
