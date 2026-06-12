import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart'; // Ginamit natin ito!
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class BirdImageSource {
  final String author;
  final String platform;
  final String license;
  final String url;

  static String displayLicense(String license) {
    final normalized = license.trim();
    return normalized.isNotEmpty ? normalized : 'Unknown License';
  }

  static String licenseUrl(String license) {
    final normalized = license.trim().toUpperCase();

     if (normalized.contains('CC0 1.0')) {
      return 'https://creativecommons.org/publicdomain/zero/1.0/';
    }
    if (normalized.contains('CC BY-SA 2.0')) {
      return 'https://creativecommons.org/licenses/by-sa/2.0/';
    }

    if (normalized.contains('CC BY 4.0') || normalized.contains('CC BY 4')) {
      return 'https://creativecommons.org/licenses/by/4.0/';
    }

    return 'https://creativecommons.org/licenses/';
  }

  const BirdImageSource({
    required this.author,
    required this.platform,
    required this.license,
    required this.url,
  });

  bool get hasUrl => url.isNotEmpty;

  static BirdImageSource? fromMap(Map<dynamic, dynamic> data) {
    final author = data['author']?.toString().trim() ?? '';
    final platform = data['platform']?.toString().trim() ?? '';
    final license = data['license']?.toString().trim() ?? '';
    final url = data['url']?.toString().trim() ?? '';

    if (author.isEmpty && platform.isEmpty && license.isEmpty && url.isEmpty) {
      return null;
    }

    return BirdImageSource(
      author: author,
      platform: platform,
      license: license,
      url: url,
    );
  }
}

class BirdDetailScreen extends StatefulWidget {
  final Map<String, dynamic> bird;
  const BirdDetailScreen({super.key, required this.bird});

  @override
  State<BirdDetailScreen> createState() => _BirdDetailScreenState();
}

