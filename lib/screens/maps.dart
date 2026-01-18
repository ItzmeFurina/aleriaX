// lib/maps.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as L;
import '../components/header.dart';

// Custom data structure para sa mga lokasyon
class BiodiversitySpot {
  final String title;
  final String details;
  final int speciesCount;
  final L.LatLng location;
  final List<String> birds;

  const BiodiversitySpot({
    required this.title,
    required this.details,
    required this.speciesCount,
    required this.location,
    required this.birds,
  });
}

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final List<BiodiversitySpot> spots = const [
    BiodiversitySpot(
      title: 'Mt. Palay-Palay Summit Trail',
      details: 'Primary forest zone, 0.5 km from base',
      speciesCount: 32,
      location: L.LatLng(14.214361, 120.645875),
      birds: ['Philippine Eagle', 'Kingfisher', 'Sunbird'],
    ),
    BiodiversitySpot(
      title: 'Pico de Loro Forest',
      details: 'Montane forest habitat, 3.8 km from base',
      speciesCount: 25,
      location: L.LatLng(14.215141, 120.647774),
      birds: ['Owl', 'Parrot', 'Hornbill'],
    ),
    BiodiversitySpot(
      title: 'Mataas na Gulod Protected Area',
      details: 'Core area for biodiversity',
      speciesCount: 28,
      location: L.LatLng(14.226800, 120.634572),
      birds: ['Swiftlet', 'Woodpecker', 'Wren'],
    ),
  ];

  BiodiversitySpot? selectedSpot;

  List<Marker> _buildMarkers() {
    return spots.map((spot) {
      return Marker(
        point: spot.location,
        width: 60,
        height: 60,
        child: GestureDetector(
          onTap: () {
            setState(() {
              selectedSpot = spot;
            });
            _showSpotDetails(spot);
          },
          child: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40,
          ),
        ),
      );
    }).toList();
  }

  void _showSpotDetails(BiodiversitySpot spot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.2,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.all(20),
              child: ListView(
                controller: scrollController,
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                children: [
                  Text(
                    spot.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.terrain, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${spot.speciesCount} bird species • ${spot.details}',
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Birds Observed:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ...spot.birds.map(
                    (bird) => ListTile(
                      leading: const Icon(Icons.pets, color: Color.fromARGB(255, 71, 170, 0)), // bird-themed icon
                      title: Text(bird),
                      contentPadding: EdgeInsets.zero, // optional to reduce left padding
                      horizontalTitleGap: 8, // smaller gap
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize( // <<< TINANGGAL ANG 'const' DITO
        preferredSize: const Size.fromHeight(90.0),
        child: Header(
          title: "Bird Map",
          // ⭐ IDINAGDAG ANG LOGO WIDGET DITO
          logo: Image.asset(
            // **IMPORTANTE**: Palitan ang path na ito kung saan nakalagay ang logo mo.
            'assets/cockatoo.png', // Halimbawa lang. Palitan ang path.
            height: 40, // I-adjust ang height kung kailangan
          ),
        ),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: spots.first.location,
          initialZoom: 12.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.digitalwings.app',
          ),
          MarkerLayer(
            markers: _buildMarkers(),
          ),
        ],
      ),
    );
  }
}
