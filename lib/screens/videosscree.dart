import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../components/header.dart';

class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      {"id": 1, "title": "Bird Watching Basics", "duration": "12:34", "thumbnail": "🎥"},
      {"id": 2, "title": "Endemic Birds of Cavite", "duration": "18:45", "thumbnail": "🎥"},
      {"id": 3, "title": "Conservation Techniques", "duration": "15:20", "thumbnail": "🎥"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F3),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ✅ Scrollable Header like BirdGalleryScreen
            Header(
              title: "Learning Videos",
              subtitle: "Your conservation journey",
              logo: ClipOval(
                child: Image.asset(
                  'assets/cockatoo.png',
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  /// Section Card
                  Container(
                    width: double.infinity, // full width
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
                          "Educational Videos",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2d7a4f),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Watch and learn about birds",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Video Cards (Circular thumbnails like BirdGalleryScreen)
                  ...videos.map((video) {
                    return InkWell(
                      onTap: () {
                        // TODO: Add video player navigation
                      },
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            /// Circular thumbnail
                            ClipOval(
                              child: Container(
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                color: const Color(0xFFE7F5EB),
                                child: Text(
                                  video["thumbnail"] as String,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            /// Video info + Watch button
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    video["title"] as String,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(
                                        LucideIcons.clock3,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        video["duration"] as String,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2d7a4f),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(LucideIcons.play, size: 16),
                                    label: const Text("Watch"),
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
