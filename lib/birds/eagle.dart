import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class EagleScreen extends StatelessWidget {
  const EagleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Eagle-Owl",
          style: TextStyle(color: Color.fromARGB(255, 247, 248, 247) ),
        ),
        backgroundColor:  Color(0xFF2d7a4f),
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
                "assets/birds/phOwl.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Eagle-Owl",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "(Ketupa philippensis)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),


            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                // Replace with your local asset path or URL
                await audioPlayer.play(AssetSource('sounds/eagle_owl.mp3'));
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
              "The Philippine eagle-owl (Ketupa philippensis) is the largest owl in the Philippines and is considered a vulnerable species. "
              "It is endemic to the country and is found in lowland forests across Luzon, Samar, Bohol, Leyte, and Mindanao. "
              "Its population is declining due to habitat destruction, hunting, and illegal wildlife trade."
            ),

            const SizedBox(height: 20),

    

            const SizedBox(height: 20),

            // Habitat
            sectionTitle("Habitat"),
            sectionText(
              "The Philippine eagle-owl inhabits forest edges near streams. "
              "It usually rests in trees during the day and hunts small vertebrates at dusk. "
              "Although the largest owl in the Philippines, it is among the smallest in the genus Ketupa."
            ),

            const SizedBox(height: 20),

            // Description
            sectionTitle("Description"),
            sectionText(
              "This owl has warm brown feathers with darker markings and a lighter belly. "
              "It has yellow eyes and tufted ears, closely resembling the buffy fish-owl. "
              "Females are slightly larger than males."
            ),

            const SizedBox(height: 20),

            // Behavior
            sectionTitle("Behavior"),
            sectionText(
              "Little is known due to its secretive nature. "
              "Its strong feet suggest that it feeds on small mammals and birds. "
              "It lays one egg per clutch, with an incubation period of about 35 days."
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "The species is listed as Vulnerable with an estimated population of 2,500 to 10,000 mature individuals. "
              "Its population is declining due to illegal logging, habitat conversion, mining, and wildlife trade. "
              "Persecution also occurs due to local superstitions about owls bringing bad luck."
            ),

            const SizedBox(height: 20),


                    // Quick Facts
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

                  Text("• Status: Vulnerable (IUCN 3.1)"),
                  Text("• Wingspan: About 48 inches"),
                  Text("• Length: 40–50 cm"),
                  Text("• Eyes: Yellow"),
                  Text("• Endemic: Philippines"),
                  Text("• Family: Strigidae"),
                  Text(
                "•The Philippine Eagle-Owl is known for its powerful hoot and is mostly nocturnal.")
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
      style: const TextStyle(
        fontSize: 16,
        height: 1.4,
      ),
    );
  }
}
