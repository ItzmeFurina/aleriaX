import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return "Date: N/A";
    try {
      DateTime dt = DateTime.parse(dateValue.toString());
      return DateFormat('MMM dd, yyyy • hh:mm a').format(dt);
    } catch (e) {
      return "Date: N/A";
    }
  }

  String _sanitizeItemName(String name) {
    return name.replaceAll(
      RegExp(r'[\u{1F300}-\u{1FAFF}\u{1F600}-\u{1F64F}\u{1F680}-\u{1F6FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]', unicode: true),
      '',
    ).trim();
  }

  // 🔥 FIXED QR GENERATOR FOR PDF RENDERING 🔥
  Future<Uint8List> _generateQrImage(String data) async {
    final qrValidationResult = QrValidator.validate(
      data: data,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
    );

    if (qrValidationResult.status == QrValidationStatus.valid) {
      final qrCode = qrValidationResult.qrCode!;
      final painter = QrPainter.withQr(
        qr: qrCode,
        color: const Color(0xFF000000),
        gapless: true,
        embeddedImageStyle: null,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF1B5E20)),
      );

      final picData = await painter.toImageData(500, format: ui.ImageByteFormat.png);
      return picData!.buffer.asUint8List();
    } else {
      throw Exception("QR Generation Failed");
    }
  }

  Future<void> _handleCertificateActions(BuildContext context, String fullName, String itemName, String uid) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.green)),
    );

    try {
      final pdf = pw.Document();
      final String dateToday = DateFormat('MMMM dd, yyyy').format(DateTime.now());
      
      final String baseUrl = "https://digitalwings-50417.web.app";
      final String qrData = 
          "copy and paste this link to web : $baseUrl/?uid=$uid&item=${Uri.encodeComponent(itemName)}\n\n"
          "VERIFICATION_ID: $uid\n"
          "OWNER: ${fullName.toUpperCase()}\n"
          "ITEM: $itemName\n"
          "PROJECT: AleriaX";

      final Uint8List qrImageData = await _generateQrImage(qrData);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (pw.Context context) {
            return pw.FullPage(
              ignoreMargins: true,
              child: pw.Container(
                margin: const pw.EdgeInsets.all(20),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.green900, width: 3)),
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(40),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.green900, width: 1)),
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      pw.Text("Republic of the Philippines", style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Text("Department of Environment and Natural Resources", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                      pw.SizedBox(height: 10),
                      pw.Divider(color: PdfColors.green900, thickness: 2),
                      pw.SizedBox(height: 25),
                      pw.Text("CERTIFICATE OF RECOGNITION", style: pw.TextStyle(fontSize: 35, fontWeight: pw.FontWeight.bold, color: PdfColors.green900, letterSpacing: 2)),
                      pw.SizedBox(height: 15),
                      pw.Text("This certificate is proudly presented to", style: pw.TextStyle(fontSize: 16, fontStyle: pw.FontStyle.italic)),
                      pw.SizedBox(height: 10),
                      pw.Text(fullName.toUpperCase(), style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
                      pw.Container(height: 2, width: 400, color: PdfColors.black),
                      pw.SizedBox(height: 15),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 50),
                        child: pw.Text(
                          "For exemplary dedication and successful completion of the biodiversity conservation milestones under the AleriaX Project, specifically achieving the distinction of:",
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text("[$itemName]", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.green700)),
                      pw.Spacer(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text("Issued on: $dateToday", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                              pw.Text("ID: ${uid.substring(0, 8)}...", style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                              pw.SizedBox(height: 10),
                              pw.Text("ALERIAX DIGITAL VERIFICATION", style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                          pw.Column(
                            children: [
                              pw.Container(
                                width: 100,
                                height: 100,
                                child: pw.Image(pw.MemoryImage(qrImageData)),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text("SCAN TO VERIFY", style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading

      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("CERTIFICATE OPTIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 15),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text("View / Download PDF"),
                onTap: () {
                  Navigator.pop(context);
                  Printing.layoutPdf(onLayout: (format) => pdfBytes, name: 'Certificate_$fullName.pdf');
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.blue),
                title: const Text("Share to Social Media"),
                onTap: () async {
                  Navigator.pop(context);
                  final tempDir = await getTemporaryDirectory();
                  final file = await File('${tempDir.path}/AleriaX_Certificate.pdf').create();
                  await file.writeAsBytes(pdfBytes);
                  await Share.shareXFiles(
                    [XFile(file.path)],
                    text: 'I just earned my milestone in the AleriaX Project! 🌿 #AleriaX',
                  );
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _handleBadgeDownload(BuildContext context, String fullName, String itemName, String uid) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.green)),
    );

    try {
      final pdf = pw.Document();
      final String dateToday = DateFormat('MMMM dd, yyyy').format(DateTime.now());
      final String qrData = "ALERIAX BADGE\nUSER: ${fullName.toUpperCase()}\nITEM: $itemName\nUID: $uid";
      final Uint8List qrImageData = await _generateQrImage(qrData);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (pw.Context context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(30),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(24),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.green900, width: 2),
                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20)),
                      ),
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text("ALERIAX BADGE", style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                          pw.SizedBox(height: 10),
                          pw.Text(itemName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 12),
                          pw.Text("Awarded to:", style: pw.TextStyle(fontSize: 12, color: PdfColors.grey800)),
                          pw.Text(fullName.toUpperCase(), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 16),
                          pw.Text("Date: $dateToday", style: pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
                          pw.SizedBox(height: 8),
                          pw.Text("Verified digital badge from the AleriaX learning platform.", style: pw.TextStyle(fontSize: 11, color: PdfColors.black)),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.green900, width: 2),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20)),
                      color: PdfColors.green50,
                    ),
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      children: [
                        pw.Container(width: 120, height: 120, child: pw.Image(pw.MemoryImage(qrImageData))),
                        pw.SizedBox(height: 10),
                        pw.Text("Scan to verify", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      if (!context.mounted) return;
      Navigator.pop(context);

      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("BADGE OPTIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 15),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text("View / Download PDF"),
                onTap: () {
                  Navigator.pop(context);
                  Printing.layoutPdf(onLayout: (format) => pdfBytes, name: 'Badge_$itemName.pdf');
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.blue),
                title: const Text("Share to Social Media"),
                onTap: () async {
                  Navigator.pop(context);
                  final tempDir = await getTemporaryDirectory();
                  final file = await File('${tempDir.path}/AleriaX_Badge.pdf').create();
                  await file.writeAsBytes(pdfBytes);
                  await Share.shareXFiles(
                    [XFile(file.path)],
                    text: 'I just earned the $itemName badge on AleriaX! 🌿',
                  );
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text("MY REWARDS", style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "PHYSICAL", icon: Icon(Icons.inventory_2)),
              Tab(text: "DIGITAL", icon: Icon(Icons.auto_awesome)),
            ],
          ),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text("Connection Error"));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)));

            final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
            final String fullName = data['fullName'] ?? (data['username'] ?? "Eco Guardian");
            final List dynamicInventory = data['inventory'] ?? [];
            
            final physicalItems = dynamicInventory.where((item) => item is Map && item['category']?.toString().toLowerCase() == 'physical').toList();
            final digitalItems = dynamicInventory.where((item) => item is Map && item['category']?.toString().toLowerCase() == 'digital').toList();

            return TabBarView(
              children: [
                _buildPhysicalTab(context, physicalItems, user!.uid),
                _buildDigitalTab(context, digitalItems, fullName, user.uid),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhysicalTab(BuildContext context, List items, String uid) {
    if (items.isEmpty) return _buildEmptyState("No physical rewards.", Icons.redeem);
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        bool isClaimed = item['is_claimed'] ?? false;
        String itemName = item['item_name'] ?? "Unknown Item";
        String orderId = item['order_id'] ?? "N/A";
        String dateGained = _formatDate(item['purchase_date']);

        return Card(
          elevation: isClaimed ? 0 : 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: Icon(
              isClaimed ? Icons.check_circle : Icons.qr_code_2, 
              color: isClaimed ? Colors.grey : const Color(0xFF2E7D32),
              size: 30,
            ),
            title: Text(
              itemName, 
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                decoration: isClaimed ? TextDecoration.lineThrough : null,
                color: isClaimed ? Colors.grey : Colors.black87
              )
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(isClaimed ? "Redeemed at DENR Office" : "Tap to show QR for claiming"),
                Text(
                  "Gained: $dateGained",
                  style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic),
                ),
              ],
            ),
            trailing: isClaimed ? null : const Icon(Icons.chevron_right),
            onTap: isClaimed ? null : () => _showRedeemQR(context, itemName, orderId, uid),
          ),
        );
      },
    );
  }

  Widget _buildDigitalTab(BuildContext context, List items, String fullName, String uid) {
    if (items.isEmpty) return _buildEmptyState("No digital items yet.", Icons.auto_awesome_motion);
    return GridView.builder(
      padding: const EdgeInsets.all(15),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        crossAxisSpacing: 12, 
        mainAxisSpacing: 12, 
        childAspectRatio: 0.72 
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        String itemName = item['item_name'] ?? "Digital Reward";
        String dateGained = _formatDate(item['purchase_date']);
        
        bool isCertificate = itemName.toLowerCase().contains("certificate");
        bool isFrame = itemName.toLowerCase().contains("frame");
        bool isTitle = itemName.toLowerCase().contains("title");

        IconData displayIcon = isCertificate ? Icons.verified_user : (isFrame ? Icons.portrait : (isTitle ? Icons.badge : Icons.stars));
        final String safeItemName = _sanitizeItemName(itemName);

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), 
            side: BorderSide(color: isCertificate ? Colors.green.shade200 : Colors.transparent, width: 2)
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isCertificate ? Colors.green : Colors.blue).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(displayIcon, color: isCertificate ? Colors.green : Colors.blue, size: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  safeItemName, 
                  textAlign: TextAlign.center, 
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)
                ),
                const SizedBox(height: 4),
                Text(
                  dateGained,
                  style: TextStyle(fontSize: 9, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCertificate ? Colors.green[800] : Colors.blue[800], 
                      foregroundColor: Colors.white, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => isCertificate
                        ? _handleCertificateActions(context, fullName, itemName, uid)
                        : _handleBadgeDownload(context, fullName, itemName, uid),
                    child: Text(
                      "OPTIONS",
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, 
        children: [
          Icon(icon, size: 80, color: Colors.grey[200]), 
          const SizedBox(height: 15), 
          Text(message, style: TextStyle(color: Colors.grey[400], fontSize: 16, fontWeight: FontWeight.w500))
        ]
      )
    );
  }

  void _showRedeemQR(BuildContext context, String itemName, String orderId, String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_scanner, color: Color(0xFF1B5E20), size: 40),
            const SizedBox(height: 10),
            Text(itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1B5E20))),
            const Divider(),
            const Text("Present this QR to the DENR personnel to claim your reward.", 
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(15)
              ),
              child: QrImageView(
                data: "VERIFY|$uid|$orderId", 
                size: 180,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF1B5E20)),
                dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
              ),
            ),
            const SizedBox(height: 15),
            Text("Order Ref: $orderId", style: const TextStyle(fontSize: 11, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("DONE", style: TextStyle(fontWeight: FontWeight.bold))
            ),
          ],
        ),
      ),
    );
  }
}