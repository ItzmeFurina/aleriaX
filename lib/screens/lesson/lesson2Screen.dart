import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class Lesson2Screen extends StatefulWidget {
  final int moduleId;
  final bool isGuest;
  final Function(int) onComplete;

  const Lesson2Screen({
    super.key,
    required this.moduleId,
    required this.isGuest,
    required this.onComplete,
  });

  @override
  _Lesson2ScreenState createState() => _Lesson2ScreenState();
}

class _Lesson2ScreenState extends State<Lesson2Screen> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();

    _videoController = VideoPlayerController.asset('assets/mp4/kokoro.mp4')
      ..initialize().then((_) {
        setState(() {});
      });

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: false,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
      autoInitialize: true,
    );
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  void _completeLesson() {
    widget.onComplete(widget.moduleId); // unlock next module
    Navigator.pop(context); // go back to ModulesScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Module 2 - Lesson 2",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2d7a4f),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "What is Biodiversity?",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Biodiversity refers to the variety of all living things on Earth. "
              "It includes plants, animals, fungi, microorganisms, and the ecosystems where they live. "
              "It also covers the differences within species, between species, and between ecosystems. "
              "The richer the biodiversity, the healthier and more stable the environment becomes.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            // VIDEO
            _chewieController != null && _videoController.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _videoController.value.aspectRatio,
                    child: Chewie(controller: _chewieController!),
                  )
                : const Center(child: CircularProgressIndicator()),

            const SizedBox(height: 20),
            const Text(
              "Three Levels of Biodiversity",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "1. Genetic Diversity – Differences in the genes of organisms.\n"
              "2. Species Diversity – The variety of species in an ecosystem.\n"
              "3. Ecosystem Diversity – The variety of habitats and environments.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text(
              "Why is Biodiversity Important?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "• Helps maintain ecological balance\n"
              "• Provides food, medicine, and raw materials\n"
              "• Regulates climate and purifies air and water\n"
              "• Supports pollination of crops\n"
              "• Prevents natural disasters like floods and soil erosion\n"
              "• Ensures the survival of humans and all living organisms",
              style: TextStyle(fontSize: 16),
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
}
