import 'package:aleriax/screens/BirdDetailScreen.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import '../data/birds_data.dart';


class BirdGalleryScreen extends StatefulWidget {
  const BirdGalleryScreen({super.key});

  @override
  State<BirdGalleryScreen> createState() => _BirdGalleryScreenState();
}

class _BirdGalleryScreenState extends State<BirdGalleryScreen> {
  // DENR Theme Colors
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color bgLeaf = Color(0xFFF1F8E9);

  static const List<String> _conservationFilters = [
    'All',
    'Threatened Species',
    'Critically Endangered',
    'Endangered',
    'Vulnerable',
    'Other Threatened Species',
    'Other Wildlife Species',
  ];

  static const Map<String, int> _statusPriority = {
    'critically endangered': 1,
    'endangered': 2,
    'vulnerable': 3,
    'other threatened species': 4,
    'near threatened': 5,
    'other wildlife species': 6,
  };

  String _selectedStatusFilter = 'All';
  String _searchQuery = ''; // State for the search bar

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getFilteredBirds() {
    final normalizedStatusFilter = _selectedStatusFilter.toLowerCase();
    final normalizedSearch = _searchQuery.toLowerCase().trim();

    final filteredBirds = kBirds.where((bird) {
      final status = _normalizeStatus(bird['status']);
      final name = (bird['name'] ?? '').toString().toLowerCase();

      final matchesStatus = normalizedStatusFilter == 'all' ||
          status == normalizedStatusFilter ||
          (normalizedStatusFilter == 'threatened species' && _isThreatened(status));
      final matchesSearch = normalizedSearch.isEmpty || name.contains(normalizedSearch);

      return matchesStatus && matchesSearch;
    }).toList();

    filteredBirds.sort((a, b) {
      final statusA = _normalizeStatus(a['status']);
      final statusB = _normalizeStatus(b['status']);

      final priorityA = _statusPriority[statusA] ?? 7;
      final priorityB = _statusPriority[statusB] ?? 7;

      if (priorityA != priorityB) {
        return priorityA.compareTo(priorityB);
      }

      final nameA = (a['name'] ?? '').toString().toLowerCase();
      final nameB = (b['name'] ?? '').toString().toLowerCase();
      return nameA.compareTo(nameB);
    });

    return filteredBirds;
  }

  String _normalizeStatus(dynamic value) {
    final status = (value ?? 'other wildlife species').toString().toLowerCase().trim();
    if (status == 'least concern') {
      return 'other wildlife species';
    }
    return status;
  }

  bool _isThreatened(String status) {
    return status == 'critically endangered' ||
        status == 'endangered' ||
        status == 'vulnerable' ||
        status == 'other threatened species';
  }

  @override
  Widget build(BuildContext context) {
    final sortedBirds = _getFilteredBirds();

    return Scaffold(
      backgroundColor: bgLeaf,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- PREMIUM BANNER ---
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
              sliver: SliverToBoxAdapter(
                child: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: _buildFeaturedCard(),
                ),
              ),
            ),

