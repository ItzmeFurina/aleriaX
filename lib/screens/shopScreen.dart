import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShopScreen extends StatefulWidget {
  final int userXP;
  final bool allModulesCompleted;
  final List<dynamic> progress;

  const ShopScreen({
    super.key,
    required this.userXP,
    required this.allModulesCompleted,
    required this.progress,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  // Enhanced DENR Nature Palette
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color denrAccentGold = Color(0xFFF9A825);
  static const Color bgColorStart = Color(0xFFF4F9F4); // Soft Mint
  static const Color bgColorEnd = Color(0xFFE8F5E9);   // Light Sage

  late int currentXP;
  List<dynamic> userInventory = [];
  List<Map<String, dynamic>> shopItems = [];
  bool isLoading = true;

  final List<Map<String, dynamic>> digitalBadges = [
    {
      'item_name': 'Module 1 Badge',
      'badge_name': 'Conservation Status Explorer',
      'description': 'Awarded for understanding the conservation status of birds and the importance of wildlife protection.',
      'requirement': 'Complete Module 1',
      'requiredModuleId': 1,
      'cost': 0,
      'category': 'digital',
      'icon_name': 'award',
    },
    {
      'item_name': 'Module 2 Badge',
      'badge_name': 'Endemic Bird Explorer',
      'description': 'Awarded for learning to identify the endemic birds of the Mount Palay-Palay–Mataas na Gulod Protected Landscape.',
      'requirement': 'Complete Module 2',
      'requiredModuleId': 2,
      'cost': 0,
      'category': 'digital',
      'icon_name': 'award',
    },
    {
      'item_name': 'Module 3 Badge',
      'badge_name': 'Habitat Protector',
      'description': 'Awarded for understanding the threats to birds and the importance of protecting their habitats.',
      'requirement': 'Complete Module 3',
      'requiredModuleId': 3,
      'cost': 0,
      'category': 'digital',
      'icon_name': 'award',
    },
    {
      'item_name': 'Module 4 Badge',
      'badge_name': 'Forest Guardian',
      'description': 'Awarded for completing the AleriaX learning journey and demonstrating a commitment to biodiversity conservation.',
      'requirement': 'Complete Module 4',
      'requiredModuleId': 4,
      'cost': 0,
      'category': 'digital',
      'icon_name': 'award',
    },
  ];

  @override
  void initState() {
    super.initState();
    currentXP = widget.userXP;
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      _fetchUserInventory(),
      _fetchShopItems(),
    ]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _fetchShopItems() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('shop_items').get();
      setState(() {
        shopItems = snapshot.docs.map((doc) => doc.data()).toList();
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> _fetchUserInventory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data()!.containsKey('inventory')) {
        setState(() {
          userInventory = doc.data()!['inventory'];
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  int _getOwnedCount(String itemName) {
    return userInventory.where((item) => item['item_name'] == itemName).length;
  }

  bool _hasCompletedModule(int moduleId) {
    return widget.progress.any((m) => m['id'] == moduleId);
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'keyRound': return LucideIcons.key;
      case 'layers': return LucideIcons.layers;
      case 'userRound': return LucideIcons.user;
      case 'atSign': return LucideIcons.atSign;
      case 'image': return LucideIcons.image;
      case 'award': return LucideIcons.award;
      case 'volume2': return LucideIcons.volume2;
      case 'digital': return LucideIcons.cpu;
      default: return LucideIcons.shoppingBag;
    }
  }

  void _confirmPurchase(String title, int cost, String category, String description, {bool moduleRequired = false, int limit = 1}) {
    int ownedCount = _getOwnedCount(title);
    if (limit > 0 && ownedCount >= limit) return;

    bool hasEnoughXP = currentXP >= cost;
    bool meetsModuleReq = !moduleRequired || widget.allModulesCompleted;
    bool canBuy = hasEnoughXP && meetsModuleReq;

    showDialog(
      context: context,
      builder: (context) => ZoomIn(
        duration: const Duration(milliseconds: 250),
        child: AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: denrPrimaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category == 'physical' ? LucideIcons.package : LucideIcons.sparkles,
                  size: 38,
                  color: denrPrimaryGreen,
                ),
              ),
              const SizedBox(height: 20),
              Text(title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: denrDarkGreen, letterSpacing: 0.5)),
              const SizedBox(height: 10),
              Text(description,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.4)),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: Colors.black12),
              ),
              _buildReqRow("Cost: $cost XP", hasEnoughXP),
              if (moduleRequired) _buildReqRow("All Modules Completed", meetsModuleReq),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Later", style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  if (canBuy)
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: denrDarkGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _processPurchase(title, cost, category);
                        },
                        child: const Text("Confirm", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReqRow(String label, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isMet ? LucideIcons.check : LucideIcons.x, 
            color: isMet ? Colors.green : Colors.red.shade300, 
            size: 18
          ),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(
            color: isMet ? Colors.black87 : Colors.red.shade300, 
            fontSize: 14,
            fontWeight: isMet ? FontWeight.w600 : FontWeight.normal
          )),
        ],
      ),
    );
  }

  Future<void> _processPurchase(String title, int cost, String category) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(color: denrAccentGold)),
      );

      String orderId = "QR-${user.uid.substring(0, 4)}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}";

      Map<String, dynamic> newItem = {
        'item_name': title,
        'purchase_date': DateTime.now().toIso8601String(),
        'category': category,
        'is_claimed': category == 'digital',
        'order_id': orderId,
      };

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'points': FieldValue.increment(-cost),
        'inventory': FieldValue.arrayUnion([newItem]),
      });

      setState(() {
        currentXP -= cost;
        userInventory.add(newItem);
      });

      if (mounted) {
        Navigator.pop(context); 
        _showSuccessDialog(title, category);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to purchase.")));
    }
  }

  void _showSuccessDialog(String title, String category) {
    showDialog(
      context: context,
      builder: (context) => FadeIn(
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.partyPopper, size: 50, color: denrAccentGold),
              const SizedBox(height: 20),
              const Text("SUCCESS!", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: denrDarkGreen)),
              const SizedBox(height: 12),
              Text("You have successfully acquired $title", textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: denrDarkGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text("AWESOME", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgColorStart, bgColorEnd],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                title: const Text("ECO REWARDS", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, color: denrDarkGreen, fontSize: 20)),
                actions: [_buildXPBadge()],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _sectionHeader(LucideIcons.layoutGrid, "DIGITAL CERTIFICATES AND BADGES"),
                    _buildSpecialItem(
                      title: "Certificate of Recognition",
                      desc: "Digital Biodiversity Guardian Honor",
                      cost: 50,
                      icon: LucideIcons.award,
                      category: 'digital',
                      isLocked: !widget.allModulesCompleted,
                    ),
                    const SizedBox(height: 28),
                    _buildBadgeGrid(),
                    const SizedBox(height: 32),
                    _sectionHeader(LucideIcons.package, "PHYSICAL REWARDS"),
                    _buildCategoryGrid('physical'),
                    const SizedBox(height: 50),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildXPBadge() {
    return Container(
      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: denrDarkGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: denrDarkGreen.withOpacity(0.3), blurRadius: 10)],
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.zap, color: denrAccentGold, size: 14),
          const SizedBox(width: 8),
          Text("$currentXP", style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 20),
      child: Row(
        children: [
          Icon(icon, size: 18, color: denrDarkGreen.withOpacity(0.5)),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: denrDarkGreen.withOpacity(0.5), letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(String category) {
    final items = shopItems.where((i) => (i['category'] ?? '').toString().toLowerCase() == category.toLowerCase()).toList();
    if (items.isEmpty) return const Center(child: Text("Coming soon..."));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _shopItem(
          item['item_name'] ?? "Item",
          item['description'] ?? "",
          (item['cost'] ?? 0).toInt(),
          _getIconData(item['icon_name']),
          category,
          moduleRequired: item['module_required'] ?? false,
          limit: int.tryParse(item['limit']?.toString() ?? '1') ?? 1,
        );
      },
    );
  }

  Widget _buildBadgeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: digitalBadges.length,
      itemBuilder: (context, index) {
        final item = digitalBadges[index];
        return _buildBadgeItem(
          item['item_name'] ?? "Badge",
          item['badge_name'] ?? "",
          item['description'] ?? "",
          item['requirement'] ?? "",
          (item['cost'] ?? 0).toInt(),
          _getIconData(item['icon_name']),
          item['requiredModuleId'] ?? 1,
        );
      },
    );
  }

  Widget _buildBadgeItem(String title, String badgeName, String desc, String requirement, int cost, IconData icon, int requiredModuleId) {
    bool isOwned = _getOwnedCount(title) > 0;
    bool isUnlocked = _hasCompletedModule(requiredModuleId);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isOwned ? Colors.green.withOpacity(0.1) : denrPrimaryGreen.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOwned ? LucideIcons.badgeCheck : (isUnlocked ? icon : LucideIcons.lock),
                    color: isOwned ? Colors.green : (isUnlocked ? denrPrimaryGreen : Colors.grey),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: isUnlocked ? Colors.black87 : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  badgeName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  "Complete Module $requiredModuleId",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOwned ? Colors.grey.shade100 : (isUnlocked ? denrDarkGreen : Colors.grey.shade200),
                  foregroundColor: isOwned ? Colors.grey : (isUnlocked ? Colors.white : Colors.grey),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: (isOwned || !isUnlocked)
                    ? null
                    : () => _confirmPurchase(title, cost, 'digital', desc, moduleRequired: false, limit: 1),
                child: Text(
                  isOwned ? "CLAIMED" : (isUnlocked ? "GET" : "LOCKED"),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopItem(String title, String desc, int cost, IconData icon, String category, {bool moduleRequired = false, int limit = 1}) {
    int ownedCount = _getOwnedCount(title);
    bool isOwnedMax = ownedCount >= limit;
    bool isLocked = moduleRequired && !widget.allModulesCompleted;
    bool canAfford = currentXP >= cost;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isOwnedMax ? Colors.green.withOpacity(0.1) : denrPrimaryGreen.withOpacity(0.05),
                    shape: BoxShape.circle
                  ),
                  child: Icon(isOwnedMax ? LucideIcons.check : (isLocked ? LucideIcons.lock : icon),
                      color: isOwnedMax ? Colors.green : (isLocked ? Colors.grey : denrPrimaryGreen), size: 28),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(title, textAlign: TextAlign.center, maxLines: 2,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: isLocked ? Colors.grey : Colors.black87)),
                ),
                const SizedBox(height: 4),
                
                // DISPLAY LIMIT HERE
                if (!isLocked) 
                  Text(
                    "$ownedCount/$limit OWNED", 
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey.shade500)
                  ),
                
                const SizedBox(height: 6),
                
                if (!isOwnedMax)
                  Text("⚡ $cost XP", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: canAfford ? denrPrimaryGreen : Colors.red))
                else
                  const Text("MAX LIMIT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.green, letterSpacing: 1)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOwnedMax ? Colors.grey.shade100 : (isLocked ? Colors.grey.shade200 : denrDarkGreen),
                  foregroundColor: isOwnedMax ? Colors.green : (isLocked ? Colors.grey : Colors.white),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: (isOwnedMax || isLocked) ? null : () => _confirmPurchase(title, cost, category, desc, moduleRequired: moduleRequired, limit: limit),
                child: Text(isOwnedMax ? "MAXED OUT" : (isLocked ? "LOCKED" : "GET"), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialItem({required String title, required String desc, required int cost, required IconData icon, required String category, required bool isLocked}) {
    bool isOwned = _getOwnedCount(title) > 0;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOwned 
            ? [const Color(0xFF263238), const Color(0xFF101418)] 
            : (isLocked ? [Colors.grey.shade400, Colors.grey.shade500] : [denrDarkGreen, denrPrimaryGreen])
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: denrDarkGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(isOwned ? LucideIcons.badgeCheck : (isLocked ? LucideIcons.lock : icon), color: Colors.white, size: 45),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(isLocked ? "Complete all modules to unlock" : desc, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
            const SizedBox(height: 25),
            if (!isOwned && !isLocked)
              ElevatedButton(
                onPressed: () => _confirmPurchase(title, cost, category, desc, moduleRequired: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: denrAccentGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)
                ),
                child: Text("CLAIM AWARD • $cost XP", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              )
            else if (isOwned)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2))
                ),
                child: const Text("CLAIMED", style: TextStyle(color: denrAccentGold, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2)),
              ),
          ],
        ),
      ),
    );
  }
}