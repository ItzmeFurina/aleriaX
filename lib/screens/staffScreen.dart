import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart'
    as intl; // Pinangalanan nating 'intl' para iwas error
import 'auth_screen.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  int _currentIndex = 0;
  bool isScanning = true;
  final MobileScannerController scannerController = MobileScannerController();

  // 🔥 LOGOUT WITH CONFIRMATION DIALOG 🔥
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 10),
            Text("Logout"),
          ],
        ),
        content: const Text(
          "Are you sure you want to sign out from the staff portal?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "CANCEL",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                // This removes ALL previous routes from the stack
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) =>
                      false, // This condition 'false' ensures all previous routes are removed
                );
              }
            },
            child: const Text(
              "YES, LOGOUT",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 SCANNER LOGIC 🔥
  void _onDetect(BarcodeCapture capture) {
    if (!isScanning || _currentIndex != 0) return;
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String rawData = barcodes.first.rawValue ?? "";
      List<String> parts = rawData.split('|');
      if (parts.length == 3 && parts[0] == "VERIFY") {
        setState(() => isScanning = false);
        _verifyInDatabase(parts[1], parts[2]);
      }
    }
  }

  Future<void> _verifyInDatabase(String uid, String orderId) async {
    try {
      DocumentSnapshot hikerDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!hikerDoc.exists) {
        _showStatusSheet(
          "Hiker record not found.",
          Colors.red,
          Icons.error_outline,
        );
        return;
      }

      final data = hikerDoc.data() as Map<String, dynamic>;
      String hikerName = data['fullName'] ?? data['username'] ?? "Eco Guardian";
      List inventory = List.from(data['inventory'] ?? []);

      int itemIndex = inventory.indexWhere((i) => i['order_id'] == orderId);

      if (itemIndex == -1) {
        _showStatusSheet(
          "Invalid QR: Order ID not found.",
          Colors.red,
          Icons.warning_amber_rounded,
        );
      } else {
        var item = inventory[itemIndex];
        String itemName = item['item_name'] ?? "Unknown Reward";

        if (item['is_claimed'] == true) {
          _showStatusSheet(
            "REWARD ALREADY CLAIMED\n$itemName",
            Colors.orange,
            Icons.history_toggle_off_rounded,
          );
        } else {
          _showVerificationDialog(
            uid,
            hikerName,
            itemName,
            inventory,
            itemIndex,
            orderId,
          );
        }
      }
    } catch (e) {
      _showStatusSheet("Database error.", Colors.red, Icons.cloud_off);
    }
  }

  // 🔥 HEADER COMPONENT 🔥
  Widget _buildHeader(String title) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1B5E20),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          GestureDetector(
            onTap: _showLogoutDialog,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerPage() {
    return Stack(
      children: [
        MobileScanner(controller: scannerController, onDetect: _onDetect),
        // Custom Modern Overlay
        Container(
          decoration: ShapeDecoration(
            shape: QrScannerOverlayShape(
              borderColor: Colors.greenAccent,
              borderRadius: 30,
              borderLength: 40,
              borderWidth: 10,
              cutOutSize: 280,
            ),
          ),
        ),
        Column(
          children: [
            _buildHeader("QR SCANNER"),
            const Spacer(),
            FadeInUp(
              child: Container(
                margin: const EdgeInsets.only(bottom: 60),
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.greenAccent.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.center_focus_weak,
                      color: Colors.greenAccent,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      "ALIGN QR CODE TO SCAN",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryPage() {
    return Column(
      children: [
        _buildHeader("ISSUANCE LOGS"),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('issuance_history')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 80,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "No issuance records yet.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              final docs = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final log = docs[index].data() as Map<String, dynamic>;
                  final Timestamp? ts = log['timestamp'] as Timestamp?;
                  final time = ts?.toDate() ?? DateTime.now();

                  return FadeInLeft(
                    duration: const Duration(milliseconds: 300),
                    child: Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(15),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE8F5E9),
                          radius: 25,
                          child: const Icon(
                            Icons.check_circle,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        title: Text(
                          log['item_name'] ?? "Reward",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            "Hiker: ${log['hiker_name']}\n${intl.DateFormat('MMM dd, yyyy • hh:mm a').format(time)}",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildScannerPage(), _buildHistoryPage()],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: const Color(0xFF1B5E20),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: "Scanner",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: "History",
            ),
          ],
        ),
      ),
    );
  }

  // --- MODALS ---
  void _showStatusSheet(String msg, Color color, IconData icon) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZoomIn(child: Icon(icon, color: color, size: 80)),
            const SizedBox(height: 20),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => isScanning = true);
                },
                child: const Text(
                  "READY FOR NEXT SCAN",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVerificationDialog(
    String uid,
    String name,
    String item,
    List inv,
    int idx,
    String orderId,
  ) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_rounded,
              color: Colors.green,
              size: 50,
            ),
            const SizedBox(height: 10),
            const Text(
              "VERIFY ISSUANCE",
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const Divider(height: 30),
            _infoTile("Hiker", name, Icons.person),
            _infoTile("Reward", item, Icons.redeem),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => isScanning = true);
                    },
                    child: const Text(
                      "CANCEL",
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () =>
                        _confirmAndProcess(uid, inv, idx, name, item, orderId),
                    child: const Text(
                      "CONFIRM",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[800], size: 20),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndProcess(
    String uid,
    List inventory,
    int index,
    String hikerName,
    String itemName,
    String orderId,
  ) async {
    try {
      final staffEmail =
          FirebaseAuth.instance.currentUser?.email ?? "Unknown Staff";
      inventory[index]['is_claimed'] = true;
      inventory[index]['claimed_at'] = DateTime.now().toIso8601String();
      inventory[index]['processed_by'] = staffEmail;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'inventory': inventory,
      });
      await FirebaseFirestore.instance.collection('issuance_history').add({
        'hiker_name': hikerName,
        'item_name': itemName,
        'order_id': orderId,
        'issued_by': staffEmail,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        _showStatusSheet(
          "ISSUED SUCCESSFULLY",
          Colors.green,
          Icons.check_circle_outline,
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showStatusSheet("Process failed.", Colors.red, Icons.error_outline);
    }
  }
}

// 🔥 FIXED CUSTOM SCANNER OVERLAY PAINTER 🔥
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderRadius = 10,
    this.borderLength = 40,
    this.borderWidth = 10,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    final left = (width - cutOutSize) / 2;
    final top = (height - cutOutSize) / 2;

    final backgroundPaint = Paint()..color = Colors.black.withOpacity(0.5);
    final cutOutRect = Rect.fromLTWH(left, top, cutOutSize, cutOutSize);

    // Draw background with hole
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect),
        Path()..addRRect(
          RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
        ),
      ),
      backgroundPaint,
    );

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Top Left
    path.moveTo(left, top + borderLength);
    path.lineTo(left, top + borderRadius);
    path.arcToPoint(
      Offset(left + borderRadius, top),
      radius: Radius.circular(borderRadius),
    );
    path.lineTo(left + borderLength, top);

    // Top Right
    path.moveTo(left + cutOutSize - borderLength, top);
    path.lineTo(left + cutOutSize - borderRadius, top);
    path.arcToPoint(
      Offset(left + cutOutSize, top + borderRadius),
      radius: Radius.circular(borderRadius),
    );
    path.lineTo(left + cutOutSize, top + borderLength);

    // Bottom Right
    path.moveTo(left + cutOutSize, top + cutOutSize - borderLength);
    path.lineTo(left + cutOutSize, top + cutOutSize - borderRadius);
    path.arcToPoint(
      Offset(left + cutOutSize - borderRadius, top + cutOutSize),
      radius: Radius.circular(borderRadius),
    );
    path.lineTo(left + cutOutSize - borderLength, top + cutOutSize);

    // Bottom Left
    path.moveTo(left + borderLength, top + cutOutSize);
    path.lineTo(left + borderRadius, top + cutOutSize);
    path.arcToPoint(
      Offset(left, top + cutOutSize - borderRadius),
      radius: Radius.circular(borderRadius),
    );
    path.lineTo(left, top + cutOutSize - borderLength);

    canvas.drawPath(path, borderPaint);
  }

  @override
  ShapeBorder scale(double t) => this;
}
