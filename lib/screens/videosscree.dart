import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../components/header.dart';


class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      {
        "id": 1,
        "title": "Bird Watching Basics",
        "duration": "12:34",
        "thumbnail": "🎥",
      },
      {
        "id": 2,
        "title": "Endemic Birds of Cavite",
        "duration": "18:45",
        "thumbnail": "🎥",
      },
      {
        "id": 3,
        "title": "Conservation Techniques",
        "duration": "15:20",
        "thumbnail": "🎥",
      },
    ];

    return Scaffold(
      
      appBar:  PreferredSize(
        preferredSize: Size.fromHeight(105.0),
        child: Header(
          title: "Learning Videos",
          subtitle: "Your conservation Journey",
          logo: Image.asset(
      'assets/cockatoo.png', // your logo path here
      height: 40, // adjust size as needed
    ),
        ),
      ),
      
      backgroundColor: const Color(0xFFF5F5F5),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Educational Videos",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4, width: 500,),
                  Text(
                    "Watch and learn about birds",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// Video cards
            ...videos.map((video) {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Thumbnail
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F5EB),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        video["thumbnail"]as String,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// Video info + button
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video["title"]as String,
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
                                video["duration"]as String,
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
                            icon: const Icon(
                              LucideIcons.play,
                              size: 16,
                            ),
                            label: const Text("Watch"),
                            onPressed: () {},
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}