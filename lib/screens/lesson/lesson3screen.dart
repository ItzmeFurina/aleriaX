import 'package:flutter/material.dart';

class Lesson3Screen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function(int) onComplete;

  const Lesson3Screen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onComplete,
  });

  @override
  _Lesson3ScreenState createState() => _Lesson3ScreenState();
}

class _Lesson3ScreenState extends State<Lesson3Screen> {
  void _completeLesson() {
    widget.onComplete(widget.moduleId); // unlock next module
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2d7a4f),
        title: const Text(
          "Bird Identification Basics",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Bird Identification Basics",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Master the fundamentals of identifying different bird species through "
              "physical features, behavior, and field observation techniques.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 22),

            _sectionTitle("1. Bird Anatomy"),
            _sectionText(
              "Understanding the parts of a bird is the foundation of identification.\n\n"
              "Key features to observe:\n"
              "• Beak/Bill – shape indicates diet (seed eater, insect eater, raptor).\n"
              "• Wings – length and shape help determine flight patterns.\n"
              "• Tail – rounded, pointed, or forked tail provides clues.\n"
              "• Plumage – color, markings, eye rings, streaks, bars.\n"
              "• Feet & Legs – gripping feet, long wading legs, webbed feet.\n",
            ),
            const SizedBox(height: 22),

            _sectionTitle("2. Common Species"),
            _sectionText(
              "Beginners should start by learning widespread and easy-to-spot birds.\n\n"
              "Examples (varies by region):\n"
              "• Sparrows – small, brownish, often in urban areas.\n"
              "• Doves – soft cooing calls, rounded bodies.\n"
              "• Kingfishers – bright colors, large heads, near waterways.\n"
              "• Eagles & Hawks – large raptors with sharp beaks and talons.\n"
              "• Herons & Egrets – long legs, slow movements, found in wetlands.\n",
            ),
            const SizedBox(height: 22),

            _sectionTitle("3. Using a Field Guide"),
            _sectionText(
              "A field guide helps you compare your observations with reference images.\n\n"
              "How to use it effectively:\n"
              "• Identify the bird’s size and silhouette first.\n"
              "• Check habitat information (forest, wetlands, grassland).\n"
              "• Look for distinguishing marks (eye stripe, chest spots, wing bars).\n"
              "• Compare similar species side-by-side.\n"
              "• Use range maps to confirm seasonal presence.\n",
            ),
            const SizedBox(height: 22),

            _sectionTitle("4. Observation Skills"),
            _sectionText(
              "Good bird identification relies on patience and focused observation.\n\n"
              "Tips:\n"
              "• Stay quiet and move slowly.\n"
              "• Observe from a distance using binoculars.\n"
              "• Note the bird’s behavior—perching, hunting, or flocking.\n"
              "• Listen for unique calls and songs.\n"
              "• Record sightings with photos or notes.\n",
            ),
            const SizedBox(height: 30),

            // Complete Lesson Button
            Center(
              child: ElevatedButton(
                onPressed: _completeLesson,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2d7a4f),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  "Complete Lesson",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Reusable section title
  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  // Reusable section text
  Widget _sectionText(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, height: 1.4),
    );
  }
}
