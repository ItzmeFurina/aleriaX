import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  // DENR THEME COLORS
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color denrAccentGreen = Color(0xFF4CAF50);
  static const Color bgLeaf = Color(0xFFF1F8E9);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> videos = [
      {
        "id": 1,
        "titleKey": "video_1_title",
        "descKey": "video_1_desc",
        "title": "Bird Watching Basics",
        "thumbnail": "assets/image/birdwatch.jpg",
        "desc": "Master the art of spotting avian species with professional gear.",
        "duration": "00:04",
        "videoUrl": "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      },
      {
        "id": 2,
        "titleKey": "video_2_title",
        "descKey": "video_2_desc",
        "title": "Endemic Birds of Cavite",
        "thumbnail": "assets/image/endemicBird.jpg",
        "desc": "An exclusive look at the unique birds found in the heart of Cavite.",
        "duration": "00:07",
        "videoUrl": "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
      },
      {
        "id": 3,
        "titleKey": "video_3_title",
        "descKey": "video_3_desc",
        "title": "Conservation Techniques",
        "thumbnail": "assets/image/ConservationTechnique.jpg",
        "desc": "How we protect the biodiversity of Mt. Palay-Palay.",
        "duration": "00:24",
        "videoUrl": "assets/mp4/kokoro.mp4",
      },
    ];

    return Scaffold(
      backgroundColor: bgLeaf,
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          physics: const BouncingScrollPhysics(),
          // +3 dahil sa: 1. Header, 2. Banner, 3. Section Title
          itemCount: videos.length + 3, 
          itemBuilder: (context, index) {
            
            // 1. HEADER (Scrollable)
            if (index == 0) {
              return FadeInLeft(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.leaf, color: denrPrimaryGreen, size: 26),
                      const SizedBox(width: 10),
                      Text(
                        tr('video_library'),
                        style: const TextStyle(
                          color: denrDarkGreen,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 2. FEATURED BANNER (Binalik natin ito, bro)
            if (index == 1) {
              return FadeInDown(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 25),
                  child: _buildFeaturedVideoBanner(),
                ),
              );
            }

            // 3. SECTION TITLE (Scrollable)
            if (index == 2) {
              return FadeInLeft(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20, left: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 15,
                        decoration: BoxDecoration(
                          color: denrPrimaryGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('learning_videos'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 4. VIDEO LIST CARDS
            final videoIndex = index - 3;
            return FadeInUp(
              duration: const Duration(milliseconds: 500),
              delay: Duration(milliseconds: 100 * videoIndex),
              child: _buildModernVideoCard(context, videos[videoIndex]),
            );
          },
        ),
      ),
    );
  }

  // Eto yung banner na gusto mo ibalik
  Widget _buildFeaturedVideoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [denrDarkGreen, denrPrimaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: denrDarkGreen.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tr('educational_hub'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                tr('watch_protect_biodiversity'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('essential_guides'),
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          const Positioned(
            right: -10,
            bottom: -10,
            child: Opacity(
              opacity: 0.1,
              child: Icon(LucideIcons.circlePlay, size: 100, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernVideoCard(BuildContext context, Map<String, dynamic> video) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SimpleVideoPlayer(
                videoUrl: video["videoUrl"]!,
                title: video["title"]!,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: video["thumbnail"].startsWith('http')
                        ? Image.network(video["thumbnail"], fit: BoxFit.cover)
                        : Image.asset(video["thumbnail"], fit: BoxFit.cover),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.play, color: denrPrimaryGreen, size: 24),
                    ),
                  ),
                ),
                // Duration Tag
                Positioned(
                  bottom: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.clock, color: Colors.white, size: 12),
                        const SizedBox(width: 5),
                        Text(
                          video["duration"],
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video["titleKey"] != null ? tr(video["titleKey"] as String) : video["title"],
                    style: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.w800, 
                      color: denrDarkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    video["descKey"] != null ? tr(video["descKey"] as String) : video["desc"],
                    style: TextStyle(
                      fontSize: 12, 
                      color: Colors.blueGrey.shade600, 
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Text(
                        tr('watch_now'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: denrAccentGreen,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(LucideIcons.arrowRight, size: 14, color: denrAccentGreen),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SimpleVideoPlayer class (Kailangan 'to para walang error)
class SimpleVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String title;
  const SimpleVideoPlayer({super.key, required this.videoUrl, required this.title});

  @override
  State<SimpleVideoPlayer> createState() => _SimpleVideoPlayerState();
}

class _SimpleVideoPlayerState extends State<SimpleVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _videoPlayerController = widget.videoUrl.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
        : VideoPlayerController.asset(widget.videoUrl);

    await _videoPlayerController.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoPlayerController.value.aspectRatio,
      materialProgressColors: ChewieProgressColors(
        playedColor: const Color(0xFF2E7D32),
        handleColor: const Color(0xFF1B5E20),
      ),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(color: Color(0xFF4CAF50)),
      ),
    );
  }
}