import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:latlong2/latlong.dart' as L;
import 'package:path_provider/path_provider.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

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

class _MapsScreenState extends State<MapsScreen> with WidgetsBindingObserver {
  HiveCacheStore? _cacheStore;
  Position? _currentPosition;
  double? _direction; // 🧭 Imbak ng compass heading
  final MapController _mapController = MapController();
  String _gpsStatus = "Checking GPS...";
  StreamSubscription<Position>? _positionStreamSubscription;
  StreamSubscription<CompassEvent>? _compassSubscription;
  
  // 📍 GPS Trail Persistence Storage
  Box<Map<String, dynamic>>? _gpsTrailBox;

  final List<L.LatLng> _gpsTrack = [];
  BiodiversitySpot? _trackedSpot;
  bool _isAcquiringGps = false;

  final List<BiodiversitySpot> spots = const [
    BiodiversitySpot(
      title: 'Protected Area Management Office - Mts. Palay-palay - Mataas Na Gulod Protected Landscape',
      details: 'Main entrance and registration area of Mounts Palay-Palay–Mataas na Gulod Protected Landscape.',
      speciesCount: 5,
      location: L.LatLng(14.232689307295487, 120.65774470163807),
      birds: ['Luzon Hornbill', 'Black-naped Oriole', 'Philippine Bulbul', 'Coleto','Red-keeled Flowerpecker'],
    ),
    BiodiversitySpot(
      title: 'Ironman Trail',
      details: 'Starting point of the old trail',
      speciesCount: 17,
      location: L.LatLng(14.234562788977621, 120.65977072882465),
       birds: [
    'White-eared Brown Dove',
    'Emerald Dove',
    'Red-bellied Pitta',
    'Elegant Tit',
    'Philippine Coucal',
    'Philippine Bulbul',
    'Coppersmith Barbet',
    'Luzon Tarictic Hornbill',
    'Philippine Magpie-Robin',
    'White-browed Shama',
    'Balicassiao',
    'Blue-headed Fantail',
    'Long-tailed Shrike',
    'Rough-crested Malkoha',
    'Oriental Honey Buzzard',
    'Brahminy Kite',
  ],
    ),
    BiodiversitySpot(
      title: 'Pico De Loro New Trail',
      details: 'Beginner-friendly trail with lush forest and rich birdlife',
      speciesCount: 12,
      location: L.LatLng(14.228318598176786, 120.65276472883502),
     birds: [
    'Common Emerald Dove',
    'Luzon Flameback',
    'Philippine Coucal',
    'Crested Myna',
    'Rough-crested Malkoha',
    'White-throated Kingfisher',
    'Philippine Magpie-Robin',
  ],
    ),
    BiodiversitySpot(
  title: 'Mount Marami',
  details: 'Popular hiking destination with scenic mountain views and surrounding forest.',
  speciesCount: 0,
  location: L.LatLng(14.205620525013222, 120.68632953662801),
  birds: [],
),
 BiodiversitySpot(
  title: 'Mount Pico de Loro',
  details: 'The most iconic peak in MPPMNGPL, known for its towering monolith and panoramic views.',
  speciesCount: 0,
  location: L.LatLng(14.214204009028515, 120.64615114386726),
  birds: [],
),
 BiodiversitySpot(
  title: 'Kaybiang Tunnel (Palay National Park Section)',
  details: 'A scenic mountain tunnel serving as a gateway to the Mount Palay-Palay–Mataas na Gulod Protected Landscape.',
  speciesCount: 0,
  location: L.LatLng(14.234286977330518, 120.6341393997075),
  birds: [],
),
 BiodiversitySpot(
  title: 'Pico De Loro Waterfalls',
  details: 'A natural waterfall offering a peaceful stop along the forest trail.',
  speciesCount: 0,
  location: L.LatLng(14.216090385520596, 120.66216439970061),
  birds: [],
),

  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCache();
    _initializeHiveTrailBox(); // 📍 Initialize trail storage
    _checkGpsStatus();
    _initCompassStream(); // 🧭 Simulan ang compass
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    _compassSubscription?.cancel(); // 🧭 Itigil ang compass
    _gpsTrailBox?.close(); // 📍 Close Hive box
    _cacheStore?.close();
    _mapController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 🧭 Pakikinig sa Magnetic Sensor ng phone
  void _initCompassStream() {
    _compassSubscription = FlutterCompass.events!.listen((event) {
      if (mounted) {
        setState(() {
          _direction = event.heading;
        });
      }
    });
  }

  // 📍 Initialize Hive trail storage box (Hive already initialized in main.dart)
  Future<void> _initializeHiveTrailBox() async {
    try {
      // ✅ Hive.initFlutter() is now called in main() before runApp()
      // Just open the box here
      _gpsTrailBox = await Hive.openBox<Map<String, dynamic>>('gps_trail');
      await _loadSavedTrail(); // Load existing trail on app start
      print('✅ GPS Trail Hive box initialized');
    } catch (e) {
      print('❌ Error initializing Hive box: $e');
      if (mounted) {
        setState(() => _gpsStatus = 'Storage error');
      }
    }
  }

  // 📍 Load saved GPS trail from Hive on app restart
  Future<void> _loadSavedTrail() async {
    if (_gpsTrailBox == null) return;

    try {
      final values = _gpsTrailBox!.values.toList();
      if (values.isNotEmpty) {
        setState(() {
          _gpsTrack.clear();
          for (var item in values) {
            final lat = item['latitude'] as double?;
            final lng = item['longitude'] as double?;
            if (lat != null && lng != null) {
              _gpsTrack.add(L.LatLng(lat, lng));
            }
          }
        });
        print('✅ Loaded ${_gpsTrack.length} saved GPS points from Hive');
      }
    } catch (e) {
      print('❌ Error loading trail: $e');
    }
  }

  // 📍 Save GPS point to Hive
  Future<void> _saveGpsPointToHive(double latitude, double longitude) async {
    if (_gpsTrailBox == null) return;

    try {
      await _gpsTrailBox!.add({
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'accuracy': _currentPosition?.accuracy ?? 0.0,
      });
    } catch (e) {
      print('⚠️ Error saving GPS point: $e');
    }
  }

  // 📍 Clear all saved GPS trail from Hive
  Future<void> _clearSavedTrail() async {
    if (_gpsTrailBox == null) return;

    try {
      await _gpsTrailBox!.clear();
      setState(() {
        _gpsTrack.clear();
        _trackedSpot = null;
      });
      print('✅ GPS trail cleared from Hive');
    } catch (e) {
      print('❌ Error clearing trail: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkGpsStatus();
    }
  }

  Future<void> _initializeCache() async {
    final dir = await getApplicationDocumentsDirectory();
    setState(() {
      _cacheStore = HiveCacheStore(dir.path, hiveBoxName: 'birds_map_cache');
    });
  }

  Future<void> _checkGpsStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _gpsStatus = "GPS disabled - enable in settings");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      setState(() => _gpsStatus = "Permission denied");
      await _requestPermissionAndInit();
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _gpsStatus = "Permission permanently denied");
      return;
    }

    setState(() => _gpsStatus = "GPS Ready");
    _initLocationStream();
  }

  // ✅ Android 13+ Notification Permission + Android 11+ Background Location Permission Handling
  Future<void> _requestPermissionAndInit() async {
    // Step 1: On Android 13+, request notification permission FIRST
    // This is required for the foreground service notification to show up
    if (Platform.isAndroid) {
      print('📱 Requesting notification permission (Android 13+)...');
      final notificationStatus = await Permission.notification.request();

      if (notificationStatus.isDenied) {
        print('⚠️ Notification permission denied - foreground service notification may not show');
      } else if (notificationStatus.isPermanentlyDenied) {
        print('⚠️ Notification permission permanently denied - opening app settings');
        openAppSettings();
      } else if (notificationStatus.isGranted) {
        print('✅ Notification permission granted');
      }
    }

    // Step 2: Request location permission
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) {
      setState(() => _gpsStatus = "Permission denied - cannot track");
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _gpsStatus = "Permission permanently denied");
      // Open app settings to allow user to manually enable
      await Geolocator.openAppSettings();
      return;
    }

    // Step 3: User granted "While in use", now prompt for "Allow all the time"
    if (permission == LocationPermission.whileInUse) {
      print('⚠️ User granted "While in use" - suggesting "Allow all the time"...');

      // Show snackbar informing user about background tracking
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'For continuous background tracking, go to Settings > Permissions '
              'and change location to "Allow all the time"',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }

      // Still allow tracking with "While in use" for now
      setState(() => _gpsStatus = "GPS Ready (Foreground only)");
      _initLocationStream();
      return;
    }

    // Step 4: User granted "Always" (background) permission
    if (permission == LocationPermission.always) {
      print('✅ User granted "Allow all the time" - Full background tracking enabled');
      setState(() => _gpsStatus = "GPS Ready (Background tracking)");
      _initLocationStream();
      return;
    }
  }

  // 📍 Initialize Location Stream with Foreground Service (Android)
  Future<void> _initLocationStream() async {
    try {
      // Get initial position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _gpsTrack.add(L.LatLng(position.latitude, position.longitude));
        });
        await _saveGpsPointToHive(position.latitude, position.longitude);
      }

      // 📍 Start continuous location stream with FOREGROUND SERVICE (Android)
      // ✅ Gagamit na tayo ng AndroidSettings para ma-trigger yung notification
      final locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
        forceLocationManager: true,
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationText: "Tracking your location along the trail.",
          notificationTitle: "Biodiversity Tracker Active",
          enableWakeLock: true,
        ),
      );

      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: locationSettings, // ✅ TAMA NA ITO
      ).listen((position) {
        // Filter out inaccurate readings (beyond 35 meters accuracy)
        if (position.accuracy > 35) return;

        if (mounted) {
          final newPoint = L.LatLng(position.latitude, position.longitude);
          
          setState(() {
            _currentPosition = position;
            // Only add if moved more than 5 meters (distance filter)
            if (_gpsTrack.isEmpty ||
                Geolocator.distanceBetween(
                      _gpsTrack.last.latitude,
                      _gpsTrack.last.longitude,
                      newPoint.latitude,
                      newPoint.longitude,
                    ) >=
                    5) {
              _gpsTrack.add(newPoint);
            }
          });
          
          // 📍 Persist to Hive immediately (survives app crash/close)
          _saveGpsPointToHive(position.latitude, position.longitude);
          
          print('📍 Position: ${position.latitude}, ${position.longitude}, Accuracy: ${position.accuracy}m');
        }
      });

      print('✅ Location stream started (Foreground Service active on Android)');
    } catch (e) {
      print('❌ Error initializing location stream: $e');
      setState(() => _gpsStatus = "GPS Error: $e");
    }
  }

  double distanceTo(L.LatLng target) {
    if (_currentPosition == null) return 0;
    return Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      target.latitude,
      target.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _cacheStore == null
              ? const Center(child: CircularProgressIndicator())
              : FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: spots.first.location,
                    initialZoom: 14,
                    maxZoom: 17,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.digitalwings.app',
                      tileProvider: CachedTileProvider(store: _cacheStore!),
                    ),
                    if (_gpsTrack.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _gpsTrack,
                            strokeWidth: 4,
                            color: Colors.blueAccent.withOpacity(0.7),
                          ),
                        ],
                      ),
                    MarkerLayer(markers: _buildMarkers()),
                  ],
                ),
          if (_trackedSpot != null && _currentPosition != null)
            _buildTrackingInfoOverlay(),
          _buildGpsStatusPanel(),
          if (_isAcquiringGps)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      const Text(
                        'Acquiring satellite signal, please stay under open sky...',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrackingInfoOverlay() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: Card(
        color: Colors.black.withOpacity(0.85),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _trackedSpot!.title.toUpperCase(),
                style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.directions_walk, color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${distanceTo(_trackedSpot!.location).toStringAsFixed(0)} meters away',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGpsStatusPanel() {
    return Positioned(
      bottom: 24,
      right: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _gpsStatus, 
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
          const SizedBox(height: 12),
          // 📍 Clear Trail Button
          if (_gpsTrack.isNotEmpty)
            FloatingActionButton(
              heroTag: "clear_trail",
              mini: true,
              elevation: 2,
              backgroundColor: Colors.red.shade600,
              onPressed: () => _showClearTrailDialog(),
              tooltip: 'Clear trail',
              child: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
            ),
          if (_gpsTrack.isNotEmpty) const SizedBox(height: 12),
          // 📍 GPS Center Button with Fallback
          FloatingActionButton(
            heroTag: "gps",
            elevation: 4,
            backgroundColor: _gpsStatus.contains("Ready") ? Colors.blueAccent : Colors.deepOrange,
            onPressed: () async {
              if (_gpsStatus.contains("Ready") && _currentPosition != null) {
                // Move to current position if already tracking
                _mapController.move(
                  L.LatLng(_currentPosition!.latitude, _currentPosition!.longitude), 
                  16,
                );
              } else if (_gpsStatus.contains("Ready") && _currentPosition == null) {
                // Fallback: Get position immediately if stream hasn't started yet
                setState(() => _isAcquiringGps = true);
                try {
                  Position pos = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                    timeLimit: const Duration(seconds: 60),
                  );
                  setState(() {
                    _currentPosition = pos;
                    _gpsTrack.add(L.LatLng(pos.latitude, pos.longitude));
                    _isAcquiringGps = false;
                  });
                  await _saveGpsPointToHive(pos.latitude, pos.longitude);
                  
                  _mapController.move(
                    L.LatLng(pos.latitude, pos.longitude), 
                    16,
                  );
                } catch (e) {
                  print('❌ Fallback position error: $e');
                  setState(() => _isAcquiringGps = false);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to get location: $e')),
                    );
                  }
                }
              } else {
                // Request permission
                await _requestPermissionAndInit();
              }
            },
            tooltip: 'Center on current location',
            child: Icon(
              _gpsStatus.contains("Ready") ? Icons.my_location : Icons.gps_off,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // 📍 Show confirmation dialog before clearing trail
  void _showClearTrailDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Trail?'),
        content: Text(
          'This will permanently delete ${_gpsTrack.length} GPS points from your trail. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _clearSavedTrail();
              if (context.mounted) Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trail cleared'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text(
              'Clear Trail',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers() {
    final markers = spots.map((spot) {
      return Marker(
        point: spot.location,
        width: 50,
        height: 50,
        child: GestureDetector(
          onTap: () => _showSpotDetails(spot),
          child: const Icon(Icons.location_on, color: Colors.red, size: 42),
        ),
      );
    }).toList();

    if (_currentPosition != null) {
      // 🧭 Kunin ang heading: unahin ang compass, backup ang GPS
      double rotationAngle = (_direction ?? _currentPosition!.heading) * (math.pi / 180);

      markers.add(
        Marker(
          point: L.LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              Transform.rotate(
                angle: rotationAngle,
                child: const Icon(
                  Icons.navigation, 
                  color: Colors.blueAccent, 
                  size: 30
                ),
              ),
            ],
          ),
        ),
      );
    }
    return markers;
  }

  void _showSpotDetails(BiodiversitySpot spot) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text(spot.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.eco, size: 16, color: Colors.green[700]),
                    const SizedBox(width: 4),
                    Text('${spot.speciesCount} Species Found', style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        spot.details,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  "NOTABLE BIRDS",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.1),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: spot.birds.map((bird) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flutter_dash, size: 14, color: Colors.blueAccent),
                        const SizedBox(width: 6),
                        Text(bird, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      setState(() => _trackedSpot = spot);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.track_changes),
                    label: const Text("Start Distance Tracking"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}