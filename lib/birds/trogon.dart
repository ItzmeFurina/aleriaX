import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class TrogonScreen extends StatelessWidget {
  const TrogonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioPlayer audioPlayer = AudioPlayer();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Philippine Trogon",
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
                "assets/birds/trogonx.jpg",
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            // Title
            const Text(
              "Philippine Trogon",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              "(Harpactes ardens)",
              style: TextStyle(
                fontSize: 16,
                
              ),
            ),
            
            

            const SizedBox(height: 10),

            // Play Sound Button
            ElevatedButton.icon(
              onPressed: () async {
                await audioPlayer.play(AssetSource('sounds/trogon.mp3'));
              },
              icon: const Icon(Icons.volume_up),
              label: const Text("Sound"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),

            const SizedBox(height: 20),

            // About
            sectionTitle("About"),
            sectionText(
              "The Philippine Trogon (Harpactes ardens) is endemic to the Philippines, found in Luzon, East Visayas, and Mindanao. "
              "It is the only species of trogon in the country and is primarily an insectivore, feeding on grasshoppers, stick insects, mantises, small lizards, and amphibians."
            ),

            const SizedBox(height: 20),

            // Identification
            sectionTitle("Identification"),
            sectionText(
              "Medium to fairly large, long-tailed bird. "
              "Male has a black head, pink chest, and red belly. "
              "Female has mustard-yellow underparts and an olive-brown head. "
              "Song is a descending series that first accelerates, then decelerates."
            ),

            const SizedBox(height: 20),

            // Subspecies
            sectionTitle("Subspecies"),
            sectionText(
              "• H. a. ardens – Mindanao, Dinagat, Basilan\n"
              "• H. a. linae – Samar, Biliran, Leyte, Bohol\n"
              "• H. a. minor – Polillo Islands\n"
              "• H. a. luzoniensis – Luzon, Marinduque, Catanduanes\n"
              "• H. a. herberti – Northeast Luzon"
            ),

            const SizedBox(height: 20),

            // Habitat
            sectionTitle("Habitat & Distribution"),
            sectionText(
              "Found in tropical lowland and montane forests, usually under 600 meters but up to 2,000 meters. "
              "Nests in tree holes above 5 meters from the forest floor."
            ),

            const SizedBox(height: 20),

            // Diet
            sectionTitle("Diet"),
            sectionText(
              "Primarily insects such as grasshoppers, stick insects, and praying mantises. "
              "Also feeds on small lizards and amphibians."
            ),

            const SizedBox(height: 20),

            // Conservation
            sectionTitle("Conservation Status"),
            sectionText(
              "IUCN Status: Least Concern. "
              "Population is declining due to habitat loss from logging, agriculture, and mining. "
              "Occurs in protected areas such as Bataan NP, Northern Sierra Madre NP, Mount Kitanglad, Mount Apo, and others, but threats remain."
            ),

            const SizedBox(height: 20),

            // Cultural Significance
            sectionTitle("Cultural Significance"),
            sectionText(
              "Associated with the mythical Ibong Adarna in Philippine folklore due to its colorful plumage. "
              "Featured on Philippine stamps in 1969 and 1992. "
              "Rarely kept in captivity because of specialized diet and low survival."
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
      Text("• Only trogon species in the Philippines"),
      Text("• Male: black head, pink chest, red belly"),
      Text("• Female: olive-brown head, mustard-yellow underparts"),
      Text("• Diet: Insects, small lizards, amphibians"),
      Text("• Habitat: Lowland & montane forests up to 2,000 m"),
      Text("• Featured on Philippine stamps (1969, 1992)"),
      Text("• Associated with mythical Ibong Adarna"),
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