            // --- SEARCH BAR ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  delay: const Duration(milliseconds: 100),
                  child: _buildSearchBar(),
                ),
              ),
            ),

            // --- PROMINENT DENR GUIDE BANNER ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  delay: const Duration(milliseconds: 200),
                  child: _buildProminentDenrGuide(),
                ),
              ),
            ),

            // --- MODERN DROPDOWN FILTER SECTION ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                child: FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  child: _buildModernDropdownFilter(sortedBirds.length),
                ),
              ),
            ),

            // --- SECTION TITLE ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                child: FadeInLeft(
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
                        tr('gallery_section_title'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // --- BIRD GRID ---
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              sliver: sortedBirds.isEmpty
                  ? SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Text(
                            "No birds found.",
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 15,
                        crossAxisSpacing: 15,
                        childAspectRatio: 0.72,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final bird = sortedBirds[index];
                          return FadeInUp(
                            delay: Duration(milliseconds: (index % 6) * 50),
                            child: _buildModernBirdCard(bird),
                          );
                        },
                        childCount: sortedBirds.length,
                      ),
                    ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  // --- WIDGET: SEARCH BAR ---
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.03).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: 'Search bird name...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: denrPrimaryGreen),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 20, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }

  // --- WIDGET: PROMINENT DENR GUIDE BANNER ---
  Widget _buildProminentDenrGuide() {
    return GestureDetector(
      onTap: _showDenrGuideSheet,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: denrDarkGreen.withAlpha((255 * 0.08).round()),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: denrPrimaryGreen.withAlpha((255 * 0.3).round())),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.zero,
              decoration: const BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/animation/info_transparent.gif',
                width: 45,
                height: 45,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Conservation Statuses',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: denrDarkGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap here to understand what they mean',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: denrDarkGreen.withAlpha((255 * 0.7).round()),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: denrPrimaryGreen, size: 16),
          ],
        ),
      ),
    );
  }

  // --- WIDGET: MODERN DROPDOWN FILTER SECTION (UPDATED TO FORCE DOWNWARD PRESENTATION) ---
  Widget _buildModernDropdownFilter(int displayCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row for Filter and Count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Conservation Status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                ),
              ),
              Text(
                '$displayCount bird${displayCount == 1 ? '' : 's'} found',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: denrPrimaryGreen,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Use PopupMenuButton forced to presentation under the trigger
        PopupMenuButton<String>(
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          color: Colors.white,
          elevation: 4,
          onSelected: (String newValue) {
            setState(() {
              _selectedStatusFilter = newValue;
            });
          },
          itemBuilder: (BuildContext context) {
            return _conservationFilters.map<PopupMenuEntry<String>>((String value) {
              final isSelected = _selectedStatusFilter == value;
              return PopupMenuItem<String>(
                value: value,
                height: 45,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isSelected ? denrPrimaryGreen.withAlpha((255 * 0.1).round()) : Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSelected ? Icons.check_rounded : Icons.filter_list_rounded,
                        size: 14,
                        color: isSelected ? denrPrimaryGreen : Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? denrPrimaryGreen : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((255 * 0.03).round()),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: denrPrimaryGreen.withAlpha((255 * 0.1).round()),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.filter_list_rounded,
                          size: 14,
                          color: denrPrimaryGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedStatusFilter,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: denrPrimaryGreen,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, color: denrPrimaryGreen),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDenrGuideSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final definitions = <Map<String, dynamic>>[
          {
            'title': 'Threatened Species',
            'color': Colors.teal,
            'desc': 'A general term for species or subspecies considered critically endangered, endangered, vulnerable, or other accepted wildlife categories whose population is at risk of extinction.',
          },
          {
            'title': 'Critically Endangered Species',
            'color': Colors.red.shade900,
            'desc': 'A species or subspecies facing extremely high risk of extinction in the wild in the immediate future.',
          },
          {
            'title': 'Endangered Species',
            'color': Colors.redAccent,
            'desc': 'A species or subspecies that is not critically endangered but whose survival in the wild is unlikely if causal factors continue operating.',
          },
          {
            'title': 'Vulnerable Species',
            'color': Colors.orange,
            'desc': 'A species or subspecies that is not critically endangered nor endangered but is under threat from adverse factors and is likely to move to endangered status in the near future.',
          },
          {
            'title': 'Other Threatened Species',
            'color': Colors.deepOrange,
            'desc': 'A species or subspecies that is not critically endangered, endangered, nor vulnerable but is under threat from adverse factors and may move to vulnerable status in the future.',
          },
          {
            'title': 'Other Wildlife Species',
            'color': denrPrimaryGreen,
            'desc': 'Non-threatened species that may become threatened due to predation, habitat destruction, or other causes as listed by the Secretary upon recommendation.',
          },
        ];

        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Conservation Guide',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Understand the color-coded species categories.',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade100,
                          ),
                          child: const Icon(Icons.close_rounded, size: 20),
                        ),
                        color: denrDarkGreen,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...definitions.map((entry) {
                    final color = entry['color'] as Color;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade100),
                        boxShadow: [
                          BoxShadow(
                            color: color.withAlpha((255 * 0.05).round()),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: color.withAlpha((255 * 0.1).round()),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: color.withAlpha((255 * 0.3).round())),
                            ),
                            child: Text(
                              entry['title']!.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: color,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry['desc']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- WIDGET: STATUS BADGE ---
  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    switch (status.toLowerCase()) {
      case 'critically endangered':
        badgeColor = Colors.red.shade900;
        break;
      case 'endangered':
        badgeColor = Colors.redAccent;
        break;
      case 'vulnerable':
        badgeColor = Colors.orange;
        break;
      case 'near threatened':
        badgeColor = Colors.blueGrey;
        break;
      default:
        badgeColor = denrPrimaryGreen;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // --- WIDGET: BIRD CARD ---
  Widget _buildModernBirdCard(Map<String, dynamic> bird) {
    final List<String> imageList = bird["images"] is List
        ? List<String>.from(bird["images"])
        : [bird["image"].toString()];
    final String firstImage = imageList.isNotEmpty ? imageList[0] : 'assets/placeholder.jpg';
    final String status = bird["status"] ?? "Other Wildlife Species";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BirdDetailScreen(bird: bird)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((255 * 0.05).round()),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.all(10),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Hero(
                      tag: bird["name"]!,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.asset(
                            firstImage,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 15,
                    right: 15,
                    child: _buildStatusBadge(status),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      bird["name"]!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: denrDarkGreen,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 16,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(10),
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

  // --- WIDGET: TOP BANNER ---
  Widget _buildFeaturedCard() {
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
            color: denrDarkGreen.withAlpha((255 * 0.3).round()),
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
                  tr('gallery_banner_title'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                tr('gallery_banner_subtitle'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('gallery_banner_caption'),
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.egg_rounded, size: 80, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}