class _BirdDetailScreenState extends State<BirdDetailScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color accentSage = Color(0xFFE8F5E9);
  static const Color learningGold = Color(0xFFFBC02D);

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bird;
    final List<String> imageList = b["images"] is List
        ? List<String>.from(b["images"])
        : (b["image"] != null ? [b["image"].toString()] : []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- HEADER: IMAGE SLIDER (ORIGINAL LOGIC) ---
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.45,
              pinned: true,
              stretch: true,
              elevation: 0,
              backgroundColor: Colors.black,
              leading: _buildCircleBackButton(),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: Colors.black),
                    PageView.builder(
                      controller: _pageController,
                      itemCount: imageList.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final imageSource = _imageSourceForIndex(b, index);
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: Image.asset(
                                imageList[index],
                                fit: BoxFit.contain,
                                width: double.infinity,
                              ),
                            ),
                            if (imageSource != null)
                              Positioned(
                                right: 16,
                                bottom: 80,
                                child: Tooltip(
                                  message: 'Image source',
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white70,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      backgroundColor: Colors.black45,
                                    ),
                                    icon: const Icon(
                                      Icons.open_in_new,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Source',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    onPressed: () =>
                                        _showImageSourceDetails(imageSource),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    if (imageList.length > 1)
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: FadeInUp(child: _buildDots(imageList.length)),
                      ),
                  ],
                ),
              ),
            ),

            // --- MODERN CONTENT SECTION WITH ANIMATIONS ---
            SliverToBoxAdapter(
              child: Container(
                transform: Matrix4.translationValues(0, -30, 0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    _buildHandle(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 20.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Animated Title Section
                          FadeInLeft(
                            duration: const Duration(milliseconds: 600),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b["name"]?.toUpperCase() ??
                                            tr('unknown_bird'),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: denrDarkGreen,
                                        ),
                                      ),
                                      Text(
                                        b["scientific"] ?? "",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),
                          FadeInLeft(
                            delay: const Duration(milliseconds: 200),
                            child: _buildStatusChip(
                              tr(
                                (b["status"] ?? "unknown")
                                    .toString()
                                    .toLowerCase(),
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Quick Facts Grid with Staggered Animation
                          FadeInUp(
                            delay: const Duration(milliseconds: 300),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _factBox(
                                    tr('family'),
                                    b["family"] ?? "N/A",
                                    Icons.account_tree,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _factBox(
                                    'Residency Status',
                                    (b['recencyStatus'] ?? b['status'] ?? 'N/A')
                                        .toString(),
                                    Icons.auto_awesome_motion,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 35),

                          // Sections with FadeInUp
                          _animatedInfoSection(
                            1,
                            tr('story_origin'),
                            b["about"],
                            Icons.auto_stories,
                          ),
                          _animatedInfoSection(
                            2,
                            tr('natural_habitat'),
                            b["habitat"],
                            Icons.landscape,
                          ),
                          _animatedInfoSection(
                            3,
                            tr('physical_characteristics'),
                            b["description"],
                            Icons.visibility,
                          ),           

                          // Behavior & Diet Highlight Card
                          const SizedBox(height: 30),
                          FadeInUp(
                            delay: const Duration(milliseconds: 800),
                            child: _buildAdditionalInfo(b),
                          ),

                          const SizedBox(height: 40),

                          if (b.containsKey("behavior"))
                            FadeInUp(
                              delay: const Duration(milliseconds: 900),
                              child: _buildHighlightCard(b),
                            ),

                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER PARA SA ANIMATED SECTIONS ---
  Widget _animatedInfoSection(
    int index,
    String title,
    String? content,
    IconData icon,
  ) {
    return FadeInUp(
      delay: Duration(milliseconds: 400 + (index * 100)),
      child: _infoSection(title, content, icon),
    );
  }

  // --- REFINED WIDGET HELPERS ---

  Widget _buildCircleBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FadeInDown(
        child: CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDots(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentPage == index ? 24 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index ? Colors.white : Colors.white54,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  BirdImageSource? _imageSourceForIndex(Map<String, dynamic> bird, int index) {
    final rawSource = bird['imageSource'];
    if (rawSource == null) return null;

    if (rawSource is Map) {
      return BirdImageSource.fromMap(rawSource);
    }

    if (rawSource is List) {
      if (index >= 0 && index < rawSource.length) {
        final item = rawSource[index];
        if (item is Map) {
          return BirdImageSource.fromMap(item);
        }
      }
      if (rawSource.isNotEmpty && rawSource.first is Map) {
        return BirdImageSource.fromMap(rawSource.first as Map);
      }
    }
    return null;
  }

  Future<void> _showImageSourceDetails(BirdImageSource source) async {
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: 'Photo by: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[850],
                      ),
                    ),
                    TextSpan(
                      text:
                          "${source.author.isNotEmpty ? source.author : 'Unknown'} · ${source.platform.isNotEmpty ? source.platform : 'Unknown'}",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[900],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'License: ',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () => _openExternalLink(
                                  BirdImageSource.licenseUrl(source.license),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 2),
                                  child: Text(
                                    BirdImageSource.displayLicense(source.license),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.blue.shade800,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.blue.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: accentSage,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: denrPrimaryGreen.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_user, size: 16, color: denrPrimaryGreen),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: const TextStyle(
              color: denrPrimaryGreen,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      height: 5,
      width: 50,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildAdditionalInfo(Map<String, dynamic> b) {
    final String? rawConservation = b['conservation']?.toString().trim();
    String? infoText;
    if (rawConservation != null && rawConservation.isNotEmpty) {
      final translated = tr(rawConservation);
      if (translated != rawConservation) {
        infoText = translated;
      }
    }

    final List<Map<String, String>> links = [];
    final rawLink = b['link'];
    if (rawLink is String && rawLink.trim().isNotEmpty) {
      links.add({'label': 'Learn More', 'url': rawLink.trim()});
    } else if (rawLink is List) {
      for (final item in rawLink) {
        if (item is String && item.trim().isNotEmpty) {
          links.add({'label': 'Learn More', 'url': item.trim()});
        } else if (item is Map) {
          final String label = item['label']?.toString().trim() ?? '';
          final String? url = item['url']?.toString().trim();
          if (url != null && url.isNotEmpty) {
            links.add({
              'label': label.isNotEmpty ? label : 'Learn More',
              'url': url,
            });
          }
        }
      }
    }

    if (b['links'] is List) {
      for (final item in List.from(b['links'])) {
        if (item is String && item.trim().isNotEmpty) {
          links.add({'label': 'Learn More', 'url': item.trim()});
        } else if (item is Map) {
          final String label = item['label']?.toString().trim() ?? '';
          final String? url = item['url']?.toString().trim();
          if (url != null && url.isNotEmpty) {
            links.add({
              'label': label.isNotEmpty ? label : 'Learn More',
              'url': url,
            });
          }
        }
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: accentSage.withOpacity(0.16),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: denrPrimaryGreen.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: denrPrimaryGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.info_outline,
                  size: 20,
                  color: denrPrimaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Additional Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: denrDarkGreen,
                ),
              ),
            ],
          ),
          if (infoText != null || links.isNotEmpty) const SizedBox(height: 14),
          if (infoText != null) ...[
            Text(
              infoText,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.7,
              ),
              textAlign: TextAlign.justify,
            ),
          ],
          if (links.isNotEmpty) ...[
            if (infoText != null) const SizedBox(height: 14),
            Text(
              'Click a button below to learn more about this bird.',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: links.map((linkItem) {
                return _buildLinkButton(
                  linkItem['label'] ?? 'Learn More',
                  linkItem['url']!,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLinkButton(String label, String url) {
    final bool isPdf = url.toLowerCase().endsWith('.pdf');
    final icon = isPdf ? Icons.picture_as_pdf : Icons.link;
    final displayLabel = isPdf && label == 'Learn More' ? 'Open PDF' : label;

    return Material(
      color: denrPrimaryGreen,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openExternalLink(url),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                displayLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openExternalLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid link')));
      }
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Unable to open link')));
      }
    }
  }

  Widget _infoSection(String title, String? content, IconData icon) {
    if (content == null || content.isEmpty) return const SizedBox.shrink();
    final display = tr(content);
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: denrPrimaryGreen),
              const SizedBox(width: 12),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: denrDarkGreen,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            display,
            style: TextStyle(
              fontSize: 16,
              height: 1.7,
              color: Colors.blueGrey[900],
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightCard(Map<String, dynamic> b) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: denrDarkGreen,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: denrDarkGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.containsKey("behavior")) ...[
            Row(
              children: [
                const Icon(
                  Icons.tips_and_updates,
                  color: learningGold,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  tr('behavior'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              tr(b["behavior"] ?? ""),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _factBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: denrPrimaryGreen, size: 22),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: denrDarkGreen,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
