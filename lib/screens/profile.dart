import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_screen.dart';
import '../data/modules_data.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // DENR Theme Colors
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color denrAccentGold = Color(0xFFF9A825);
  static const Color denrSoftWhite = Color(0xFFF8FAF8);

  List<dynamic> claimedAchievements = [];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // ───── Guest Mode ─────
    if (user == null) {
      return Scaffold(
        backgroundColor: denrSoftWhite,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off, size: 70, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  "Guest Mode",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "You are not logged in.",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: denrDarkGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text(
                    "GO TO LOGIN / SIGN UP",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ───── Logged-in User ─────
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: denrSoftWhite,
            body: Center(child: CircularProgressIndicator(color: denrPrimaryGreen)),
          );
        }

        // Safe data parsing
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final name = data['username'] ?? 'Eco Guardian';
        final points = data['points'] ?? 0;
        final List<dynamic> firebaseProgress = data['progress'] ?? [];
        claimedAchievements = List.from(data['claimedAchievements'] ?? []);

        return Scaffold(
          backgroundColor: denrSoftWhite,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildDynamicHeader(name),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildShopCard(points),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _buildModernStatCard("Total XP", "$points", Icons.bolt, Colors.blue),
                          const SizedBox(width: 15),
                          _buildModernStatCard("Rank", _getRank(points), Icons.workspace_premium, denrAccentGold),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _buildSectionHeader(
                        context,
                        title: "ACHIEVEMENTS",
                        buttonLabel: "VIEW ALL",
                        onPressed: () => _showAchievementsModal(context, points, firebaseProgress),
                      ),
                      const SizedBox(height: 12),
                      _buildAchievementRow(points, firebaseProgress),
                      const SizedBox(height: 30),
                      _buildSectionHeader(context, title: "LEARNING PROGRESS"),
                      const SizedBox(height: 12),
                      _buildModuleListFromFirebase(firebaseProgress),
                      const SizedBox(height: 40),
                      _buildLogoutButton(context),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- LOGIC HELPERS ----------------

  String _getRank(int points) {
    if (points >= 300) return "Legend";
    if (points >= 200) return "Gold";
    if (points >= 70) return "Silver";
    return "Bronze";
  }

  bool _isModuleCompleted(List<dynamic> progress, int id) {
    return progress.any((m) => m['id'] == id && (m['completed'] == true));
  }

  Future<void> _claimAchievement(BuildContext context, String achievementId, int reward) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userRef);

        if (!snapshot.exists) return;

        final snapshotData = snapshot.data() as Map<String, dynamic>? ?? {};
        List<dynamic> claimed = List.from(snapshotData['claimedAchievements'] ?? []);

        if (claimed.contains(achievementId)) return;

        transaction.update(userRef, {
          'points': FieldValue.increment(reward),
          'claimedAchievements': FieldValue.arrayUnion([achievementId]),
        });
      });

      // 🔹 Update local state immediately
      if (context.mounted) {
        setState(() {
          claimedAchievements.add(achievementId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Success! You claimed $reward XP!")),
        );
      }
    } catch (e) {
      debugPrint("Claim failed or already done: $e");
    }
  }

  // ---------------- UI COMPONENTS ----------------

  Widget _buildDynamicHeader(String name) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: denrDarkGreen,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [denrDarkGreen, denrPrimaryGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -30,
                top: -20,
                child: Icon(Icons.eco, size: 200, color: Colors.white10),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24, bottom: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 40, color: denrDarkGreen),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const Text(
                      "DENR BIODIVERSITY GUARDIAN",
                      style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementRow(int points, List<dynamic> progress) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildBadge(Icons.wb_sunny, "Early Bird", true, claimedAchievements.contains("early_bird")),
          _buildBadge(Icons.auto_stories, "Novice", _isModuleCompleted(progress, 1), claimedAchievements.contains("nature_scholar")),
          _buildBadge(Icons.eco, "Seedling", points >= 50, claimedAchievements.contains("seedling")),
          _buildBadge(Icons.forest, "Warden", points >= 250, claimedAchievements.contains("forest_warden")),
          _buildBadge(Icons.workspace_premium, "Hero", points >= 500, claimedAchievements.contains("hero")),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, bool isUnlocked, bool isClaimed) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(15),
      width: 100,
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.white : Colors.grey[200],
        borderRadius: BorderRadius.circular(24),
        border: isClaimed
            ? Border.all(color: Colors.green, width: 2)
            : (isUnlocked ? Border.all(color: denrAccentGold, width: 2) : null),
        boxShadow: isUnlocked ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)] : null,
      ),
      child: Column(
        children: [
          Icon(icon, color: isClaimed ? Colors.green : (isUnlocked ? denrAccentGold : Colors.grey[400]), size: 30),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: isUnlocked ? Colors.black87 : Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleListFromFirebase(List<dynamic> progress) {
    // Use centralized module data
    final completedIds = progress.map<int>((m) => (m['id'] as int)).toList();
    int highestCompleted = 0;
    if (completedIds.isNotEmpty) highestCompleted = completedIds.reduce((a, b) => a > b ? a : b);
    final unlockedLevel = highestCompleted + 1;

    return Column(
      children: kModules.map((m) {
        final int id = m['id'] as int;
        final String title = m['title'] as String;
        final bool isDone = completedIds.contains(id);
        final bool isUnlocked = id <= unlockedLevel;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDone ? denrPrimaryGreen : Colors.black12),
          ),
          child: Row(
            children: [
              Icon(isDone ? Icons.check_circle : (isUnlocked ? Icons.lock_open : Icons.lock), color: isDone ? Colors.green : Colors.grey),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(isDone ? 'Completed' : (isUnlocked ? 'Unlocked' : 'Locked'), style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Replace action buttons with simple status icons
              if (isDone)
                const Icon(Icons.check_circle, color: Colors.green)
              else if (!isUnlocked)
                const Icon(Icons.lock, color: Colors.grey)
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildShopCard(int points) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("AVAILABLE XP", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w800)),
              Text("$points", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ],
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: denrDarkGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("SHOP", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildModernStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, {required String title, String? buttonLabel, VoidCallback? onPressed}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        if (buttonLabel != null)
          TextButton(
            onPressed: onPressed,
            child: Text(buttonLabel,
                style: const TextStyle(color: denrPrimaryGreen, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }

  void _showAchievementsModal(BuildContext context, int points, List<dynamic> progress) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget _buildClaimTileModal(String id, String title, String desc, IconData icon, bool isUnlocked, int reward) {
            final isClaimed = claimedAchievements.contains(id);
            return ListTile(
              leading: Icon(icon, color: isUnlocked ? denrAccentGold : Colors.grey),
              title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isUnlocked ? Colors.black : Colors.grey)),
              subtitle: Text("$desc (+$reward XP)"),
              trailing: isClaimed
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : (isUnlocked
                      ? ElevatedButton(
                          onPressed: () async {
                            await _claimAchievement(context, id, reward);
                            setModalState(() {}); // refresh modal immediately
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: denrPrimaryGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                          child: const Text("CLAIM", style: TextStyle(color: Colors.white, fontSize: 10)),
                        )
                      : const Icon(Icons.lock_outline, color: Colors.grey)),
            );
          }

          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Center(child: Text("ACHIEVEMENT GALLERY", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      _buildClaimTileModal("early_bird", "Early Bird", "Logged in successfully", Icons.wb_sunny, true, 5),
                      _buildClaimTileModal("nature_scholar", "Nature Scholar", "Finished Module 1", Icons.school, _isModuleCompleted(progress, 1), 5),
                      _buildClaimTileModal("seedling", "Seedling", "Reached 50 XP", Icons.eco, points >= 50, 5),
                      _buildClaimTileModal("forest_warden", "Forest Warden", "Reached 250 XP", Icons.forest, points >= 250, 5),
                      _buildClaimTileModal("hero", "Biodiversity Hero", "Reached 500 XP", Icons.workspace_premium, points >= 500, 5),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: () => _handleLogout(context),
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text("SIGN OUT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
  }
}
